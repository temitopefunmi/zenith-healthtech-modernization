# Zenith HealthTech – On-Prem Simulation Deployment Guide

This document outlines the deployment and validation steps for the simulated on-prem healthcare environment used in the migration assessment series.

This guide assumes:
- Terraform is installed locally
- Azure CLI is authenticated
- Required variables are configured
- SSH key pair is generated

---

# 1. Deploy Infrastructure with Terraform

From the root Terraform directory:

```bash
terraform init
terraform plan -var="client_ip=$(curl -4 -s ifconfig.me)"
terraform apply -var="client_ip=$(curl -4 -s ifconfig.me)"
````

The `client_ip` variable allows:

* RDP access to the Jumpbox
* Script upload access to the Storage Account

---

# 2. Domain Controller Configuration

## 2.1 Connect to Jumpbox

RDP to the Jumpbox VM using its public IP.

From the Jumpbox:

* RDP to the Domain Controller using its private IP.

## 2.2 Install Active Directory

Copy and paste the install-ad.ps1 and create groups scripts into the AD VM

Run:

* `install-ad.ps1`

Provide a secure Safe Mode Administrator password when prompted.

Enter 'y' to accept

![Install Active Directory](images/install-ad.png)

The VM will reboot after promotion.

## 2.3 Create OUs, Groups, and Users

After reboot, run:

* `create-adgroups-users.ps1`

This provisions:

* Organizational Units (Clinicians, LabTechs)
* Security Groups
* Sample users
* Group membership assignments

Validate using:

```powershell
Get-ADGroup -Identity "Clinicians"

Get-ADGroup -Identity "LabTechs"

Get-ADGroupMember "LabTechs"

Get-ADGroupMember "Clinicians"
```
![Validate Users and Groups](images/OU-Group-User.png)
---

# 3. Join Legacy Windows Server to Domain

From Jumpbox:

* RDP to the Windows Legacy VM (private IP).

## 3.1 Configure DNS

Set DNS to point to the Domain Controller private IP.
Get your interface alias

```powershell
Get-NetAdapter | Select Name, InterfaceAlias, Status
```

Replace "Ethernet" with your interface alias 
```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 10.10.1.5
```

Verify DNS resolution:
```powershell
nslookup zht.internal 
```
![Install Active Directory](images/AD-DNS.png)

## 3.2 Join Domain

```powershell
Add-Computer -DomainName "zht.internal" -Credential "ZHT\azureadmin" -Restart
```
Enter the password for the AD DS VM

After reboot, confirm domain membership.

---

# 4. Configure SMB File Shares
## 4.1 Create file shares
Copy the createfileshare script into the legacy vm

Run:

* `create-file-share.ps1`

This provisions:

* EMR_Scans
* LabResults

Permissions enforced via:

* AD Security Groups
* NTFS ACLs
* SMB Share-level permissions

Validate:

```powershell
Get-SmbShare
Get-SmbShareAccess -Name EMR_Scans
Get-SmbShareAccess -Name LabResults
```
![Install Active Directory](images/verify-shares.png)

## 4.2 Testing

Run this directly in your current PowerShell to login as Dr Smith:

```powershell
runas /user:ZHT\DrSmith powershell.exe
```
You'll be prompted for DrSmith's password (this was set in the createadgroupsusers script)

A new interactive PowerShell window opens as DrSmith.

```powershell
# confirm you are logged in as the user
whoami
# try to read the content of an existing file
Get-Content "\\zht-vm-legacy\EMR_Scans\EMR1.txt"
# try to create a new file
"test" | Out-File "\\zht-vm-legacy\EMR_Scans\DrSmithWrite.txt" -Force
# try to create a new file in LabResults share
"test" | Out-File "\\zht-vm-legacy\LabResults\LabResult2.txt" -Force
# try to read contents of a file in LabResults
Get-Content "\\zht-vm-legacy\LabResults\LabResult1.txt"
```
![Install Active Directory](images/testing-access2.png)
![Install Active Directory](images/testing-access2.png)

---

# 5. Install SQL on Windows (EMR_DB)

Terraform uploads the SQL installation script via Custom Script Extension.

Locate script:

```
C:\Packages\Plugins\Microsoft.Compute.CustomScriptExtension\
```

Set SQL SA password as environment variable:

```powershell
# Environment variable for password
[System.Environment]::SetEnvironmentVariable("SQL_SA_PASSWORD", "<your-password>", "Machine")

# Restart powershell or run this command to set the password for current session
$env:SQL_SA_PASSWORD = "<your-password>"
```

Execute installation script.

```powershell
$script = Get-ChildItem "C:\Packages\Plugins\Microsoft.Compute.CustomScriptExtension\" -Recurse -Filter install-sql.ps1
powershell.exe -ExecutionPolicy Bypass -File $script.FullName
```
![Install Active Directory](images/install-sql.png)

Validate:

```powershell
Get-Service | Where-Object {$_.Name -like "MSSQL*"}
```
![Install Active Directory](images/confirm-sql.png)

---

# 6. Validate IIS EMR Portal

Open browser on Windows VM:

```
http://localhost
```

Confirm:

* IIS loads
* SQL connectivity is successful
* File share access works
![Install Active Directory](images/iis-app.png)
---

# 7. Linux VM Access

From Jumpbox:

1. Copy private SSH key to Jumpbox.
2. SSH into Linux VM:

```bash
ssh -i "<path to private key>" username@<private-ip>
```

---

# 8. Validate Linux Workloads

## 8.1 Confirm SQL Server

```bash
systemctl status mssql-server
```

## 8.2 Confirm Node.js Application

```bash
ps aux | grep "node app.js"
curl http://localhost:3000
```
![Install Active Directory](images/nodejs-verify.png)
---

# 9. Environment Validation Checklist

* [ ] Domain controller operational
* [ ] Windows VM domain-joined
* [ ] AD groups created
* [ ] SMB shares accessible by role
* [ ] Windows SQL (EMR_DB) operational
* [ ] Linux SQL (BillingDB) operational
* [ ] IIS portal functioning
* [ ] Node.js portal responding

---

# 10. Cleanup

To destroy infrastructure:

```bash
terraform destroy -var="client_ip=$(curl -4 -s ifconfig.me)"
```

Or delete the resource group manually or using cli
```bash
az group delete --resource-group <name of resource group>
```

---


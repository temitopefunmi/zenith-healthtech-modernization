# ==========================================================
# Prompt for Passwords Securely
# ==========================================================
$ClinicianPassword = Read-Host "Enter password for DrSmith" -AsSecureString
$LabTechPassword   = Read-Host "Enter password for LabTech1" -AsSecureString

# ==========================================================
# Step 3: Create Organizational Units (OUs)
# ==========================================================
New-ADOrganizationalUnit -Name "Clinicians" -Path "DC=zht,DC=internal"
New-ADOrganizationalUnit -Name "LabTechs" -Path "DC=zht,DC=internal"

# ==========================================================
# Step 4: Create AD Groups
# ==========================================================
New-ADGroup -Name "Clinicians" -GroupScope Global -Path "OU=Clinicians,DC=zht,DC=internal"
New-ADGroup -Name "LabTechs" -GroupScope Global -Path "OU=LabTechs,DC=zht,DC=internal"

# ==========================================================
# Step 5: Create AD Users and add them to groups
# ==========================================================
# Example clinician user
New-ADUser -Name "DrSmith" -SamAccountName "drsmith" `
    -AccountPassword $ClinicianPassword `
    -Enabled $true -Path "OU=Clinicians,DC=zht,DC=internal"

Add-ADGroupMember -Identity "Clinicians" -Members "drsmith"

# Example lab tech user
New-ADUser -Name "LabTech1" -SamAccountName "labtech1" `
    -AccountPassword $LabTechPassword `
    -Enabled $true -Path "OU=LabTechs,DC=zht,DC=internal"

Add-ADGroupMember -Identity "LabTechs" -Members "labtech1"
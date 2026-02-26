# ==========================================================
# SQL Server 2019 Express (Mixed Mode)
# ==========================================================

param(
    [string]$SaPassword = $env:SQL_SA_PASSWORD
)

# Step 1: Create folders
New-Item -Path C:\SQL2019 -ItemType Directory -Force
New-Item -Path C:\SQL2019\Media -ItemType Directory -Force

# Force TLS 1.2 (important for older Windows images)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Step 2: Download bootstrapper
Invoke-WebRequest -Uri "https://go.microsoft.com/fwlink/?linkid=866658" -OutFile C:\SQL2019\SQL2019-SSEI-Expr.exe

# Step 3: Use bootstrapper to download media
Start-Process -FilePath C:\SQL2019\SQL2019-SSEI-Expr.exe -ArgumentList "/ACTION=Download /MEDIAPATH=`"C:\SQL2019\Media`" /QUIET" -Wait

# Step 4: Run installer silently with Mixed Mode
Start-Process -FilePath C:\SQL2019\Media\SQLEXPR_x64_ENU.exe -ArgumentList "/QS /ACTION=Install /FEATURES=SQLEngine /INSTANCENAME=SQLEXPRESS /SECURITYMODE=SQL /SAPWD=$SaPassword /IACCEPTSQLSERVERLICENSETERMS /SQLSVCACCOUNT=`"NT AUTHORITY\NETWORK SERVICE`" /UpdateEnabled=0" -Wait

# Step 5: Verify installation
$SqlService = Get-Service -Name "MSSQL`$SQLEXPRESS" -ErrorAction SilentlyContinue
if ($null -eq $SqlService) {
    Write-Error "SQL Server Express 2019 installation failed."
    exit 1
}

# Step 6: Install SqlServer module and create EMR_DB 
Write-Host "Installing SqlServer module..." 
Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force
Import-PackageProvider -Name NuGet -Force
Set-PSRepository -Name "PSGallery" -InstallationPolicy Trusted

Install-Module -Name SqlServer -Force -AllowClobber -Scope CurrentUser 
Import-Module SqlServer -ErrorAction SilentlyContinue

Write-Host "Creating EMR_DB database and Patients table..."

# Create EMR_DB
Invoke-Sqlcmd -ServerInstance ".\SQLEXPRESS" -Username "sa" -Password $SaPassword -Query "IF DB_ID('EMR_DB') IS NULL CREATE DATABASE EMR_DB;" -Encrypt Optional -TrustServerCertificate

# Create Patients table
Invoke-Sqlcmd -ServerInstance ".\SQLEXPRESS" -Username "sa" -Password $SaPassword -Database "EMR_DB" -Query @"
IF OBJECT_ID('dbo.Patients', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Patients (
        PatientID INT PRIMARY KEY IDENTITY(1,1),
        Name NVARCHAR(100)
    );
END
"@ -Encrypt Optional -TrustServerCertificate  

# Insert sample row
Invoke-Sqlcmd -ServerInstance ".\SQLEXPRESS" -Username "sa" -Password $SaPassword -Database "EMR_DB" -Query "INSERT INTO dbo.Patients (Name) VALUES (N'John Doe');" -Encrypt Optional -TrustServerCertificate

Write-Host "EMR_DB database and Patients table created successfully."

# ========================================================== 
# Step 7: Grant Windows/IIS accounts (simulate on-prem AD)
# ========================================================== 
Import-Module WebAdministration
$siteName = "Default Web Site"
$appPoolName = (Get-Item "IIS:\Sites\$siteName").applicationPool
$loginName = "IIS APPPOOL\" + $appPoolName

Write-Host "Granting SQL rights to App Pool: $appPoolName"

Invoke-Sqlcmd -ServerInstance ".\SQLEXPRESS" -Username "sa" -Password $SaPassword -Database "EMR_DB" -Query @"
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = '$loginName')
    CREATE LOGIN [$loginName] FROM WINDOWS;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = '$loginName')
    CREATE USER [$loginName] FOR LOGIN [$loginName];
ALTER ROLE db_owner ADD MEMBER [$loginName];
"@ -Encrypt Optional -TrustServerCertificate

# Grant rights to your Windows admin account
$winLogin = "$env:COMPUTERNAME\azureadmin"
Invoke-Sqlcmd -ServerInstance ".\SQLEXPRESS" -Username "sa" -Password $SaPassword -Database "EMR_DB" -Query @"
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = '$winLogin')
    CREATE LOGIN [$winLogin] FROM WINDOWS;
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = '$winLogin')
    CREATE USER [$winLogin] FOR LOGIN [$winLogin];
ALTER ROLE db_owner ADD MEMBER [$winLogin];
"@ -Encrypt Optional -TrustServerCertificate

Write-Host "Granted db_owner rights on EMR_DB to IIS AppPool and azureadmin."

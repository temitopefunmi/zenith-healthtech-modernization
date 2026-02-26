# ==========================================================
# Hospital File Shares - Clean Permission Setup
# ==========================================================

$ErrorActionPreference = "Stop"

# --- Step 1: Create folders ---
New-Item -ItemType Directory -Path "C:\HospitalData\EMR_Scans" -Force | Out-Null
New-Item -ItemType Directory -Path "C:\HospitalData\LabResults" -Force | Out-Null

# --- Step 2: Create SMB shares ---
# EMR_Scans: Admins Full, Clinicians Modify
New-SmbShare -Name "EMR_Scans" -Path "C:\HospitalData\EMR_Scans" -FullAccess "BUILTIN\Administrators"
Revoke-SmbShareAccess -Name "EMR_Scans" -AccountName "Everyone" -Force
Grant-SmbShareAccess -Name "EMR_Scans" -AccountName "ZHT\Clinicians" -AccessRight Full -Force

# LabResults: Admins Full, LabTechs Modify, Clinicians Read
New-SmbShare -Name "LabResults" -Path "C:\HospitalData\LabResults" -FullAccess "BUILTIN\Administrators"
Revoke-SmbShareAccess -Name "LabResults" -AccountName "Everyone" -Force
Grant-SmbShareAccess -Name "LabResults" -AccountName "ZHT\LabTechs" -AccessRight Full -Force
Grant-SmbShareAccess -Name "LabResults" -AccountName "ZHT\Clinicians" -AccessRight Read -Force

# --- Step 3: Apply NTFS permissions ---
# EMR_Scans: Clinicians Modify
icacls "C:\HospitalData\EMR_Scans" /grant "ZHT\Clinicians:(OI)(CI)M"

# LabResults: LabTechs Modify, Clinicians Read
icacls "C:\HospitalData\LabResults" /grant "ZHT\LabTechs:(OI)(CI)M"
icacls "C:\HospitalData\LabResults" /grant "ZHT\Clinicians:(OI)(CI)R"

# --- Step 4: Add sample files ---
"Sample EMR File" | Out-File "C:\HospitalData\EMR_Scans\EMR1.txt" -Force
"Sample Lab Result File" | Out-File "C:\HospitalData\LabResults\LabResult1.txt" -Force

# ==========================================================
# Prompt for Passwords Securely
# ==========================================================
$SafemodePassword = Read-Host "Enter password for Safe Mode Administrator" -AsSecureString

# Step 1: Install AD DS and DNS roles
# ==========================================================
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-WindowsFeature DNS -IncludeManagementTools

# ==========================================================
# Step 2: Create a new forest and promote to Domain Controller
# ==========================================================
# Replace password with your own secure DSRM password
Install-DCForest `
    -DomainName "zht.internal" `                 # Full domain name
    -DomainNetbiosName "ZHT" `                   # Short NetBIOS name
    -SafeModeAdministratorPassword $SafemodePassword `
    -Force                                       # Suppresses confirmation prompts




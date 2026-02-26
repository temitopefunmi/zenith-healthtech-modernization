#!/bin/bash
# install-sql-linux.sh
# Usage: bash install-sql-linux.sh <SA_PASSWORD>

set -ex   # -e stops on error, -x prints commands for debugging

SA_PASSWORD=$1

# Remove any existing Microsoft repository to avoid conflicts
sudo rm -f /etc/apt/sources.list.d/msprod.list

# Update and install SQL Server
sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo apt-key add -
sudo add-apt-repository "$(wget -qO- https://packages.microsoft.com/config/ubuntu/20.04/mssql-server-2019.list)"
sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
sudo ACCEPT_EULA=Y DEBIAN_FRONTEND=noninteractive apt-get install -y mssql-server

# Configure SQL Server with provided password (non-interactive)
sudo MSSQL_PID=Express ACCEPT_EULA=Y MSSQL_SA_PASSWORD="$SA_PASSWORD" /opt/mssql/bin/mssql-conf -n setup

sudo systemctl enable mssql-server
sudo systemctl start mssql-server

# Install SQL tools (Ubuntu 20.04 repo)
wget -qO- https://packages.microsoft.com/config/ubuntu/20.04/prod.list | sudo tee /etc/apt/sources.list.d/msprod.list
sudo DEBIAN_FRONTEND=noninteractive apt-get update -y
sudo ACCEPT_EULA=Y DEBIAN_FRONTEND=noninteractive apt-get install -y msodbcsql17 mssql-tools unixodbc-dev

# Add SQL tools to PATH for all users
echo 'export PATH="$PATH:/opt/mssql-tools/bin"' | sudo tee /etc/profile.d/mssql-tools.sh
source /etc/profile.d/mssql-tools.sh

# Open firewall for SQL (port 1433)
sudo ufw allow 1433/tcp || true

# Wait until SQL Server is ready
for i in {1..60}; do
  /opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "$SA_PASSWORD" -Q "SELECT 1" && break
  echo "Waiting for SQL Server to start..."
  sleep 5
done

# Create demo database and Patients table
/opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "$SA_PASSWORD" -Q "CREATE DATABASE BillingDB;"
/opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "$SA_PASSWORD" -d BillingDB -Q "CREATE TABLE Patients (Id INT PRIMARY KEY, Name NVARCHAR(100));"
/opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "$SA_PASSWORD" -d BillingDB -Q "INSERT INTO Patients (Id, Name) VALUES (1, 'Test Patient');"

# Verify installation
/opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "$SA_PASSWORD" -Q "SELECT @@VERSION"
echo "SQL Server installation, firewall configuration, and demo database setup completed."

exit 0

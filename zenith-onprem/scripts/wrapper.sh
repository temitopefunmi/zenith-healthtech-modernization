#!/bin/bash
set -ex

# Validate input
if [ -z "$1" ]; then 
    echo "ERROR: SA password not provided" 
    exit 1 
fi 

SA_PASSWORD=$1

# Run SQL setup with the provided password
bash ./install-sql-linux.sh "$SA_PASSWORD" || { echo "SQL install failed"; exit 1; }

# Run app deployment
bash ./deploy-app.sh || { echo "App deploy failed"; exit 1; }

echo "All setup steps completed successfully."
exit 0

#!/bin/bash
set -ex   # -e stops on error, -x prints commands for debugging

echo "Starting Node.js app deployment..."

# Update system packages
sudo DEBIAN_FRONTEND=noninteractive apt-get update -y

# Install prerequisites
sudo apt-get install -y git curl || { echo "ERROR: Failed to install prerequisites"; exit 1; }

# Install Node.js and npm
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - || { echo "ERROR: Failed to add NodeSource repo"; exit 1; }
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs || { echo "ERROR: Failed to install Node.js"; exit 1; }

# Verify Node.js installation
if ! command -v node >/dev/null; then
  echo "ERROR: Node.js not installed, app cannot start."
  exit 1
fi
if ! command -v npm >/dev/null; then
  echo "ERROR: npm not installed, app cannot start."
  exit 1
fi

# Create app directory
sudo mkdir -p /var/www/app
cd /var/www/app


# Clone or copy your app repo (if you have one)
if [ -n "$app_repo_url" ]; then
  echo "Cloning app repo from $app_repo_url..."
  git clone "$app_repo_url" /var/www/app || { echo "ERROR: Failed to clone repo"; exit 1; }
fi

# Copy config.json into the app folder
if [ -f /var/lib/waagent/custom-script/download/0/config.json ]; then 
  cp /var/lib/waagent/custom-script/download/0/config.json /var/www/app/config.json 
  echo "config.json copied to /var/www/app/" 
else 
  echo "ERROR: config.json not found in extension download directory"
  exit 1
fi

# Create Node.js app.js file
cat << 'EOF' > app.js
const http = require('http');
const sql = require('mssql');
const config = require('./config.json');

const port = process.env.PORT || 3000;

const server = http.createServer(async (req, res) => {
  res.writeHead(200, {'Content-Type': 'text/plain'});
  res.write("Zenith HealthTech Demo App\n\n");

  try {
    let winPool = await sql.connect(config.winSql);
    let winResult = await winPool.request().query("SELECT TOP 1 Name FROM Patients");
    if (winResult.recordset.length > 0) {
      res.write("First patient in Windows SQL DB: " + winResult.recordset[0].Name + "\n");
    } else {
      res.write("Windows SQL DB initialized but no patient records yet.\n");
    }
  } catch (err) {
    res.write("Windows SQL DB not yet initialized or connection failed.\n");
  }

  try {
    let linuxPool = await sql.connect(config.linuxSql);
    let linuxResult = await linuxPool.request().query("SELECT TOP 1 Name FROM Patients");
    if (linuxResult.recordset.length > 0) {
      res.write("First bill in Linux SQL DB: " + linuxResult.recordset[0].Name + "\n");
    } else {
      res.write("Linux SQL DB initialized but no patient records yet.\n");
    }
  } catch (err) {
    res.write("Linux SQL DB not yet initialized or connection failed.\n");
  }

  res.end();
});

server.listen(port, () => {
  console.log(`Server running at http://localhost:${port}/`);
});
EOF

# Initialize npm project
npm init -y || { echo "ERROR: npm init failed"; exit 1; }

# Install SQL driver
npm install mssql || { echo "ERROR: npm install mssql failed"; exit 1; }

# Start the app in background
nohup node app.js > app.log 2>&1 &

# Verify app started
sleep 5
if ! pgrep -f "node app.js" >/dev/null; then
  echo "ERROR: Node.js app did not start."
  exit 1
fi

echo "Node.js demo app deployed and running."
exit 0

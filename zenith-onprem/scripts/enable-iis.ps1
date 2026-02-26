Write-Host "Installing IIS and ASP.NET..."
# Install IIS + management tools
Install-WindowsFeature Web-Server -IncludeManagementTools
Install-WindowsFeature Web-Scripting-Tools


# Install ASP.NET support so .aspx pages run
Install-WindowsFeature Web-Asp-Net45
Install-WindowsFeature Web-Net-Ext45

# Create app folder
$appPath = "C:\inetpub\wwwroot\DemoApp"
New-Item -Path $appPath -ItemType Directory -Force

# Copy web.config into place (this already contains Default.aspx as default document)
Copy-Item ".\web.config" "$appPath\web.config" -Force

# Create ASP.NET test page
$defaultPage = @"
<%@ Page Language="C#" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Configuration" %>

<!DOCTYPE html>
<html>
<head>
    <title>Zenith Demo App</title>
</head>
<body>
    <h2>Zenith HealthTech Demo App</h2>

    <p><b>Windows SQL Query Result:</b></p>
    <%
        try {
            string connStr = ConfigurationManager.ConnectionStrings["WinSqlConn"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr)) {
                conn.Open();
                SqlCommand cmd = new SqlCommand("SELECT TOP 1 Name FROM Patients", conn);
                object result = cmd.ExecuteScalar();
                if (result != null) {
                    Response.Write("First patient in Windows SQL DB: " + result.ToString());
                } else {
                    Response.Write("Windows SQL DB initialized but no patient records yet.");
                }
            }
        } catch {
            Response.Write("Windows SQL DB not yet initialized.");
        }
    %>

    <p><b>Linux SQL Query Result:</b></p>
    <%
        try {
            string connStr = ConfigurationManager.ConnectionStrings["LinuxSqlConn"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(connStr)) {
                conn.Open();
                SqlCommand cmd = new SqlCommand("SELECT TOP 1 Name FROM Patients", conn);
                object result = cmd.ExecuteScalar();
                if (result != null) {
                    Response.Write("First bill in Linux SQL DB: " + result.ToString());
                } else {
                    Response.Write("Linux SQL DB initialized but no patient records yet.");
                }
            }
        } catch {
            Response.Write("Linux SQL DB not yet initialized.");
        }
    %>
</body>
</html>
"@

Set-Content -Path "$appPath\Default.aspx" -Value $defaultPage -Force

# Point IIS Default Web Site to DemoApp
Import-Module WebAdministration
Set-ItemProperty 'IIS:\Sites\Default Web Site' -Name physicalPath -Value $appPath

Write-Host "IIS demo app deployed."
iisreset

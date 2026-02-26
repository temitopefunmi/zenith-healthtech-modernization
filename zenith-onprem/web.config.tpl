<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <connectionStrings>
    <!-- Windows SQL Server -->
    <add name="WinSqlConn"
         connectionString="Server=.\SQLEXPRESS;Database=EMR_DB;Integrated Security=True;"
         providerName="System.Data.SqlClient" />

    <!-- Linux SQL Server -->
    <add name="LinuxSqlConn"
         connectionString="Server=${linux_sql_ip},1433;Database=BillingDB;User Id=sa;Password=${sql_sa_password};"
         providerName="System.Data.SqlClient" />
  </connectionStrings>
</configuration>

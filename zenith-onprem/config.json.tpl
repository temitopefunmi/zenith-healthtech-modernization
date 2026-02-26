{
  "winSql": {
    "user": "sa",
    "password": "${win_sql_password}",
    "server": "${win_sql_ip}",        
    "database": "EMR_DB",
    "options": {
      "encrypt": false                
    }
  },
  "linuxSql": {
    "user": "sa",
    "password": "${sql_sa_password}",
    "server": "localhost",           
    "database": "BillingDB",
    "options": {
      "encrypt": false                
    }
  }
}


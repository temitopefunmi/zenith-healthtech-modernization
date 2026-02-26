# 🏥 Zenith HealthTech – On-Premises Environment Simulation Lab

A realistic healthcare “on-prem” environment recreated safely inside Microsoft Azure for migration assessment, dependency discovery, and modernization rehearsal.

---

## 📖 Overview

This project simulates a segmented, identity-driven, compliance-aware healthcare infrastructure to support:

* Azure migration assessments
* Dependency mapping validation
* RBAC and Active Directory simulation
* SQL and file workload modernization planning
* Enterprise network segmentation modeling

The lab mirrors how real healthcare environments are structured — multi-tier, domain-controlled, and dependency-heavy — while remaining affordable and repeatable using low-cost Azure SKUs.

All infrastructure is deployed using Terraform.

---

## 🧱 Architecture Overview

```
rg-zenith-onprem
│
├── vnet-zenith-onprem (10.10.0.0/16)
│   ├── subnet-onprem-core   (Windows + Linux workloads)
│   └── subnet-onprem-jump   (Administrative access)
│
├── zht-vm-dc
│     └── Active Directory Domain Controller (zht.internal)
│
├── zht-vm-legacy
│     ├── SQL Server Express (EMR_DB)
│     ├── IIS (EMR Portal Simulation)
│     └── SMB Shares (EMR_Scans, LabResults)
│
├── zht-vm-linux
│     ├── SQL Server Express (BillingDB)
│     └── Node.js Appointment Portal
│
└── zht-vm-jump
      └── Controlled RDP/SSH access point
```

---

## 🌐 Network Design

The virtual network represents a traditional hospital LAN:

* **Core Subnet** – Application and database servers
* **Jump Subnet** – Controlled administrative access
* **Network Security Groups (NSGs)** enforce:

  * No direct public access to servers
  * RDP/SSH allowed only from jumpbox
  * Restricted outbound connectivity
* **Private Endpoint** secures storage account access
* Storage access restricted to:

  * Core subnet
  * Management subnet
  * Temporary client IP for uploads

This mirrors enterprise segmentation and least-privilege network access patterns.

---

## 🖥️ Virtual Machines

### 1️⃣ Domain Controller (zht.internal)

* Active Directory Domain Services
* DNS
* Organizational Units (OUs)
* Security groups:

  * Clinicians
  * LabTechs
* Sample domain users:

  * DrSmith
  * LabTech1

Used to simulate:

* Domain authentication
* Group-based file permissions
* Identity-driven access control

---

### 2️⃣ Legacy Windows Server (EMR Workload)

Represents a traditional hospital EMR application server.

Components:

* SQL Server 2019 Express

  * Database: **EMR_DB**
  * Sample Patients table
* IIS Web Server

  * Lightweight ASP.NET demo portal
  * Reads from EMR_DB
  * Reads from SMB shares
  * Connects to Linux SQL instance
* SMB File Shares:

  * `EMR_Scans`
  * `LabResults`

This workload demonstrates:

* Application-to-database dependencies
* Cross-server SQL communication
* File share access controlled by AD groups
* Dependency discovery scenarios for Azure Migrate

---

### 3️⃣ Linux Application Server

Simulates a modern appointment and billing system.

Components:

* SQL Server 2019 Express

  * Database: **BillingDB**
  * Sample schema and data
* Node.js / Express application

  * `/appointments` endpoint
  * Queries BillingDB
* Nginx reverse proxy (to be implemented)

Demonstrates:

* Application → SQL dependency mapping
* Cross-platform SQL workloads
* Mixed Windows/Linux environment

---

### 4️⃣ Jumpbox VM

Administrative access point.

* Only public-facing VM
* RDP to Windows servers
* SSH to Linux server
* Mimics enterprise segmentation model

Security considerations in production would include:

* MFA enforcement
* OS hardening
* SIEM monitoring
* Restricted outbound traffic

---

## 💾 Storage & Script Delivery

A dedicated Azure Storage Account is deployed for:

* SQL installation scripts
* IIS configuration scripts
* Linux deployment scripts

Security controls:

* Private endpoint enabled
* Default deny network access
* Subnet restrictions
* Temporary client IP access for uploads

VM Custom Script Extensions retrieve deployment scripts securely during provisioning.

---

## 🛠️ Workload Simulation Details

### Windows SQL (EMR_DB)

* Installs SQL Server Express
* Creates EMR_DB
* Creates Patients table
* Inserts sample record
* Ensures SQL service availability

Purpose:

* Enables dependency detection
* Simulates EMR data workload

---

### IIS EMR Portal

* Lightweight ASP.NET application
* Connects to:

  * Local SQL instance (EMR_DB)
  * Linux SQL instance (BillingDB)
  * SMB file shares
* Demonstrates:

  * Cross-server dependencies
  * File + database hybrid workloads

---

### Linux SQL (BillingDB)

* Installs SQL Server Express
* Creates BillingDB
* Initializes sample schema
* Inserts demo data

---

### Node.js Appointment Portal

* Express-based application
* Connects to BillingDB
* Exposes API endpoint for appointment data
* Demonstrates app → SQL mapping for migration assessment

---

### Active Directory Simulation

Scripts configure:

* Domain: `zht.internal`
* OUs
* Security groups
* Sample users
* SMB share permissions aligned to AD groups

File shares simulate:

| Share      | Purpose               | Access Model                      |
| ---------- | --------------------- | --------------------------------- |
| EMR_Scans  | Scanned patient forms | Clinicians Modify                 |
| LabResults | Restricted lab data   | LabTechs Modify / Clinicians Read |

Demonstrates:

* RBAC modeling
* Share-level and NTFS permissions
* Identity-based workload discovery

---

## 🔐 Security Considerations (Lab vs Production)

This lab simulates enterprise architecture patterns but is intentionally simplified.

In production environments:

* SQL Express would be replaced with Standard/Enterprise
* TLS and certificate management would be enforced
* Service accounts would replace SA usage
* Secrets would be stored in secure vault systems
* Jumpboxes would require MFA and monitoring
* Outbound traffic would be tightly controlled

This lab focuses on architectural modeling and migration readiness, not production hardening.

---

## 🚀 Deployment

Terraform provisions:

* Resource group
* Virtual network and subnets
* NSGs
* Storage account
* Private endpoint
* Domain Controller VM
* Windows EMR VM
* Linux SQL VM
* Jumpbox VM
* Script upload and execution configuration

The deployment is repeatable and designed for safe teardown.

---

## 🧪 What This Lab Enables

* Azure Migrate discovery & assessment
* Dependency visualization
* SQL modernization path testing
* File share migration rehearsal
* Hybrid Windows/Linux workload mapping
* Identity-based access validation

---

## 🧹 Cleanup

To remove all deployed infrastructure:

```bash
terraform destroy -var="client_ip=$(curl -4 -s ifconfig.me)"
```

Or delete the resource group manually.

---

## Folder structure

```
/
├── main.tf                      ← root orchestration (calls modules, renders web.config.tpl and config.json.tpl)
├── variables.tf                 ← root variable definitions
├── outputs.tf                   ← root outputs (e.g., connection strings, IPs)
├── terraform.tfvars             ← environment-specific values (IPs, SA password, etc.)
├── README.md
├── web.config.tpl               ← Terraform template for IIS connection strings
│
├── /modules
│    ├── /windowsvm
│    │     ├── main.tf           ← Windows VM resource + provisioners (IIS, file copy)
│    │     ├── variables.tf      ← module inputs (admin creds, web_config_path, etc.)
│    │     ├── outputs.tf        ← module outputs (VM name, IP)
│    │
│    ├── /linuxvm
│    │     ├── main.tf           ← Linux VM resource + provisioners (runs install-sql-linux.sh)
│    │     ├── variables.tf
│    │     ├── outputs.tf
│    │
│    ├── /jumpbox
│    │     ├── main.tf           ← Jumpbox VM resource
│    │     ├── variables.tf
│    │     ├── outputs.tf
│
├── /scripts
│    ├── install-sql.ps1         ← uploaded, run manually (Windows SQL)
│    ├── deploy-app.sh           ← auto-run, deploys Node.js demo app
│    ├── enable-iis.ps1          ← auto-run, deploys ASP.NET demo app (no hard-coded conn strings)
│    └── install-sql-linux.sh    ← auto-run, installs SQL Server on Linux VM + BillingDB
│
└── /manual-scripts
     ├── create-file-share.ps1       ← auto-run, creates EMR_Scans + sample.txt
     ├── create-adgroups-users.ps1   ← auto-run, creates OUs, AD Groups and users
     ├── install-ad.ps1              ← auto-run, sets up active directory

```

---

## 📌 Key Takeaways

* Realistic healthcare workload modeling
* Identity-driven access simulation
* Cross-platform dependency mapping
* Secure network segmentation
* Repeatable infrastructure as code

## 📘 Detailed Deployment Guide

For full environment build instructions, see:

👉 [Deployment Guide](docs/deployment-guide.md)

This repository supports migration assessment exercises and demonstrates enterprise-grade architectural thinking in a controlled Azure sandbox.



# Zenith HealthTech – Cloud Modernization Simulation

## Overview

This repository simulates the modernization journey of a mid-sized healthcare organization transitioning from a tightly coupled on-premises environment to Azure.

The project mirrors a realistic enterprise healthcare architecture, including:

* A Windows Server VM hosting an IIS-based EMR application and SQL Server
* A Linux VM running a Node.js patient appointment portal and SQL Server on Linux
* Active Directory for identity and access control
* Segmented virtual networking
* Azure Migrate for structured discovery and readiness assessment

The goal of this project is not simply to deploy infrastructure, but to demonstrate:

* Workload inventory and dependency analysis
* Architectural risk identification
* Compliance-aware modernization planning
* Migration readiness validation using Azure Migrate

This repository supports the blog series:

**From On-Prem to the Cloud: Assessing Zenith HealthTech’s Readiness**

---

## Architecture Summary

The simulated environment reflects a realistic two-tier healthcare workload design.

### Core Workloads

**Windows Server VM**

* IIS-hosted EMR web application
* SQL Server (transactional clinical database)
* Local file storage paths for clinical attachments
* Domain-joined to Active Directory

**Linux VM**

* Node.js patient appointment portal
* SQL Server on Linux (scheduling and reporting database)
* Cross-VM synchronization with the EMR database

### Supporting Components

* Virtual Network with segmented subnets
* Domain Controller (Active Directory)
* Network Security Groups
* Azure Migrate appliance and assessment project
* Log Analytics workspace

The architecture intentionally mirrors enterprise healthcare environments where clinical systems, patient-facing services, and identity infrastructure are logically separated.

---

## Repository Structure

```text
zenith-healthtech-modernization/
│
├── zenith-onprem/
│   └── README.md        → On-Prem Simulation Deployment Guide
│
├── zenith-migrate/
│   └── README.md        → Azure Migrate Deployment Guide
│
└── README.md            → Project Overview (this file)
```

---

## Project Components

### 1. On-Prem Simulation (terraform-onprem-sim)

This Terraform project deploys a segmented virtual network and two primary workload VMs representing a legacy healthcare environment.

It includes:

* Windows Server VM (EMR + SQL)
* Linux VM (Node.js + SQL on Linux)
* Active Directory domain setup
* Subnet segmentation
* Basic network controls

📘 Detailed setup instructions are available here:
👉 `zenith-onprem/README.md`

---

### 2. Azure Migrate Assessment Environment (terraform-migrate)

This Terraform project deploys the resources required to perform structured discovery and readiness assessment using Azure Migrate.

It includes:

* Azure Migrate project
* Migration appliance VM
* Log Analytics workspace
* Required networking and permissions

📘 Deployment and configuration steps are available here:
👉 `zenith-migrate/README.md`

---

## Intended Learning Outcomes

This project demonstrates:

* Designing a segmented enterprise-style network in Azure
* Modeling tightly coupled application and database workloads
* Simulating hybrid identity considerations
* Performing Azure Migrate discovery and dependency mapping
* Identifying modernization constraints before migration

It is designed for educational and portfolio purposes and does not contain real patient data.

---

## Blog Series Context

This repository accompanies a two-part blog series:

**Blog 1 – Understanding the Starting Point**
Documents the legacy architecture, workload inventory, and compliance boundaries.

**Blog 2 – Validating Assumptions with Azure Migrate**
Introduces structured discovery, dependency mapping, and readiness assessment.

---

## Prerequisites

* Azure subscription
* Terraform installed locally
* Azure CLI authenticated
* Basic familiarity with Active Directory and SQL Server configuration

---

## Important Notes

* Sensitive values such as SQL passwords are stored in `terraform.tfvars`, which is excluded via `.gitignore`.
* This project simulates an on-premises environment inside Azure for controlled experimentation.
* No production-grade security hardening is implemented beyond demonstration scope.

---

## License

This project is provided for educational and demonstration purposes.

---


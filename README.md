# ☁️ Azure Cloud Security Lab

A hands-on cloud security lab that provisions a small Azure environment, validates connectivity, and hardens the setup using Network Security Groups (NSGs), Wireshark, and Nmap.

---

## 📌 Lab Overview

In this lab I deployed a secure test environment in Microsoft Azure and used network analysis tools to verify that only intended traffic was allowed. The goal was to practice:

- Designing a segmented virtual network
- Locking down inbound and outbound access with NSGs
- Validating connectivity and firewall rules with Nmap
- Inspecting packet flows with Wireshark on a jump host

---

## 🧰 Tools & Technologies

- **Microsoft Azure**
  - Virtual Networks (VNets)
  - Subnets
  - Network Security Groups (NSGs)
  - Azure Virtual Machines (Linux)
- **Kali/Ubuntu VM** as jump box
- **Wireshark** for packet capture
- **Nmap** for port scanning and validation
- **Azure CLI** for automation (`az`)

---

## 🏗️ Lab Architecture

- One Azure VNet with:
  - `jump-subnet` – public-facing jump box with restricted SSH access
  - `app-subnet` – internal application VM, no direct public exposure
- NSGs attached to subnets/VM NICs:
  - Allow SSH only from a specific IP range
  - Allow HTTP/HTTPS only to the app VM (optional)
  - Deny all other inbound traffic by default
- Local machine → Jump Box → App VM (SSH over private IP)

---

## 📁 Repository Structure

```text
azure-cloud-security-lab/
 ┣ 📂 scripts
 ┃ ┣ azure_setup.sh          # Azure CLI script to create the lab
 ┃ ┣ nmap_scan.sh            # Sample Nmap validation script
 ┃ ┗ wireshark_notes.md      # Notes on capturing traffic
 ┣ 📂 reports
 ┃ ┗ hardening-report.md     # Example write-up of what was tested and secured
 ┣ 📜 README.md
```

---

## ▶️ How to Use

> ⚠️ Note: This is a **learning lab**. Costs may apply in Azure.  
> Remember to delete the resource group when finished.

1. **Log in to Azure CLI**

   ```bash
   az login
   az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
   ```

2. **Run the setup script**

   ```bash
   cd scripts
   bash azure_setup.sh
   ```

   This will:
   - Create a resource group
   - Create a VNet with two subnets
   - Create a jump box VM and an app VM
   - Create and apply NSGs with basic secure rules

3. **Connect to the jump box**

   ```bash
   ssh azureuser@<JUMPBOX_PUBLIC_IP>
   ```

4. **From the jump box, SSH into the app VM**

   ```bash
   ssh azureuser@10.0.2.4   # example private IP from app-subnet
   ```

5. **Run Nmap scans**

   From your local machine or the jump box, use `nmap_scan.sh` to validate which ports are open.

6. **Capture traffic with Wireshark**

   - Run Wireshark on your local machine or install it on the jump box.
   - Observe how NSG rule changes affect the flows.

---

## ✅ What I Practiced

- Configuring Azure VNets, subnets, and NSGs from the command line
- Building a simple hub-and-spoke style access pattern (jump box → internal VM)
- Using Nmap to validate that only required ports are reachable
- Using Wireshark to inspect SSH/HTTP traffic and confirm blocking behavior

---

## 🔗 Author

**Tejas Hindlekar**  
Cybersecurity & Cloud Security Enthusiast  
Azure • Wireshark • Nmap • Network Security

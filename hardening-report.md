# Azure Cloud Security Lab – Hardening Report

## 1. Overview
This document summarizes the configuration and validation steps performed in an Azure cloud security lab. The focus was on securing access using Network Security Groups (NSGs) and validating connectivity with Nmap and Wireshark.

## 2. Environment Summary
- Azure Resource Group for all lab assets
- One virtual network (VNet) with two subnets:
  - `jump-subnet` for the public-facing jump box
  - `app-subnet` for the internal application VM
- NSGs applied at subnet/NIC level
- Tooling:
  - Nmap for port scanning
  - Wireshark for packet inspection

## 3. Security Controls Implemented
- Restricted SSH (port 22) access to the jump box from a single public IP.
- Denied all other inbound traffic to the jump box by default.
- Allowed SSH to the app VM only from the jump subnet.
- (Optional) Allowed HTTP (port 80) to the app VM for testing web access.
- Confirmed default outbound rules were in place for necessary updates.

## 4. Validation Steps
1. **Port Scanning with Nmap**
   - Verified that only port 22 was open on the jump box from the authorized IP.
   - Confirmed that the app VM was not reachable directly from the internet.
   - Confirmed internal SSH connectivity from jump box → app VM.

2. **Traffic Inspection with Wireshark**
   - Observed SSH traffic to the jump box.
   - Confirmed that blocked ports did not complete TCP handshakes.
   - (If HTTP enabled) Observed clear separation between allowed HTTP traffic and blocked ports.

## 5. Results
- NSG rules effectively limited external exposure to just SSH on the jump box.
- Internal-only access model for the app VM was successfully enforced.
- No unexpected open ports were discovered during Nmap scans.

## 6. Conclusions
This lab showed how Azure networking and NSGs can be combined with classic tools like Nmap and Wireshark to create and validate a secure cloud environment. The same pattern can be extended to larger environments with multiple application tiers and stricter segmentation.

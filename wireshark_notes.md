# Wireshark Notes for Azure Cloud Security Lab

## Goal
Use Wireshark to verify that Network Security Group (NSG) rules are working as expected and that only intended traffic is allowed.

## Suggested Steps

1. **Capture on your local interface** while connecting to the jump box over SSH.
2. Apply filters such as:
   - `tcp.port == 22` (SSH)
   - `tcp.port == 80` (HTTP)
   - `ip.addr == <JUMPBOX_PUBLIC_IP>`
3. Observe the TCP handshake and SSH session.
4. Change NSG rules in Azure (for example, temporarily block port 22) and watch how new SSH attempts fail.
5. If you enable HTTP on the app VM, capture HTTP requests to verify that only allowed hosts/ports are reachable.

## Useful Display Filters

- `tcp.flags.syn == 1`
- `tcp.flags.reset == 1`
- `icmp`
- `http.request.method`

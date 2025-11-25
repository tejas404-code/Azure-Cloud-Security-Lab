#!/usr/bin/env bash
# azure_setup.sh
# Simple Azure CLI script to provision a small secure lab environment.

set -e

# === CONFIGURABLE VARIABLES ===
LOCATION="eastus"
RESOURCE_GROUP="rg-azure-security-lab"
VNET_NAME="vnet-security-lab"
VNET_CIDR="10.0.0.0/16"
JUMP_SUBNET_NAME="jump-subnet"
JUMP_SUBNET_CIDR="10.0.1.0/24"
APP_SUBNET_NAME="app-subnet"
APP_SUBNET_CIDR="10.0.2.0/24"
JUMP_VM_NAME="jump-vm"
APP_VM_NAME="app-vm"
ADMIN_USERNAME="azureuser"
# IMPORTANT: Use SSH keys in real environments
SSH_KEY_PATH="$HOME/.ssh/id_rsa.pub"

# === CHECKS ===
if [ ! -f "$SSH_KEY_PATH" ]; then
  echo "[!] SSH public key not found at $SSH_KEY_PATH"
  echo "    Generate one with: ssh-keygen -t rsa -b 4096"
  exit 1
fi

echo "[+] Using SSH key at: $SSH_KEY_PATH"

# === RESOURCE GROUP ===
echo "[+] Creating resource group: $RESOURCE_GROUP"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION"

# === VNET & SUBNETS ===
echo "[+] Creating virtual network and subnets"
az network vnet create   --resource-group "$RESOURCE_GROUP"   --name "$VNET_NAME"   --address-prefix "$VNET_CIDR"   --subnet-name "$JUMP_SUBNET_NAME"   --subnet-prefix "$JUMP_SUBNET_CIDR"

az network vnet subnet create   --resource-group "$RESOURCE_GROUP"   --vnet-name "$VNET_NAME"   --name "$APP_SUBNET_NAME"   --address-prefix "$APP_SUBNET_CIDR"

# === NSGs ===
JUMP_NSG="nsg-jump"
APP_NSG="nsg-app"

echo "[+] Creating NSG for jump box"
az network nsg create   --resource-group "$RESOURCE_GROUP"   --name "$JUMP_NSG"

echo "[+] Allowing SSH from current public IP to jump box"
MY_IP=$(curl -s https://api.ipify.org)
az network nsg rule create   --resource-group "$RESOURCE_GROUP"   --nsg-name "$JUMP_NSG"   --name "Allow-SSH-From-My-IP"   --priority 100   --access Allow   --protocol Tcp   --direction Inbound   --source-address-prefixes "$MY_IP/32"   --source-port-ranges "*"   --destination-address-prefixes "*"   --destination-port-ranges 22

echo "[+] Deny all other inbound traffic to jump box (via default rules)"

echo "[+] Creating NSG for app subnet"
az network nsg create   --resource-group "$RESOURCE_GROUP"   --name "$APP_NSG"

echo "[+] Allowing SSH from jump subnet to app subnet"
az network nsg rule create   --resource-group "$RESOURCE_GROUP"   --nsg-name "$APP_NSG"   --name "Allow-SSH-From-Jump-Subnet"   --priority 100   --access Allow   --protocol Tcp   --direction Inbound   --source-address-prefixes "$JUMP_SUBNET_CIDR"   --source-port-ranges "*"   --destination-address-prefixes "*"   --destination-port-ranges 22

echo "[+] (Optional) Allow HTTP to app subnet"
az network nsg rule create   --resource-group "$RESOURCE_GROUP"   --nsg-name "$APP_NSG"   --name "Allow-HTTP"   --priority 110   --access Allow   --protocol Tcp   --direction Inbound   --source-address-prefixes "*"   --source-port-ranges "*"   --destination-address-prefixes "*"   --destination-port-ranges 80

# === CREATE PUBLIC IP & NICs ===
echo "[+] Creating public IP for jump box"
az network public-ip create   --resource-group "$RESOURCE_GROUP"   --name "${JUMP_VM_NAME}-pip"   --sku Basic   --allocation-method Static

echo "[+] Creating NICs"
az network nic create   --resource-group "$RESOURCE_GROUP"   --name "${JUMP_VM_NAME}-nic"   --vnet-name "$VNET_NAME"   --subnet "$JUMP_SUBNET_NAME"   --network-security-group "$JUMP_NSG"   --public-ip-address "${JUMP_VM_NAME}-pip"

az network nic create   --resource-group "$RESOURCE_GROUP"   --name "${APP_VM_NAME}-nic"   --vnet-name "$VNET_NAME"   --subnet "$APP_SUBNET_NAME"   --network-security-group "$APP_NSG"

# === CREATE VMs ===
echo "[+] Creating jump box VM"
az vm create   --resource-group "$RESOURCE_GROUP"   --name "$JUMP_VM_NAME"   --nics "${JUMP_VM_NAME}-nic"   --image Ubuntu2204   --admin-username "$ADMIN_USERNAME"   --ssh-key-values "$SSH_KEY_PATH"

echo "[+] Creating app VM (no public IP)"
az vm create   --resource-group "$RESOURCE_GROUP"   --name "$APP_VM_NAME"   --nics "${APP_VM_NAME}-nic"   --image Ubuntu2204   --admin-username "$ADMIN_USERNAME"   --ssh-key-values "$SSH_KEY_PATH"   --no-wait

echo "[+] Fetching jump box public IP"
JUMP_IP=$(az vm show -d -g "$RESOURCE_GROUP" -n "$JUMP_VM_NAME" --query publicIps -o tsv)

echo ""
echo "[+] Lab deployment complete."
echo "    Jump box: $JUMP_VM_NAME  Public IP: $JUMP_IP"
echo "    App VM:   $APP_VM_NAME   (reachable via private IP from jump box)"
echo ""
echo "SSH into jump box:"
echo "    ssh $ADMIN_USERNAME@$JUMP_IP"

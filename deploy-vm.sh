#!/bin/bash

RESOURCE_GROUP="rg-agrovista"
VM_NAME="vm-agrovista"
LOCATION="spaincentral"
VM_SIZE="Standard_B2s_v2"
IMAGE="Ubuntu2404"
ADMIN_USER="admlnx"
ADMIN_PASS="Agrovista@2tds2026"
VNET_NAME="vnet-agrovista"
NSG_NAME="nsg-agrovista"
PUBLIC_IP_NAME="pip-agrovista"

echo "[1/5] Criando Resource Group..."
az group create --name $RESOURCE_GROUP --location $LOCATION

echo "[2/5] Criando VM Ubuntu..."
az vm create \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --image $IMAGE \
  --size $VM_SIZE \
  --authentication-type password \
  --admin-username $ADMIN_USER \
  --admin-password $ADMIN_PASS \
  --vnet-name $VNET_NAME \
  --nsg $NSG_NAME \
  --public-ip-address $PUBLIC_IP_NAME \
  --public-ip-sku Standard \
  --tags "projeto=agrovista" "turma=2tds" "rm=rm564063"

echo "[3/5] Abrindo portas..."
az vm open-port --resource-group $RESOURCE_GROUP --name $VM_NAME --port 22 --priority 1000
az vm open-port --resource-group $RESOURCE_GROUP --name $VM_NAME --port 8080 --priority 1001
az vm open-port --resource-group $RESOURCE_GROUP --name $VM_NAME --port 1521 --priority 1002
az vm open-port --resource-group $RESOURCE_GROUP --name $VM_NAME --port 81 --priority 1003

echo "[4/5] Configurando alerta de CPU..."
VM_ID=$(az vm show -g $RESOURCE_GROUP -n $VM_NAME --query id -o tsv)
az monitor metrics alert create \
  -n Alert-CPU-Agrovista \
  -g $RESOURCE_GROUP \
  --scopes $VM_ID \
  --description "CPU acima de 90% por 5min" \
  --condition "avg Percentage CPU > 90" \
  --window-size 5m \
  --evaluation-frequency 1m

echo "[5/5] Coletando IP publico..."
PUBLIC_IP=$(az vm show \
  --resource-group $RESOURCE_GROUP \
  --name $VM_NAME \
  --show-details \
  --query publicIps \
  --output tsv)

echo ""
echo "============================================"
echo "  VM criada com sucesso!"
echo "  IP Publico: $PUBLIC_IP"
echo "  SSH: ssh $ADMIN_USER@$PUBLIC_IP"
echo "  Senha: $ADMIN_PASS"
echo "============================================"


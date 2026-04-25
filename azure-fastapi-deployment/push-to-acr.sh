#!/bin/bash
# Script para subir la imagen Docker construida a Azure Container Registry (ACR)

VERSION="1.0.0"
IMAGE_NAME="fastapi-app"
ACR_NAME="fastapiacr${RANDOM}"
RESOURCE_GROUP="rg-fastapi-deployment"
LOCATION="eastus"

set -e

echo "=============== PREPARANDO PUSH A ACR ==============="
echo "-> ACR Name: $ACR_NAME"

# az login

echo "-> Verificando/Creando Resource Group $RESOURCE_GROUP"
az group create --name $RESOURCE_GROUP --location $LOCATION --output none

echo "-> Creando ACR $ACR_NAME si no existe..."
az acr create --resource-group $RESOURCE_GROUP --name $ACR_NAME --sku Basic --admin-enabled true --output none

echo "-> Haciendo login en ACR $ACR_NAME..."
az acr login --name $ACR_NAME

ACR_LOGIN_SERVER=$(az acr show --name $ACR_NAME --resource-group $RESOURCE_GROUP --query "loginServer" --output tsv)

echo "-> Tagueando imágenes para ACR destino: $ACR_LOGIN_SERVER"
docker tag ${IMAGE_NAME}:${VERSION} ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${VERSION}
docker tag ${IMAGE_NAME}:latest ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest

echo "-> Subiendo tags a ACR"
docker push ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${VERSION}
docker push ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:latest

echo "-----------------------------------------------"
echo "=============== PUSH COMPLETADO ==============="
echo "-> Verificando imágenes subidas en el ACR:"
az acr repository list --name $ACR_NAME --output table
echo "-> Detalle de versiones subidas:"
az acr repository show-tags --name $ACR_NAME --repository ${IMAGE_NAME} --output table

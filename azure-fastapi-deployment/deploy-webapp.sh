#!/bin/bash
# Script para crear una Web App a partir de la imagen Docker en ACR

VERSION="1.0.0"
IMAGE_NAME="fastapi-app"
ACR_NAME="fastapiacr..."
RESOURCE_GROUP="rg-fastapi-deployment"
LOCATION="eastus"
APP_SERVICE_PLAN="plan-fastapi-deployment"
WEB_APP_NAME="webapp-fastapi-${RANDOM}"

set -e

echo "=============== INICIANDO DEPLOYMENT A WEB APP ==============="
if [ "$ACR_NAME" = "fastapiacr..." ]; then
    echo "ERROR: Por favor reemplaza ACR_NAME en este script con tu nombre de ACR real generado en el paso anterior."
    exit 1
fi

ACR_LOGIN_SERVER=$(az acr show --name $ACR_NAME --resource-group $RESOURCE_GROUP --query "loginServer" --output tsv)
ACR_USERNAME=$(az acr credential show --name $ACR_NAME --resource-group $RESOURCE_GROUP --query "username" --output tsv)
ACR_PASSWORD=$(az acr credential show --name $ACR_NAME --resource-group $RESOURCE_GROUP --query "passwords[0].value" --output tsv)

echo "-> Verificando/Creando Resource Group $RESOURCE_GROUP"
az group create --name $RESOURCE_GROUP --location $LOCATION --output none

echo "-> Creando App Service Plan ($APP_SERVICE_PLAN, Tier B1)"
az appservice plan create --name $APP_SERVICE_PLAN \
    --resource-group $RESOURCE_GROUP \
    --location $LOCATION \
    --sku B1 \
    --is-linux \
    --output none

echo "-> Creando Web App basada en contenedor ($WEB_APP_NAME)"
az webapp create --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --plan $APP_SERVICE_PLAN \
    --container-image-name ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${VERSION} \
    --container-registry-user ${ACR_USERNAME} \
    --container-registry-password ${ACR_PASSWORD} \
    --output none

echo "-> Habilitando CORS para permitir todas las peticiones (*)"
az webapp cors add --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --allowed-origins "*" \
    --output none

echo "-> Configurando WEBSITES_PORT a 8000 (puerto expuesto en Dockerfile)"
az webapp config appsettings set --name $WEB_APP_NAME \
    --resource-group $RESOURCE_GROUP \
    --settings WEBSITES_PORT=8000 \
    --output none

echo "-----------------------------------------------"
echo "=============== DEPLOY MMENT FINALIZADO ==============="
echo "-> Tu aplicación se ha desplegado correctamente."
echo "-> Puedes acceder a ella en la siguiente URL:"
echo "   https://${WEB_APP_NAME}.azurewebsites.net"
echo "-> Prueba la ruta healthcheck: https://${WEB_APP_NAME}.azurewebsites.net/health"

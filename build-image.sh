#!/bin/bash
VERSION="1.0.0"
IMAGE_NAME="fastapi-app"

set -e

echo "=============== INICIANDO BUILD ==============="
echo "-> Preparando para construir la imagen $IMAGE_NAME con versión $VERSION"
echo "-----------------------------------------------"

docker build -t ${IMAGE_NAME}:${VERSION} .

echo "-> Agregando tag 'latest' a la imagen"
docker tag ${IMAGE_NAME}:${VERSION} ${IMAGE_NAME}:latest

echo "-----------------------------------------------"
echo "=============== BUILD FINALIZADO ==============="
echo "-> Imágenes listas localmente:"
docker images | grep ${IMAGE_NAME}

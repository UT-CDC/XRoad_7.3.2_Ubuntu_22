#!/bin/bash

BASE_DIR="opt"
REPO_URL="https://github.com/UT-CDC/XRoad_7.3.2_Ubuntu_22/releases/download/mirror-main-ff7898e/ubuntu22.04.zip"
HASH="135a7a29eec204f92e391121b5e2faef605105863c473c0618ea6cc1c023fee2"


echo "================================================="
echo "=== Iniciando Migración X-Road Central Server ==="
echo "===             7.2.2 - 7.3.2                 ==="
echo "================================================="
echo -e "\n"

if [ -d "/$BASE_DIR/ubuntu22.04" ]; then
    rm -rf "/$BASE_DIR/ubuntu22.04"
    echo "🧹 libera espacio /$BASE_DIR/ubuntu22.04"
fi

if [ -f "/$BASE_DIR/ubuntu22.04.zip" ]; then
    rm -f "/$BASE_DIR/ubuntu22.04.zip"
    echo "🧹 elimina archivo /$BASE_DIR/ubuntu22.04.zip"
fi

echo "===================================================="
echo "=  Desactiva repositorios APT anteriores de X-Road ="
echo "===================================================="
sudo sed -i "\\@$BASE_DIR/ubuntu22.04@s@^@# @" /etc/apt/sources.list
sleep 2; echo -e "\n"

# Instalar herramientas necesarias
echo "Instalando herramientas necesarias..."
echo -e "\n"
apt-get update
apt -y install dpkg-dev
apt --assume-yes install acl curl apt-transport-https locales aptitude software-properties-common
echo -e "\n"

echo "======================================="
echo "=  Descargando paquetes X-ROAD  7.3.2 ="
echo "======================================="
wget -P /$BASE_DIR/ "$REPO_URL" 
echo "✅ Descarga completada...."
sleep 2; echo -e "\n"

CALCULATED_HASH=$(sha256sum "/$BASE_DIR/ubuntu22.04.zip" | awk '{print $1}')
if [ "$HASH" = "$CALCULATED_HASH" ]; then
    echo "✅ Verificación correcta integridad de archivo."
else
    echo "❌ Error: el hash NO coincide."
    echo "Esperado:   $HASH"
    echo "Calculado:  $CALCULATED_HASH"
    exit 1
fi
echo -e "\n"

# Detener servicios de X-Road
echo "Deteniendo servicios X-Road..."
#systemctl stop xroad-*

# Descomprimir el archivo
echo "Descomprimiendo archivo..."
unzip /opt/ubuntu22.04.zip -d /opt/

# Comprobamos que el directorio existe después de descomprimir
if [ ! -d "/$BASE_DIR/ubuntu22.04" ]; then
  echo "❌ Error: El directorio /$BASE_DIR/ubuntu22.04 no existe."
  exit 1
fi

sleep 2; echo -e "\n"
echo "🔒 Ajustando permisos..."
chmod a+rx /$BASE_DIR /$BASE_DIR/ubuntu22.04
chmod -R a+rX /$BASE_DIR/ubuntu22.04

echo "=================================================="
echo "=  Configurando repositorio local xroad 7.3.2    ="
echo "=================================================="
# Comentamos si está apuntando a ubuntu18 


sleep 2; echo -e "\n"
echo "deb [trusted=yes] file:///$BASE_DIR/ubuntu22.04 ./" | tee -a /etc/apt/sources.list
echo "#### Se ha modificado sources.list ####"

sleep 2; echo -e "\n"
echo "verifica linea escrita..."
tail -n 1 /etc/apt/sources.list


echo "==============================="
echo "= Generando Package dpkg-dev  ="
echo "==============================="
sleep 2; echo -e "\n"
cd /$BASE_DIR/ubuntu22.04
apt -y install dpkg-dev
dpkg-scanpackages . > Packages
sleep 2; echo -e "\n"

apt-get update

echo "======================================"
echo "=     Instalando central Server     ="
echo "======================================"
sleep 2; echo -e "\n"
apt -y install xroad-centralserver
sleep 4; echo -e "\n"


echo "==============================="
echo "=     Verificando puertos     ="
echo "==============================="
sleep 5; echo -e "\n"
ss -tnpl | grep -E '4000|80|443|5500|5577'
sleep 2; echo -e "\n"

#echo "======================================"
#echo "=     Validando servicios X-Road     ="
#echo "======================================"
#sleep 2; echo -e "\n"
#systemctl list-units "xroad*"
#sleep 2; echo -e "\n"

#Obteniendo direccion IP del servidor
IP=$(hostname -I | awk '{print $1}')

echo "==============================="
echo "=     Version instalada       ="
echo "==============================="
dpkg -l | grep xroad-centralserver  

echo "*****Instalación de Central Server finalizado*****"
echo -e "\n" ; sleep 2

echo "============================================================"
echo "=     Ingresar a -> https://$IP:4000/#/login      ="
echo "============================================================"
echo -e "\n" ; sleep 5


echo "=================================="
echo "=  Reiniciar instancia reboot    ="
echo "=================================="



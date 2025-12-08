#!/bin/bash


BASE_DIR="opt"

REPO_URL="https://github.com/UT-CDC/XRoad_7.3.2_Ubuntu_22/releases/download/mirror-main-ff7898e/ubuntu22.04.zip"
HASH="135a7a29eec204f92e391121b5e2faef605105863c473c0618ea6cc1c023fee2"


echo "==============================="
echo "=   Inicia  migracion 7.3.2   ="
echo "==============================="

if [ -d "/$BASE_DIR/ubuntu22.04" ]; then
    rm -rf "/$BASE_DIR/ubuntu22.04"
    echo "🧹 libera espacio /$BASE_DIR/ubuntu22.04"
    
    if [ -f "/$BASE_DIR/ubuntu22.04.zip" ]; then
        rm -f "/$BASE_DIR/ubuntu22.04.zip"
        echo "🧹 elimina archivo /$BASE_DIR/ubuntu22.04.zip"
    fi
fi

echo "======================================="
echo "=  Descargando paquetes X-ROAD  7.3.2 ="
echo "======================================="
sleep 2; echo -e "\n"
cd /$BASE_DIR

echo "=== Descarga repositorio wget==="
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

echo "📂 Descomprimiendo ubuntu22.04.zip..."
unzip /$BASE_DIR/ubuntu22.04.zip -d /$BASE_DIR/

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
sudo sed -i "\\@$BASE_DIR/ubuntu22.04@s@^@# @" /etc/apt/sources.list

sleep 2; echo -e "\n"
echo "deb [trusted=yes] file:///$BASE_DIR/ubuntu22.04 ./" | tee -a /etc/apt/sources.list
echo "#### Se ha modificado sources.list ####"
tail -n 1 /etc/apt/sources.list
sleep 2; echo -e "\n"

echo "==============================="
echo "= Generando Package dpkg-dev  ="
echo "==============================="
sleep 2; echo -e "\n"
cd /$BASE_DIR/ubuntu22.04
apt -y install dpkg-dev
dpkg-scanpackages . > Packages
sleep 2; echo -e "\n"


echo "================================="
echo "=     Actualizando paquetes...  ="
echo "================================="
sleep 2; echo -e "\n"
apt-get update; apt --assume-yes install acl curl apt-transport-https locales aptitude software-properties-common
sleep 2; echo -e "\n"


echo "======================================"
echo "=     Instalando Security Server     ="
echo "======================================"
sleep 2; echo -e "\n"
apt -y install xroad-securityserver
#apt -y install xroad-addon-opmonitoring
#echo -e "\n
#[message-log]
#max-loggable-body-size=20971520" >> /etc/xroad/conf.d/local.ini
sleep 2; echo -e "\n"

echo "======================================"
echo "=     Validando servicios X-Road     ="
echo "======================================"
sleep 2; echo -e "\n"
systemctl list-units "xroad*"
sleep 2; echo -e "\n"

echo "==============================="
echo "=     Verificando puertos     ="
echo "==============================="
sleep 5; echo -e "\n"
ss -tnpl | grep -E '4000|80|443|5500|5577'
sleep 2; echo -e "\n"

#Obteniendo direccion IP del servidor
IP=$(hostname -I | awk '{print $1}')

echo "==============================="
echo "=     Version instalada       ="
echo "==============================="
dpkg -l | grep xroad-securityserver  

echo "*****Instalación de Security Server finalizado*****"
echo -e "\n" ; sleep 2

echo "============================================================"
echo "=     Ingresar a -> https://$IP:4000/#/login      ="
echo "============================================================"
echo -e "\n" ; sleep 5
#!/bin/sh
# Instalador del servicio VoIP para UniFi OS
#
# Uso: sh install-voip.sh
#
set -e

# Directorio de los ficheros fuente
SRC_DIR="${1:-$(dirname "$(readlink -f "$0")")}"

echo "==========================================="
echo "  Instalador del servicio VoIP (udm-voip)"
echo "==========================================="
echo ""

# Verificar que estamos en UniFi OS
if command -v unifi-os > /dev/null 2>&1; then
    echo "error: Debes ejecutar este instalador dentro de UniFi OS."
    echo "Ejecuta primero: unifi-os shell"
    exit 1
fi

# Verificar que los ficheros fuente existen
for file in udm-voipd udm-voip udhcpc-voip.hook udm-voip.conf udm-voip.service; do
    if ! [ -f "$SRC_DIR/$file" ]; then
        echo "error: No se encuentra $SRC_DIR/$file"
        exit 1
    fi
done

echo "[1/6] Creando directorios..."
mkdir -p /usr/lib/udm-voip
mkdir -p /usr/bin

echo "[2/6] Copiando ficheros del daemon..."
cp "$SRC_DIR/udm-voipd" /usr/lib/udm-voip/udm-voipd
cp "$SRC_DIR/udhcpc-voip.hook" /usr/lib/udm-voip/udhcpc-voip.hook
chmod +x /usr/lib/udm-voip/udm-voipd
chmod +x /usr/lib/udm-voip/udhcpc-voip.hook

echo "[3/6] Instalando herramienta CLI..."
cp "$SRC_DIR/udm-voip" /usr/bin/udm-voip
chmod +x /usr/bin/udm-voip

echo "[4/6] Instalando configuración..."
if [ -f /etc/udm-voip.conf ]; then
    echo "  /etc/udm-voip.conf ya existe, se conserva la configuración actual."
    echo "  La nueva configuración se guarda en /etc/udm-voip.conf.new"
    cp "$SRC_DIR/udm-voip.conf" /etc/udm-voip.conf.new
else
    cp "$SRC_DIR/udm-voip.conf" /etc/udm-voip.conf
fi

echo "[5/6] Instalando servicio systemd..."
cp "$SRC_DIR/udm-voip.service" /etc/systemd/system/udm-voip.service
systemctl daemon-reload
systemctl enable udm-voip

echo "[6/6] Iniciando servicio..."
systemctl start udm-voip

echo ""
echo "==========================================="
echo "  Instalación completada"
echo "==========================================="
echo ""
echo "Configuración: /etc/udm-voip.conf"
echo ""
echo "Comandos útiles:"
echo "  udm-voip status      Ver estado del servicio"
echo "  udm-voip diagnose    Diagnóstico completo"
echo "  udm-voip restart     Reiniciar el servicio"
echo "  udm-voip uninstall   Desinstalar"
echo ""
echo "Para verificar el módulo SIP del kernel:"
echo "  lsmod | grep sip"
echo "  find /lib/modules/\$(uname -r) -name '*sip*'"
echo ""

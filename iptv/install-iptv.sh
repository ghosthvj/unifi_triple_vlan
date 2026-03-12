#!/bin/sh
# Instalador del servicio IPTV estático para UniFi OS
#
# Uso: sh install-iptv.sh
#

set -e

SRC_DIR="${1:-$(dirname "$(readlink -f "$0")")}"

echo "==========================================="
echo "  Instalador del servicio IPTV (udm-miptv)"
echo "==========================================="
echo ""

if command -v unifi-os > /dev/null 2>&1; then
    echo "error: Debes ejecutar este instalador dentro de UniFi OS."
    echo "Ejecuta primero: unifi-os shell"
    exit 1
fi

for file in udm-iptvd udm-iptv udm-iptv.conf udm-iptv.service; do
    if ! [ -f "$SRC_DIR/$file" ]; then
        echo "error: No se encuentra $SRC_DIR/$file"
        exit 1
    fi
done

echo "[1/6] Creando directorios..."
mkdir -p /usr/lib/udm-miptv
mkdir -p /usr/bin

echo "[2/6] Copiando ficheros del daemon..."
cp "$SRC_DIR/udm-iptvd" /usr/lib/udm-miptv/udm-iptvd
chmod +x /usr/lib/udm-miptv/udm-iptvd

echo "[3/6] Instalando herramienta CLI..."
cp "$SRC_DIR/udm-iptv" /usr/bin/udm-miptv
chmod +x /usr/bin/udm-miptv

echo "[4/6] Instalando configuración..."
if [ -f /etc/udm-miptv.conf ]; then
    echo "  /etc/udm-miptv.conf ya existe, se conserva la configuración actual."
    echo "  La nueva configuración se guarda en /etc/udm-miptv.conf.new"
    cp "$SRC_DIR/udm-iptv.conf" /etc/udm-miptv.conf.new
else
    cp "$SRC_DIR/udm-iptv.conf" /etc/udm-miptv.conf
fi

echo "[5/6] Instalando servicio systemd..."
cp "$SRC_DIR/udm-iptv.service" /etc/systemd/system/udm-miptv.service
systemctl daemon-reload
systemctl enable udm-miptv

echo "[6/6] Iniciando servicio..."
systemctl start udm-miptv

echo ""
echo "==========================================="
echo "  Instalación completada"
echo "==========================================="
echo ""
echo "Configuración: /etc/udm-miptv.conf"
echo ""
echo "Comandos de gestión:"
echo "  udm-miptv status      Ver estado del servicio"
echo "  udm-miptv diagnose    Diagnóstico completo (y estado del IGMP Proxy)"
echo "  udm-miptv restart     Reiniciar el servicio"
echo "  udm-miptv uninstall   Desinstalar"
echo ""
echo "NOTA IMPORTANTE PARA IPTV MULTICAST:"
echo "Este servicio asume que tienes instalado el binario 'improxy' o 'igmpproxy'"
echo "Si no están instalados, el Multicast (video de canales de TV) fallará."
echo "Comprueba su estado con: udm-miptv diagnose"
echo ""

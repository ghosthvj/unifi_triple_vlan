# Servicio VoIP para UniFi OS (Movistar)

Servicio independiente para gestionar la interfaz VLAN de VoIP en dispositivos
UniFi basados en UniFi OS. Diseñado para **Movistar España** (VLAN 3), pero
configurable para otros proveedores.

Funciona junto al servicio `udm-miptv` (IPTV) sin interferir con él. Ambos crean
VLANs diferentes sobre el mismo puerto WAN físico.

## Qué hace

1. Crea una interfaz VLAN (ID 3) sobre el puerto WAN de la fibra
2. Obtiene una dirección IP por DHCP en esa VLAN
3. Configura reglas NAT (iptables) para el tráfico VoIP
4. Carga el módulo del kernel `nf_nat_sip` para manejar correctamente el
   protocolo SIP a través de NAT (reescritura de cabeceras y puertos RTP)
5. Configura las rutas necesarias hacia los servidores VoIP
6. Se ejecuta como servicio systemd, arrancando automáticamente con el sistema

## Requisitos previos

- Dispositivo UniFi con UniFi OS (probado en **UCG MAX**)
- Acceso SSH al dispositivo
- Fibra de Movistar conectada al puerto WAN
- Internet (VLAN 6) ya configurado y funcionando desde la UI de UniFi

## Instalación

### 1. Copiar los ficheros al dispositivo

```bash
scp -r voip/ root@<IP_DEL_DISPOSITIVO>:/tmp/voip/
```

### 2. Conectar por SSH

```bash
ssh root@<IP_DEL_DISPOSITIVO>
```

### 3. Ejecutar el instalador

```bash
sh /tmp/voip/install-voip.sh
```

El instalador:
- Copia los scripts a `/usr/lib/udm-voip/`
- Instala la herramienta CLI en `/usr/bin/udm-voip`
- Crea la configuración en `/etc/udm-voip.conf` (si no existe ya)
- Registra y arranca el servicio systemd `udm-voip`

## Configuración

El fichero de configuración es `/etc/udm-voip.conf`. Edítalo según tu entorno:

```bash
nano /etc/udm-voip.conf
```

| Parámetro | Por defecto | Descripción |
|---|---|---|
| `VOIP_WAN_INTERFACE` | `eth4` | Puerto WAN físico (UCG MAX = `eth4`) |
| `VOIP_WAN_VLAN` | `3` | ID de la VLAN de VoIP |
| `VOIP_WAN_VLAN_INTERFACE` | `voip` | Nombre de la interfaz VLAN |
| `VOIP_WAN_DHCP` | `true` | Obtener IP por DHCP |
| `VOIP_WAN_DHCP_OPTIONS` | `-O staticroutes` | Opciones DHCP |
| `VOIP_WAN_RANGES` | `10.31.0.0/16` | Rangos IP a enrutar por la interfaz VoIP |
| `VOIP_LAN_INTERFACES` | `br0` | Interfaz LAN donde están los teléfonos |
| `VOIP_SIP_SERVER` | `10.31.255.134` | Servidor SIP de Movistar |
| `VOIP_SIP_PORT` | `5070` | Puerto SIP |
| `VOIP_SIP_DOMAIN` | `telefonica.net` | Dominio SIP |

> **Nota sobre `VOIP_WAN_RANGES`**: Solo incluye los rangos de IPs que deben
> enrutarse por la interfaz VoIP. No uses `10.0.0.0/8` si tienes otras redes
> `10.x` en tu LAN. Puedes añadir varios rangos separados por espacios.

Después de modificar la configuración, reinicia el servicio:

```bash
udm-voip restart
```

## Uso

### Comandos disponibles

```bash
udm-voip status      # Ver el estado del servicio
udm-voip diagnose    # Diagnóstico completo
udm-voip restart     # Reiniciar el servicio
udm-voip uninstall   # Desinstalar completamente
udm-voip help        # Mostrar ayuda
```

### Diagnóstico

El comando `diagnose` muestra información completa sobre:

- Configuración actual
- Estado de la interfaz VLAN (IP asignada, estado)
- Rutas configuradas
- Reglas NAT activas
- Estado del módulo SIP del kernel
- Conectividad con el servidor SIP de Movistar
- Últimos logs del servicio

```bash
udm-voip diagnose
```

### Verificar el módulo SIP del kernel

El módulo `nf_nat_sip` es necesario para que el NAT funcione correctamente con
SIP (reescritura de cabeceras y gestión de puertos RTP para el audio):

```bash
# Verificar si está cargado
lsmod | grep sip

# Buscar si existe en el kernel
find /lib/modules/$(uname -r) -name '*sip*'
```

## Desinstalación

```bash
udm-voip uninstall
```

Esto elimina los scripts y el servicio, pero **conserva** `/etc/udm-voip.conf`
por si deseas reinstalar más adelante. Para eliminarlo también:

```bash
rm /etc/udm-voip.conf
```

## Solución de problemas

1. **La interfaz VLAN no se crea**: Verifica que `VOIP_WAN_INTERFACE` es correcto
   para tu modelo (`eth4` en UCG MAX).

2. **No se obtiene IP por DHCP**: Confirma que la fibra está conectada y que la
   VLAN 3 es correcta para tu ISP.

3. **No hay audio en las llamadas**: Verifica que el módulo `nf_nat_sip` se ha
   cargado (`lsmod | grep sip`). Sin él, SIP puede establecer la señalización
   pero el audio (RTP) no pasará el NAT.

4. **Conflicto con otras redes 10.x**: Ajusta `VOIP_WAN_RANGES` para que solo
   incluya los rangos de Movistar VoIP (por defecto `10.31.0.0/16`).

5. **El servicio no arranca tras reiniciar el dispositivo**: Verifica que el
   servicio está habilitado: `systemctl enable udm-voip`.

## Licencia

GPLv2

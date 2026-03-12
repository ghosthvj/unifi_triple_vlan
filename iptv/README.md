# Servicio IPTV con IP estática para UniFi OS (Movistar)

Servicio independiente para gestionar la interfaz VLAN de IPTV estática en dispositivos
UniFi basados en UniFi OS. Diseñado para **Movistar España** (VLAN 2) y pensado como
reemplazo puramente estático de las versiones basadas en DHCP.

Funciona junto al servicio `udm-voip` (VoIP) sin interferir con él. Ambos crean
VLANs diferentes sobre el mismo puerto WAN físico.

## Qué hace

1. Crea una interfaz VLAN (ID 2) sobre el puerto WAN de la fibra (`eth4` por defecto).
2. Asigna permanentemente la IP estática configurada.
3. Añade la ruta por defecto hacia el gateway IPTV para todos
   los rangos de red especificados pre-configurados.
4. Configura reglas NAT e iptables FORWARD para el tráfico.
5. Inicia el Proxy IGMP (`improxy` o `igmpproxy`) para retransmitir las señales de video
   multicast de los canales desde la VLAN 2 hacia las interfaces de la LAN.
6. Se ejecuta como servicio systemd, arrancando automáticamente con el sistema.

## Requisitos previos

- Obtener los datos de tu interfaz IPTV del router de Movistar.
- Router con UniFi OS.
- FIBRA Movistar donde **la VLAN 2 envía la red IPTV**.
- Binarios de **improxy** o **igmpproxy** ya presentes en tu sistema UniFi OS.

## Instalación

### 1. Copiar los ficheros al dispositivo (UCG MAX u otro)

```bash
scp -r iptv/ root@<IP_DEL_DISPOSITIVO>:/tmp/iptv/
```

### 2. Conectar por SSH

```bash
ssh root@<IP_DEL_DISPOSITIVO>
```

### 3. Edita la configuración

Edita el fichero de configuración.
```bash
nano /tmp/iptv/udm-iptv.conf
```

### 4. Ejecutar el instalador

```bash
sh /tmp/iptv/install-iptv.sh
```

El instalador alojará la utilidad en `/usr/bin/udm-miptv` y dejará su configuración principal en `/etc/udm-miptv.conf`.

## Configuración y Operación

El fichero de configuración es `/etc/udm-miptv.conf`. Por favor, actualiza de inmediato
la directiva `IPTV_LAN_INTERFACES` si en lugar de tu principal red puente (p. ej., `br0`, `br5`) usas
otra LAN para instalar los decodificadores.

| Parámetro | Ejemplo | Descripción |
|---|---|---|
| `IPTV_WAN_INTERFACE` | `eth4` | Interfaz física WAN. |
| `IPTV_WAN_VLAN` | `2` | ID de VLAN usada para IPTV. |
| `IPTV_WAN_STATIC_IP` | `10.10.10.24/10` | IP privada + mascara asignada por tu proveedor. |
| `IPTV_WAN_GATEWAY` | `10.10.0.1` | Puerta de enlace hacia la infraestructura IPTV del ISP. |
| `IPTV_WAN_RANGES` | `10.128... 172.26...` | Direcciones IP remotas usadas por los canales. |
| `IPTV_IGMPPROXY_PROGRAM` | `igmpproxy` | Nombre del proxy para manejar tráfico multicast udp (canales de TV en directo). |

Todos los datos que necesitas se obtienen de la configuración del router de Movistar.

Una vez ajustados los valores, aplica un reinicio:
```bash
udm-miptv restart
```

## Uso y CLI
El equivalente de gestión a 'udm-voip' pero se llama **udm-miptv**:
```bash
udm-miptv status      # Ver el estado del servicio
udm-miptv diagnose    # Diagnóstico detallado del estado
udm-miptv restart     # Reiniciar
udm-miptv uninstall   # Borrarlo por completo del router y liberar archivos locales udm-miptv.
```

### Solucionar Problemas
1. **Los canales de IPTV no tienen imagen, solo la guía (EPG) funciona**:
El problema recae 100% sobre que el **Proxy IGMP** esté fallando. Valida la sección de proxy en `udm-miptv diagnose`. Revisa que la variable `IPTV_LAN_INTERFACES` incluya verdaderamente el nombre del puente `br` que conecta a los aparatos decodificadores en tu UniFi LAN (por ejemplo, `br0`).

2. **Diagnóstico falla y reporta `ALERTA: El binario improxy no está instalado...`**:
El software proxy que usa tu gateway no está instalado localmente. Asegúrate de tener instalado algunos de los paquetes `igmpproxy` o `improxy`

3. **No recibe servicios EPG (Guía ni VOD - Video on Demand)**:
Los servicios IP en un Deco de Movistar buscan un servidor DNS específico como el listado en la zona predeterminada (p. ej., `172.26.23.3`). Puedes añadir este DNS de Movistar explícitamente en el menú gráfico (Web UI) del panel Network de tu gateway, directamente en las **Custom DNS Servers** del DHCP Server que abastece el grupo IP donde está conectado el Decodificador de la Tele, para que resuelva peticiones como `.imagenio.es`.

## Licencia

GPLv2

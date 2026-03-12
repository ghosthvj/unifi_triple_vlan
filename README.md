# Multicast IPTV & VoIP para Movistar en UniFi OS

Este repositorio contiene dos servicios completamente independientes diseñados para configurar los servicios de **IPTV** (televisión multicasting) y **VoIP** (telefonía SIP) del proveedor **Movistar España** en routers con **UniFi OS**. 

Los scripts permiten que tu router gestione el tráfico directamente sobre el puerto WAN, creando dos interfaces adicionales para TV (VLAN 2) y Telefonía (VLAN 3) de manera limpia, transparente y usando servicios de `systemd`.

## Servicio IPTV Estático (VLAN 2)

Ubicado en el directorio `iptv/`, el servicio `udm-miptv` se encarga de:
- Crear la interfaz VLAN 2 para IPTV.
- Asignar la IP estática y rutas propietarias de Movistar.
- Gestionar las reglas NAT y Forward necesarias en el firewall.
- Levantar un proxy IGMP (`improxy` o `igmpproxy`) para retransmitir las señales de video Multicast desde la red de fibra hacia los decodificadores de tu red local (LAN).

[Leer más sobre la instalación y configuración de IPTV](iptv/README.md)

## Servicio VoIP DHCP (VLAN 3)

Ubicado en el directorio `voip/`, el servicio `udm-voip` se encarga de:
- Crear la interfaz VLAN 3 para Telefonía IP.
- Obtener dinámicamente la IP mediante DHCP (`udhcpc`) y registrar el Gateway correcto.
- Cargar automáticamente los módulos del kernel (`nf_nat_sip`) necesarios para que el audio y señalización de las llamadas atraviese el NAT.
- Redirigir el tráfico hacia el servidor SIP de Movistar (`10.31.255.134` / `telefonica.net`) asegurando que los teléfonos IP puedan registrarse y tener audio bidireccional.

[Leer más sobre la instalación y configuración de VoIP](voip/README.md)

---
*Nota: Ambos servicios incluyen sus instaladores rápidos (`sh install-iptv.sh` y `sh install-voip.sh`) y sus propias herramientas CLI de diagnóstico (`udm-miptv diagnose` y `udm-voip diagnose`).*

# Contributors
<a href="https://github.com/ghosthvj/unifi_triple_vlan/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=ghosthvj/unifi_triple_vlan" />
</a>

[contrib.rocks](https://contrib.rocks).

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=ghosthvj/unifi_triple_vlan&type=Date)](https://www.star-history.com/#ghosthvj/unifi_triple_vlan&Date)

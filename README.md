# Autenticador Automático de Portal

Script de autenticación automática para portales cautivos. Diseñado específicamente para sistemas linux que se conectan a redes WiFi escolares con portales de autenticación.

## 🚀 Características

- **Autenticación automática** al detectar el portal cautivo
- **Ejecución en el inicio** del sistema después de la conexión a red
- **Reconexión automática** cuando cambia el estado de la conexión
- **Múltiples intentos** con reintentos automáticos (3 intentos)
- **Logs detallados** en `/var/log/auth-portal.log`
- **Detección inteligente** usando `detectportal.firefox.com`

## 📦 Instalación

### Requisitos
- Sistema Linux (probado en Raspberry Pi)
- Conexión a red WiFi con portal cautivo
- Permisos de root para la instalación

### Pasos de instalación:

1. **Descargar los archivos:**
```bash
git clone https://github.com/gonzastd/auth-portal.git
cd auth-portal
```

2. **Ejecutar el instalador:**
```bash
sudo chmod +x ./install.sh
sudo ./install.sh
```

3. **Verificar si se instaló correctamente**
```bash
sudo systemctl status auth-portal.service
```

## Comandos Útiles
### Gestión del servicio
```bash
# Ver estado del servicio
sudo systemctl status auth-portal.service

# Ver logs en tiempo real
sudo tail -f /var/log/auth-portal.log

# Ejecutar autenticación manualmente
sudo /usr/local/bin/auth-portal.sh

# Ver logs del sistema
sudo journalctl -u auth-portal.service

# Reiniciar el servicio
sudo systemctl restart auth-portal.service
```
### Monitoreo
```bash
# Ver últimos eventos en los logs
sudo tail -20 /var/log/auth-portal.log

# Buscar errores en los logs
sudo grep "ERROR" /var/log/auth-portal.log

# Ver intentos de autenticación
sudo grep "Intento de autenticación" /var/log/auth-portal.log
```
### Diagnóstico
```bash
# Verificar conexión a internet
curl -I http://www.google.com

# Probar detección de portal manualmente
curl -I http://detectportal.firefox.com/canonical.html

# Ver archivos instalados
ls -la /usr/local/bin/auth-portal.sh
ls -la /etc/systemd/system/auth-portal*
```

## Estructura del sistema
```bash
/usr/local/bin/auth-portal.sh          # Script principal
/var/log/auth-portal.log               # Archivo de logs
/etc/systemd/system/auth-portal.service               # Servicio de inicio
/etc/systemd/system/auth-portal-trigger.service       # Servicio de triggers
/etc/systemd/system/auth-portal-net-trigger.path      # Monitor de red
```

## Configuración
### Parámetros ajustables en el script:

* `MAX_RETRIES=3` - Número máximo de intentos de autenticación

* `RETRY_DELAY=10` - Segundos entre intentos fallidos

* `LOG_FILE` - Ruta del archivo de logs

## Desinstalación
```bash
# Detener y deshabilitar servicios
sudo systemctl stop auth-portal.service
sudo systemctl stop auth-portal-net-trigger.path
sudo systemctl disable auth-portal.service
sudo systemctl disable auth-portal-net-trigger.path

# Remover archivos
sudo rm -f /usr/local/bin/auth-portal.sh \
           /etc/systemd/system/auth-portal.service \
           /etc/systemd/system/auth-portal-trigger.service \
           /etc/systemd/system/auth-portal-net-trigger.path \
           /var/log/auth-portal.log

# Recargar systemd
sudo systemctl daemon-reload

echo "Desinstalación completada"
```

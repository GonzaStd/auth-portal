#!/bin/bash

echo "=========================================="
echo " Instalador Autenticador de Portal"
echo "=========================================="

# Verificar root
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Debes ejecutar como root: sudo ./install.sh"
    exit 1
fi

echo ""
echo "📁 Copiando archivos del sistema..."

# Crear directorio de logs
touch /var/log/auth-portal.log
chmod 644 /var/log/auth-portal.log

# Copiar script principal
cp auth-portal.sh /usr/local/bin/
chmod +x /usr/local/bin/auth-portal.sh

# Copiar servicios systemd
cp auth-portal.service /etc/systemd/system/
cp auth-portal-trigger.service /etc/systemd/system/
cp auth-portal-net-trigger.path /etc/systemd/system/

echo "✅ Archivos copiados correctamente"
echo ""

echo "🔄 Configurando servicios..."
# Recargar systemd
systemctl daemon-reload

# Activar servicios
systemctl enable auth-portal.service
systemctl enable auth-portal-net-trigger.path

# Iniciar servicios
systemctl start auth-portal.service
systemctl start auth-portal-net-trigger.path

echo "✅ Servicios configurados y activados"
echo ""

echo "📋 Resumen de la instalación:"
echo "   📜 Script: /usr/local/bin/auth-portal.sh"
echo "   📊 Logs: /var/log/auth-portal.log"
echo "   🔧 Servicios instalados:"
echo "      - auth-portal.service (al inicio del sistema)"
echo "      - auth-portal-net-trigger.path (al cambiar conexión de red)"
echo ""
echo "🎉 Instalación completada exitosamente!"
echo ""
echo "Comandos útiles:"
echo "   sudo systemctl status auth-portal.service"
echo "   sudo tail -f /var/log/auth-portal.log"
echo "   sudo journalctl -u auth-portal.service"
echo ""

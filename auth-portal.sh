#!/bin/bash

# Autenticador automático para BA Escuela
# Ubicación: /usr/local/bin/auth-portal.sh

LOG_FILE="/var/log/auth-portal.log"
COOKIE_JAR=$(mktemp)
MAX_RETRIES=3
RETRY_DELAY=10

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

cleanup() {
    rm -f "$COOKIE_JAR"
}

trap cleanup EXIT

is_connected() {
    timeout 5 curl -s -o /dev/null http://www.google.com
}

authenticate() {
    local retry_count=0
    
    while [ $retry_count -lt $MAX_RETRIES ]; do
        log "Intento de autenticación $((retry_count + 1))/$MAX_RETRIES"
        
        # Detectar portal
        REDIRECT_RESPONSE=$(timeout 10 curl -s -I \
            -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
            -c "$COOKIE_JAR" \
            "http://detectportal.firefox.com/canonical.html")
        
        REDIRECT_URL=$(echo "$REDIRECT_RESPONSE" | grep -i "location:" | head -1 | cut -d' ' -f2- | tr -d '\r')
        
        if [ -z "$REDIRECT_URL" ]; then
            if is_connected; then
                log "ÉXITO: Ya está autenticado"
                return 0
            else
                log "ERROR: No hay redirección pero sin conexión a internet"
                return 1
            fi
        fi

        # Extraer token
        TOKEN=$(echo "$REDIRECT_URL" | sed -n 's|.*/splash/\([^/?]*\).*|\1|p')
        log "Token detectado: $TOKEN"
        
        # Establecer sesión en el portal
        curl -s -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
             -b "$COOKIE_JAR" \
             -c "$COOKIE_JAR" \
             -o /dev/null \
             "$REDIRECT_URL"
        
        # Obtener Continue-Url
        CONTINUE_URL=$(timeout 10 curl -s -X HEAD \
            -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
            -H "X-Requested-With: XMLHttpRequest" \
            -b "$COOKIE_JAR" \
            -c "$COOKIE_JAR" \
            -I "$REDIRECT_URL" | grep -i "Continue-Url:" | head -1 | cut -d' ' -f2- | tr -d '\r')
        
        if [ -z "$CONTINUE_URL" ]; then
            log "ERROR: No se pudo obtener Continue-Url"
            ((retry_count++))
            sleep $RETRY_DELAY
            continue
        fi

        # Autenticar
        GRANT_URL="https://na.network-auth.com/splash/$TOKEN/grant/?continue_url=$CONTINUE_URL"
        HTTP_CODE=$(timeout 15 curl -s -L \
            -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36" \
            -b "$COOKIE_JAR" \
            -c "$COOKIE_JAR" \
            -o /dev/null \
            -w "%{http_code}" \
            "$GRANT_URL")
        
        log "Respuesta del portal: HTTP $HTTP_CODE"
        
        # Verificar conexión
        if is_connected; then
            log "ÉXITO: Autenticación completada correctamente"
            return 0
        else
            log "ERROR: Autenticación falló (HTTP $HTTP_CODE)"
            ((retry_count++))
            sleep $RETRY_DELAY
        fi
    done
    
    log "ERROR: Todos los intentos de autenticación fallaron"
    return 1
}

# Verificar si ya está conectado antes de autenticar
if is_connected; then
    log "INFO: Ya hay conexión a internet, no es necesario autenticar"
    exit 0
fi

# Ejecutar autenticación
log "INICIO: Iniciando proceso de autenticación"
if authenticate; then
    log "FIN: Proceso completado exitosamente"
    exit 0
else
    log "FIN: Proceso falló después de $MAX_RETRIES intentos"
    exit 1
fi

#!/bin/bash

# ======================================
# CONFIGURACIÓN
# ======================================
BASE_URL="https://constanciassanciones.buengobierno.gob.mx"
PAGE="/xhtml/portal/principalPage.jsf"
URL="$BASE_URL$PAGE"

COOKIE_FILE="cookies.txt"
LOGIN_FILE="login.html"
AJAX_FILE="ajax.xml"
RESPONSE_FILE="response.xml"

# Datos
FOLIO="04251BZG01474826"
CURP="MOMC880808HCSRRR01"

# ======================================
# PASO 1: GET inicial (crear sesión)
# ======================================
echo "[1/4] Iniciando sesión (GET)..."

curl -k -s -L \
  -c "$COOKIE_FILE" \
  -H "User-Agent: Mozilla/5.0" \
  "$URL" \
  -o "$LOGIN_FILE"

if [ ! -s "$LOGIN_FILE" ]; then
  echo "❌ Error: no se obtuvo el HTML inicial"
  exit 1
fi

# ======================================
# PASO 2: Extraer ViewState del HTML
# ======================================
echo "[2/4] Extrayendo ViewState..."

VIEWSTATE=$(tr -d '\n' < "$LOGIN_FILE" \
  | sed -n 's/.*name="javax.faces.ViewState"[^>]*value="\([^"]*\)".*/\1/p')

if [ -z "$VIEWSTATE" ]; then
  echo "❌ Error: ViewState NO encontrado"
  exit 1
fi

echo "✔ ViewState obtenido:"
echo "$VIEWSTATE"

# ======================================
# PASO 3: POST AJAX REAL
# ======================================
echo "[3/4] Enviando POST principal..."

curl -k -s -X POST "$URL" \
  -b "$COOKIE_FILE" \
  -H "Accept: application/xml, text/xml, */*; q=0.01" \
  -H "Content-Type: application/x-www-form-urlencoded; charset=UTF-8" \
  -H "Faces-Request: partial/ajax" \
  -H "X-Requested-With: XMLHttpRequest" \
  -H "Origin: $BASE_URL" \
  -H "Referer: $URL" \
  --data-urlencode "javax.faces.partial.ajax=true" \
  --data-urlencode "javax.faces.source=forma:j_idt15" \
  --data-urlencode "javax.faces.partial.execute=forma:j_idt15" \
  --data-urlencode "javax.faces.partial.render=forma:j_idt15" \
  --data-urlencode "forma:j_idt15=forma:j_idt15" \
  --data-urlencode "forma:j_idt15_direction=next" \
  --data-urlencode "forma:j_idt15_stepToGo=descargar" \
  --data-urlencode "forma:j_idt21=$FOLIO" \
  --data-urlencode "forma:j_idt25=$CURP" \
  --data-urlencode "javax.faces.ViewState=$VIEWSTATE" \
  -o "$RESPONSE_FILE"

# ======================================
# PASO 4: Mostrar resultado
# ======================================
echo "[4/4] Respuesta del servidor:"
echo "----------------------------------------"
cat "$RESPONSE_FILE"
echo
echo "----------------------------------------"
echo "✔ Proceso terminado"


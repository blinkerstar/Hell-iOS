#!/bin/sh
# Descarga libidevice_ffi.a (91 MB). No se guarda en GitHub porque supera el
# límite de tamaño; se descarga de Locus (MIT) en un commit fijo y se comprueba
# su huella SHA-256 antes de usarla.
set -eu
DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$DIR/Vendor/idevice/libidevice_ffi.a"
URL="https://raw.githubusercontent.com/ChrisMack32/Locus/bd0c1c39509ddc76ffe2c295624df903132b556f/Vendor/idevice/libidevice_ffi.a"
SHA="05e6f58f082ee9f866a60763debe9b016e003005d424ac227b8d459686a2b575"

hash_of() { shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1 || sha256sum "$1" | cut -d' ' -f1; }

if [ -f "$DEST" ] && [ "$(hash_of "$DEST")" = "$SHA" ]; then
  echo "libidevice_ffi.a ya está lista."
  exit 0
fi

echo "Descargando libidevice_ffi.a..."
TMP="$DEST.part"
curl -fL --retry 3 -o "$TMP" "$URL"
if [ "$(hash_of "$TMP")" != "$SHA" ]; then
  rm -f "$TMP"
  echo "error: la biblioteca descargada no coincide con la huella esperada." >&2
  exit 1
fi
mv "$TMP" "$DEST"
echo "libidevice_ffi.a descargada y verificada."

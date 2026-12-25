#!/bin/sh
# Descarga Negro W11, comprueba que ha llegado entero y lo deja en una carpeta listo para abrir. No instala nada.
set -eu
web="${NEGRO_W11_WEB:-https://github.com/CodigoF-Dev/negro-w11/releases/latest/download}"
a=Negro-W11.tar.zst
[ "$(id -u)" != 0 ] || { echo "Ejecútalo sin sudo."; exit 1; }
for p in curl tar zstd sha256sum; do command -v "$p" >/dev/null || { echo "Falta $p. Instálalo con: sudo pacman -S curl tar zstd coreutils"; exit 1; }; done
d="$HOME/Negro-W11"; n=2
while [ -e "$d" ]; do d="$HOME/Negro-W11-$n"; n=$((n+1)); done
t=$(mktemp -d "$HOME/.negro-w11.XXXXXX"); trap 'rm -rf "$t"' EXIT; trap 'exit 1' INT TERM
echo "Descargando Negro W11 (unos 40 MB)..."
curl -fL --progress-bar --retry 3 -o "$t/$a" "$web/$a"
curl -fsSL --retry 3 -o "$t/$a.sha256" "$web/$a.sha256"
(cd "$t" && sha256sum -c --quiet "$a.sha256") || { echo "La descarga llegó dañada. Prueba otra vez."; exit 1; }
tar -xf "$t/$a" -C "$t"
mv "$t/Negro-W11" "$d"
echo; echo "Listo: $d"
echo "Doble clic en «Instalar Negro W11» y, si pregunta, pulsa «Lanzar»."
[ -z "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] || xdg-open "$d" >/dev/null 2>&1 || true

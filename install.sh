#!/usr/bin/env bash
set -euo pipefail

echo "=== Installation du lanceur NinjaOne Cloud RDP pour Linux ==="

# 1. Vérifier xfreerdp3
if ! command -v xfreerdp3 >/dev/null 2>&1; then
  echo "xfreerdp3 n'est pas installé."
  if command -v apt >/dev/null 2>&1; then
    echo "Installation de freerdp3-x11 via apt..."
    sudo apt update && sudo apt install -y freerdp3-x11
  else
    echo "Veuillez installer FreeRDP 3 (xfreerdp3) avec le gestionnaire de paquets de votre distribution, puis relancez ce script."
    exit 1
  fi
fi

# 2. Créer le script lanceur
mkdir -p "$HOME/.local/bin" "$HOME/.cache"

cat <<'EOF' > "$HOME/.local/bin/ninjaone-rdp"
#!/usr/bin/env bash
set -euo pipefail

URI="${1:-}"
LOG="$HOME/.cache/ninjaone-rdp.log"

die() {
  echo "[$(date -Is)] ERROR: $*" >> "$LOG"
  command -v notify-send >/dev/null && notify-send -u critical "NinjaOne RDP" "$*"
  exit 1
}

[[ "$URI" =~ ^ninja-rdp://open\?data=([A-Za-z0-9_-]+)$ ]] || die "URI invalide"
B64="${BASH_REMATCH[1]}"

TMP="$(mktemp --suffix=.rdp)"
chmod 600 "$TMP"
trap 'rm -f "$TMP"' EXIT

python3 - "$B64" "$TMP" <<'PY' || die "Décodage ou hôte non autorisé"
import base64, re, sys
b64, out = sys.argv[1], sys.argv[2]
b64 += "=" * (-len(b64) % 4)
data = base64.urlsafe_b64decode(b64).decode("utf-8")
pat = (
    r'^full address:s:[a-z0-9.-]+\.'
    r'(ninjarmm\.com|ninjaone\.com|rmmservice\.(eu|com)):[0-9]+\r?$'
)
if not re.search(pat, data, re.M | re.I):
    sys.exit(2)
# Forcer le mode fenêtré et activer le presse-papier
data = re.sub(r'^screen mode id:i:\d+', 'screen mode id:i:1', data, flags=re.M | re.I)
data = re.sub(r'^redirectclipboard:i:\d+', 'redirectclipboard:i:1', data, flags=re.M | re.I)
with open(out, "w", encoding="utf-8", newline="\r\n") as f:
    f.write(data)
PY

xfreerdp3 "$TMP" /sec:rdp /p: /size:90% +dynamic-resolution +clipboard >> "$LOG" 2>&1
EOF

chmod +x "$HOME/.local/bin/ninjaone-rdp"

# 3. Enregistrer le protocole ninja-rdp://
mkdir -p "$HOME/.local/share/applications"

cat <<EOF > "$HOME/.local/share/applications/ninjaone-rdp.desktop"
[Desktop Entry]
Type=Application
Name=NinjaOne Cloud RDP
Exec=$HOME/.local/bin/ninjaone-rdp %u
Terminal=false
NoDisplay=true
MimeType=x-scheme-handler/ninja-rdp;
EOF

xdg-mime default ninjaone-rdp.desktop x-scheme-handler/ninja-rdp
update-desktop-database "$HOME/.local/share/applications"

echo ""
echo "Installation terminée !"
echo "Handler actif : $(xdg-mime query default x-scheme-handler/ninja-rdp)"
echo "Il ne vous reste plus qu'à installer ninjaone-rdp.user.js dans Violentmonkey (ou Tampermonkey)."

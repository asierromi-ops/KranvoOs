#!/bin/bash
# Construye la ISO de KranvoOs con live-build.
# Pensado para ejecutarse como root dentro de un contenedor debian:trixie (GitHub Actions).
set -euo pipefail
cd "$(dirname "$0")"

# --- Claves de firma de los repositorios de Claude Code y VS Code ---
# Se descargan en cada build (no se guardan en el repositorio).
INC=config/includes.chroot
install -d -m 0755 "$INC/etc/apt/keyrings" "$INC/usr/share/keyrings"

# Claude Code: https://code.claude.com/docs/en/setup (sección "apt")
curl -fsSL https://downloads.claude.ai/keys/claude-code.asc -o "$INC/etc/apt/keyrings/claude-code.asc"
# La documentación oficial dice que la única huella debe ser esta:
FPR=$(gpg --show-keys --with-colons "$INC/etc/apt/keyrings/claude-code.asc" \
      | awk -F: '$1=="pub"{p=1;next} p&&$1=="fpr"{print $10;p=0}')
if [ "$FPR" != "31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE" ]; then
  echo "ERROR: la clave de Claude Code no coincide con la huella oficial (obtenida: $FPR)" >&2
  exit 1
fi

# VS Code: https://code.visualstudio.com/docs/setup/linux
curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
  | gpg --dearmor --yes -o "$INC/usr/share/keyrings/microsoft.gpg"
chmod 0644 "$INC/etc/apt/keyrings/claude-code.asc" "$INC/usr/share/keyrings/microsoft.gpg"
# Copia de seguridad: si la instalación de VS Code falla a medias, su paquete borra
# el repositorio y la clave; configurar-kranvoos los restaura desde aquí.
install -D -m 0644 -t "$INC/usr/share/kranvoos" \
  "$INC/etc/apt/sources.list.d/vscode.sources" "$INC/usr/share/keyrings/microsoft.gpg"

# --- Configuración de live-build ---
lb config \
  --distribution trixie \
  --architecture amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --debian-installer none \
  --bootloaders "grub-efi,syslinux" \
  --firmware-chroot false \
  --firmware-binary false \
  --image-name kranvoos \
  --iso-application KranvoOs \
  --iso-volume KranvoOs \
  --iso-publisher KranvoOs \
  --bootappend-live "boot=live components quiet splash locales=es_ES.UTF-8 keyboard-layouts=es timezone=Europe/Madrid hostname=kranvoos overlay-size=80%"

# Bloques más grandes = mejor compresión (ISO más pequeña).
MKSQUASHFS_OPTIONS="-b 1M" lb build

# --- Comprobaciones: si algo falta, el build falla aquí y no más tarde en tu PC ---
ls -lh ./*.iso
test -f chroot/etc/apt/sources.list.d/claude-code.list
test -f chroot/etc/apt/sources.list.d/vscode.sources
test -f chroot/usr/share/kranvoos/vscode.sources
test -f chroot/usr/share/kranvoos/microsoft.gpg
# Calamares necesita los índices de apt para quitar los paquetes del modo Live al instalar.
ls chroot/var/lib/apt/lists/*_Packages > /dev/null
grep -q 'zone: "Madrid"' chroot/etc/calamares/modules/locale.conf
test -x chroot/etc/skel/Escritorio/configurar-kranvoos.desktop
ls binary/pool/main/g/grub2/ | grep -q '^grub-pc_'
ls binary/pool/main/g/grub2/ | grep -q '^grub-efi-amd64_'
echo "OK: ISO generada y comprobada."

#!/data/data/com.termux/files/usr/bin/bash
# Installer XFCE + Termux:X11 (native, tanpa root, tanpa proot)
# Pakai: bash install.sh [--gpu] [--firefox] [--minimal]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "$REPO_DIR/lib/common.sh"

WITH_GPU=0
WITH_FIREFOX=0
MINIMAL=0

usage() {
  cat <<'EOF'
Pakai: bash install.sh [opsi]

  --gpu       pasang virglrenderer (akselerasi GPU, eksperimental)
  --firefox   pasang browser Firefox
  --minimal   XFCE saja, tanpa xfce4-goodies
  -h, --help  tampilkan bantuan ini

Mau pakai Ubuntu atau Debian? Jalankan install-proot.sh
EOF
}

install_packages() {
  info "Memasang XFCE dan Termux:X11 (ukurannya besar, sabar ya)..."
  apt_run install termux-x11-nightly xfce dbus pulseaudio procps

  # Paket tambahan: kalau gagal, desktop tetap bisa dipakai.
  local extra=() p
  [ "$MINIMAL" -eq 1 ] || extra+=(xfce4-goodies)
  [ "$WITH_FIREFOX" -eq 0 ] || extra+=(firefox)
  [ "$WITH_GPU" -eq 0 ] || extra+=(virglrenderer-android)
  for p in ${extra[@]+"${extra[@]}"}; do
    info "Memasang $p..."
    apt_run install "$p" || warn "$p gagal dipasang, dilewati."
  done
}

while [ $# -gt 0 ]; do
  case "$1" in
    --gpu) WITH_GPU=1 ;;
    --firefox) WITH_FIREFOX=1 ;;
    --minimal) MINIMAL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Opsi tidak dikenal: $1" ;;
  esac
  shift
done

check_env
prepare_termux
install_packages
install_launchers

ok "Selesai!"
echo
echo "1. Pasang aplikasi Termux:X11 (termux-x11-default-release.apk):"
echo "   $APK_URL"
echo "2. Jalankan desktop : xfce-start"
echo "3. Matikan desktop  : xfce-stop"

#!/data/data/com.termux/files/usr/bin/bash
# Installer XFCE di dalam Ubuntu atau Debian (proot-distro) + Termux:X11
# Pakai: bash install-proot.sh [ubuntu|debian] [opsi]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "$REPO_DIR/lib/common.sh"

DISTRO=""
DISTRO_USER="user"
WITH_GPU=0
WITH_FIREFOX=0
MINIMAL=0

usage() {
  cat <<'EOF'
Pakai: bash install-proot.sh [ubuntu|debian] [opsi]

  --user NAMA  nama user di dalam distro (bawaan: user)
  --firefox    pasang browser Firefox
  --gpu        pasang virglrenderer (akselerasi GPU, eksperimental)
  --minimal    XFCE saja, tanpa xfce4-goodies
  -h, --help   tampilkan bantuan ini
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    ubuntu|debian) DISTRO="$1" ;;
    --user) DISTRO_USER="${2:-}"; [ $# -lt 2 ] || shift ;;
    --gpu) WITH_GPU=1 ;;
    --firefox) WITH_FIREFOX=1 ;;
    --minimal) MINIMAL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Opsi tidak dikenal: $1" ;;
  esac
  shift
done

[[ "$DISTRO_USER" =~ ^[a-z][a-z0-9_-]{0,30}$ && "$DISTRO_USER" != root ]] ||
  die "Nama user harus huruf kecil/angka, diawali huruf, dan bukan root."

check_env

if [ -z "$DISTRO" ]; then
  [ -t 0 ] || die "Pilih distro: bash install-proot.sh ubuntu (atau debian)"
  echo "Pilih distro:"
  echo "  1) Ubuntu 24.04"
  echo "  2) Debian 13"
  read -r -p "Nomor [1/2]: " answer
  case "$answer" in
    1) DISTRO=ubuntu ;;
    2) DISTRO=debian ;;
    *) die "Pilihan tidak valid." ;;
  esac
fi

case "$DISTRO" in
  ubuntu) IMAGE="ubuntu:24.04" ;;
  debian) IMAGE="debian:13" ;;
esac
# Nama khusus supaya tidak menyentuh distro lain yang sudah kamu punya
NAME="xfce-$DISTRO"

prepare_termux
info "Memasang Termux:X11 dan proot-distro..."
apt_run install termux-x11-nightly proot-distro pulseaudio procps
if [ "$WITH_GPU" -eq 1 ]; then
  apt_run install virglrenderer-android || warn "virglrenderer-android gagal dipasang, dilewati."
fi

if [ -d "$PREFIX/var/lib/proot-distro/containers/$NAME/rootfs" ]; then
  info "$NAME sudah ada, lanjut ke pemasangan XFCE..."
else
  info "Mengunduh $IMAGE..."
  proot-distro install --name "$NAME" "$IMAGE" </dev/null ||
    die "Gagal memasang $IMAGE. Cek internet, lalu jalankan lagi script ini."
fi

info "Memasang XFCE di dalam $DISTRO (bisa lama, jangan tutup Termux)..."
SETUP="${TMPDIR:-$PREFIX/tmp}/xfce-guest-setup.sh"
cp "$REPO_DIR/lib/guest-setup.sh" "$SETUP"
trap 'rm -f "$SETUP"' EXIT
proot-distro login --shared-tmp "$NAME" -- /bin/bash /tmp/xfce-guest-setup.sh \
  "$DISTRO_USER" "$WITH_FIREFOX" "$MINIMAL" "$(getprop persist.sys.timezone 2>/dev/null || true)" </dev/null ||
  die "Pemasangan XFCE di $DISTRO gagal. Jalankan lagi script ini untuk melanjutkan."

mkdir -p "$HOME/.config/xfce-termux"
echo "$DISTRO_USER" > "$HOME/.config/xfce-termux/$DISTRO"
install_launchers

ok "Selesai!"
echo
echo "1. Pasang aplikasi Termux:X11 (termux-x11-default-release.apk):"
echo "   $APK_URL"
echo "2. Jalankan desktop : xfce-start $DISTRO"
echo "3. Matikan desktop  : xfce-stop"
echo "4. Masuk terminalnya: proot-distro login --user $DISTRO_USER $NAME"

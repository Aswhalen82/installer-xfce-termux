#!/data/data/com.termux/files/usr/bin/bash
# Menghapus XFCE native dan/atau Ubuntu/Debian yang dipasang installer ini
# Pakai: bash uninstall.sh [native|ubuntu|debian|all] [--data] [-y]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "$REPO_DIR/lib/common.sh"

TARGET=""
WITH_DATA=0
YES=0

usage() {
  cat <<'EOF'
Pakai: bash uninstall.sh [native|ubuntu|debian|all] [opsi]

  --data      hapus juga pengaturan XFCE dan data Firefox native
              (bookmark, riwayat, password tersimpan)
  -y, --yes   tanpa konfirmasi
  -h, --help  tampilkan bantuan ini
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    native|ubuntu|debian|all) TARGET="$1" ;;
    --data) WITH_DATA=1 ;;
    -y|--yes) YES=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Opsi tidak dikenal: $1" ;;
  esac
  shift
done

check_env
# Semua path yang dihapus memakai ${VAR:?}: script berhenti kalau kosong.
CONF="${HOME:?}/.config/xfce-termux"
CONTAINERS="${PREFIX:?}/var/lib/proot-distro/containers"

pkg_installed() {
  [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]
}
is_installed() {
  case "$1" in
    native) pkg_installed xfce || command -v xfce4-session >/dev/null ;;
    *) [ -d "$CONTAINERS/xfce-$1" ] || [ -f "$CONF/$1" ] ;;
  esac
}
any_installed() { is_installed native || is_installed ubuntu || is_installed debian; }

if [ -z "$TARGET" ]; then
  [ -t 0 ] || die "Pilih yang mau dihapus: native, ubuntu, debian, atau all"
  echo "Mau hapus yang mana?"
  echo "  1) XFCE native"
  echo "  2) Ubuntu"
  echo "  3) Debian"
  echo "  4) Semuanya"
  read -r -p "Nomor [1-4]: " answer
  case "$answer" in
    1) TARGET=native ;;
    2) TARGET=ubuntu ;;
    3) TARGET=debian ;;
    4) TARGET=all ;;
    *) die "Pilihan tidak valid." ;;
  esac
fi

LIST=()
for t in native ubuntu debian; do
  if [ "$TARGET" = "$t" ] || [ "$TARGET" = all ]; then
    if is_installed "$t"; then LIST+=("$t"); fi
  fi
done
if [ ${#LIST[@]} -eq 0 ] && [ "$TARGET" != all ]; then
  die "$TARGET tidak terpasang."
fi

echo "Yang akan dihapus:"
for t in ${LIST[@]+"${LIST[@]}"}; do
  case "$t" in
    native) echo "  - XFCE native, Firefox native, dan paket yang tidak dipakai lagi" ;;
    *) echo "  - $t (xfce-$t) beserta SEMUA file di dalamnya, permanen" ;;
  esac
done
[ "$TARGET" != all ] || echo "  - Perintah xfce-start/xfce-stop, Termux:X11 (paket Termux), PulseAudio"
[ "$WITH_DATA" -eq 0 ] || echo "  - Pengaturan XFCE dan data Firefox native, permanen"

if [ "$YES" -eq 0 ]; then
  [ -t 0 ] || die "Butuh konfirmasi. Tambahkan -y kalau sudah yakin."
  read -r -p "Ketik 'hapus' untuk lanjut: " answer
  [ "$answer" = hapus ] || die "Dibatalkan, tidak ada yang dihapus."
fi

bash "$REPO_DIR/bin/xfce-stop" || true

PKGS=()
for t in ${LIST[@]+"${LIST[@]}"}; do
  if [ "$t" = native ]; then
    PKGS+=(xfce xfce4-goodies xfce4-session firefox)
  else
    info "Menghapus $t..."
    if [ -d "$CONTAINERS/xfce-$t" ]; then
      proot-distro remove "xfce-$t" </dev/null || die "Gagal menghapus xfce-$t."
    fi
    rm -f "${CONF:?}/${t:?}"
  fi
done

remove_pkgs() {
  local installed=() p
  for p in "$@"; do
    if pkg_installed "$p"; then installed+=("$p"); fi
  done
  [ ${#installed[@]} -gt 0 ] || return 0
  info "Menghapus paket: ${installed[*]}"
  apt_run remove --autoremove "${installed[@]}"
}
remove_pkgs ${PKGS[@]+"${PKGS[@]}"}

# Paket dan perintah bersama baru dihapus kalau tidak ada versi yang tersisa.
if ! any_installed; then
  SHARED=(termux-x11-nightly pulseaudio virglrenderer-android)
  if [ -n "$(ls -A "$CONTAINERS" 2>/dev/null)" ]; then
    info "proot-distro dipertahankan karena kamu masih punya distro lain."
  else
    SHARED+=(proot-distro)
  fi
  remove_pkgs "${SHARED[@]}"
  rm -f "${PREFIX:?}/bin/xfce-start" "${PREFIX:?}/bin/xfce-stop" "${HOME:?}/.xfce-x11.log"
  rmdir "${CONF:?}" 2>/dev/null || true
fi

if [ "$WITH_DATA" -eq 1 ]; then
  info "Menghapus pengaturan XFCE dan data Firefox native..."
  rm -rf "${HOME:?}/.config/xfce4" "${HOME:?}/.config/Thunar" "${HOME:?}/.cache/sessions" \
    "${HOME:?}/.mozilla" "${HOME:?}/.config/mozilla" "${HOME:?}/.cache/mozilla"
fi

ok "Selesai dihapus!"
if ! any_installed; then
  echo
  echo "Sisanya hapus manual:"
  echo "  - Aplikasi Termux:X11 di Android, seperti aplikasi biasa"
  echo "  - Folder installer ini: $REPO_DIR"
fi

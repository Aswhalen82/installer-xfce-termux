# Fungsi bersama untuk install.sh dan install-proot.sh
APK_URL="https://github.com/termux/termux-x11/releases/tag/nightly"

info() { printf '\033[1;36m[*]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

# Konfigurasi lama milik user selalu dipertahankan.
apt_run() {
  DEBIAN_FRONTEND=noninteractive apt-get -y \
    -o Dpkg::Options::=--force-confdef \
    -o Dpkg::Options::=--force-confold "$@" </dev/null
}

check_env() {
  [[ "${PREFIX:-}" == *com.termux* ]] || die "Script ini harus dijalankan di dalam Termux."
  [ "$(id -u)" -ne 0 ] || die "Jangan dijalankan sebagai root."
  command -v apt-get >/dev/null || die "Butuh Termux versi apt (bukan pacman)."
}

prepare_termux() {
  info "Update daftar paket..."
  pkg update -y </dev/null || die "Gagal update. Coba ganti mirror: termux-change-repo"
  info "Upgrade paket yang sudah ada..."
  apt_run dist-upgrade
  info "Mengaktifkan x11-repo..."
  apt_run install x11-repo
  apt-get update </dev/null
}

install_launchers() {
  local f
  info "Memasang perintah xfce-start dan xfce-stop..."
  for f in xfce-start xfce-stop; do
    { printf '#!%s/bin/bash\n' "$PREFIX"; tail -n +2 "$REPO_DIR/bin/$f"; } > "$PREFIX/bin/$f"
    chmod 755 "$PREFIX/bin/$f"
  done
}

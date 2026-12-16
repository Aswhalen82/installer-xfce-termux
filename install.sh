#!/data/data/com.termux/files/usr/bin/bash
# Installer XFCE + Termux:X11 (native, tanpa root, tanpa proot)
# Pakai: bash install.sh [--gpu] [--firefox] [--minimal]
set -euo pipefail

APK_URL="https://github.com/termux/termux-x11/releases/tag/nightly"
WITH_GPU=0
WITH_FIREFOX=0
MINIMAL=0

info() { printf '\033[1;36m[*]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Pakai: bash install.sh [opsi]

  --gpu       pasang virglrenderer (akselerasi GPU, eksperimental)
  --firefox   pasang browser Firefox
  --minimal   XFCE saja, tanpa xfce4-goodies
  -h, --help  tampilkan bantuan ini
EOF
}

# stdin dialihkan supaya apt tidak "memakan" isi script saat dijalankan
# lewat curl | bash. Konfigurasi lama milik user selalu dipertahankan.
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

install_packages() {
  info "Update daftar paket..."
  pkg update -y </dev/null || die "Gagal update. Coba ganti mirror: termux-change-repo"
  info "Upgrade paket yang sudah ada..."
  apt_run dist-upgrade

  info "Mengaktifkan x11-repo..."
  apt_run install x11-repo
  apt-get update </dev/null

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

write_launchers() {
  info "Membuat perintah xfce-start dan xfce-stop..."

  { printf '#!%s/bin/bash\n' "$PREFIX"; cat <<'EOF'; } > "$PREFIX/bin/xfce-start"
# Menjalankan XFCE di Termux:X11
set -u

LOG="$HOME/.xfce-x11.log"
TMP="${TMPDIR:-$PREFIX/tmp}"
GPU=0 AUDIO=1 DBUS=1
X_ARGS=()

usage() {
  cat <<'HELP'
Pakai: xfce-start [opsi]

  --gpu        akselerasi GPU lewat virgl (eksperimental)
  --legacy     kalau layar hitam dan cuma kelihatan kursor
  --bgra       kalau warnanya tertukar (biru jadi oranye)
  --dpi ANGKA  ukuran tulisan, contoh: --dpi 120
  --no-audio   tanpa suara
  --no-dbus    kalau dbus-launch bermasalah di HP kamu
  -h, --help   tampilkan bantuan ini
HELP
}

open_app() {
  local out
  out="$(am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity 2>&1)" || true
  case "$out" in
    *Error*|*rror:*)
      echo "Aplikasi Termux:X11 tidak bisa dibuka. Sudah pasang APK-nya?"
      echo "  https://github.com/termux/termux-x11/releases/tag/nightly"
      ;;
  esac
}

while [ $# -gt 0 ]; do
  case "$1" in
    --gpu) GPU=1 ;;
    --legacy) X_ARGS+=(-legacy-drawing) ;;
    --bgra) X_ARGS+=(-force-bgra) ;;
    --dpi)
      case "${2:-}" in
        ''|*[!0-9]*) echo "--dpi butuh angka, contoh: --dpi 120" >&2; exit 1 ;;
      esac
      X_ARGS+=(-dpi "$2"); shift ;;
    --no-audio) AUDIO=0 ;;
    --no-dbus) DBUS=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Opsi tidak dikenal: $1" >&2; usage >&2; exit 1 ;;
  esac
  shift
done

if pgrep -x xfce4-session >/dev/null; then
  echo "XFCE sudah jalan, membuka Termux:X11..."
  open_app
  exit 0
fi

# Bersihkan sisa sesi lama
pkill -f termux-x11 2>/dev/null && sleep 1
rm -f "$TMP/.X1-lock" "$TMP/.X11-unix/X1"

command -v termux-wake-lock >/dev/null && termux-wake-lock

if [ "$AUDIO" -eq 1 ]; then
  pulseaudio --check 2>/dev/null ||
    pulseaudio --start --exit-idle-time=-1 ||
    echo "PulseAudio gagal jalan, lanjut tanpa suara."
fi

if [ "$GPU" -eq 1 ]; then
  if command -v virgl_test_server_android >/dev/null; then
    nohup virgl_test_server_android >/dev/null 2>&1 &
    export GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0
  else
    echo "virgl belum ada. Pasang dulu: pkg install virglrenderer-android"
  fi
fi

export XDG_RUNTIME_DIR="$TMP"
SESSION="xfce4-session"
[ "$DBUS" -eq 0 ] || SESSION="dbus-launch --exit-with-session xfce4-session"

nohup termux-x11 :1 ${X_ARGS[@]+"${X_ARGS[@]}"} -xstartup "$SESSION" >"$LOG" 2>&1 &

echo "Menyalakan desktop..."
sleep 2
open_app

for _ in $(seq 1 20); do
  if pgrep -x xfce4-session >/dev/null; then
    echo "XFCE sudah jalan. Matikan dengan: xfce-stop"
    exit 0
  fi
  sleep 1
done

echo "XFCE belum jalan juga. Isi log terakhir ($LOG):" >&2
tail -n 15 "$LOG" >&2
exit 1
EOF

  { printf '#!%s/bin/bash\n' "$PREFIX"; cat <<'EOF'; } > "$PREFIX/bin/xfce-stop"
# Mematikan XFCE, Termux:X11, dan audio
TMP="${TMPDIR:-$PREFIX/tmp}"
pkill -x xfce4-session 2>/dev/null && sleep 1
am broadcast -a com.termux.x11.ACTION_STOP -p com.termux.x11 >/dev/null 2>&1
pkill -f termux-x11 2>/dev/null
pkill -f virgl_test_server_android 2>/dev/null
pulseaudio --kill 2>/dev/null
rm -f "$TMP/.X1-lock" "$TMP/.X11-unix/X1"
command -v termux-wake-unlock >/dev/null && termux-wake-unlock
echo "XFCE sudah dimatikan."
EOF

  chmod 755 "$PREFIX/bin/xfce-start" "$PREFIX/bin/xfce-stop"
}

main() {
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
  install_packages
  write_launchers

  ok "Selesai!"
  echo
  echo "1. Pasang aplikasi Termux:X11 (termux-x11-default-release.apk):"
  echo "   $APK_URL"
  echo "2. Jalankan desktop : xfce-start"
  echo "3. Matikan desktop  : xfce-stop"
}

main "$@"

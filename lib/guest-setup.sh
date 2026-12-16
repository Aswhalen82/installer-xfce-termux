#!/bin/bash
# Dijalankan sebagai root DI DALAM Ubuntu/Debian oleh install-proot.sh
# Argumen: USER FIREFOX(0/1) MINIMAL(0/1) ZONA_WAKTU
# Password dibaca dari /tmp/xfce-guest-pass
set -euo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 LC_ALL=C.UTF-8 TMPDIR=/tmp HOME=/root

NEW_USER="$1" WITH_FIREFOX="$2" MINIMAL="$3" ZONE="$4"
IFS= read -r NEW_PASS < /tmp/xfce-guest-pass
. /etc/os-release

if old_uid="$(id -u "$NEW_USER" 2>/dev/null)" && [ "$old_uid" -lt 1000 ]; then
  echo "[x] Nama '$NEW_USER' sudah dipakai sistem, pilih nama lain." >&2
  exit 1
fi

# Di proot semua proses jalan dengan uid yang sama, jadi apt tidak bisa
# pindah ke user _apt.
echo 'APT::Sandbox::User "root";' > /etc/apt/apt.conf.d/99termux
# Service tidak bisa dijalankan di proot, cegah paket mencobanya.
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d
chmod 755 /usr/sbin/policy-rc.d

apt_get() {
  apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold "$@" </dev/null
}

# Lanjutkan kalau instalasi sebelumnya terputus di tengah jalan
dpkg --configure -a </dev/null
apt_get update
apt_get upgrade
apt_get install --no-install-recommends \
  xfce4 xfce4-terminal dbus-x11 sudo openssl ca-certificates curl nano tzdata \
  mousepad adwaita-icon-theme librsvg2-common fonts-dejavu-core \
  libgl1-mesa-dri pulseaudio-utils pavucontrol x11-xserver-utils

if [ "$MINIMAL" = 0 ]; then
  apt_get install --no-install-recommends xfce4-goodies ||
    echo "[!] xfce4-goodies gagal dipasang, dilewati." >&2
fi

install_firefox() {
  if [ "$ID" = debian ]; then
    apt_get install firefox-esr
    return
  fi
  # Paket firefox bawaan Ubuntu cuma pengalih ke snap, dan snap tidak jalan
  # di proot. Jadi pakai repo apt resmi Mozilla.
  install -d -m 755 /etc/apt/keyrings
  curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg \
    -o /etc/apt/keyrings/packages.mozilla.org.asc || return 1
  echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" \
    > /etc/apt/sources.list.d/mozilla.list
  printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' \
    > /etc/apt/preferences.d/mozilla
  # --allow-downgrades: versi paket pengalih snap dianggap lebih baru
  apt_get update && apt_get install --allow-downgrades firefox
}
if [ "$WITH_FIREFOX" = 1 ]; then
  install_firefox || echo "[!] Firefox gagal dipasang, dilewati." >&2
fi

if [ -n "$ZONE" ] && [ -f "/usr/share/zoneinfo/$ZONE" ]; then
  ln -sf "/usr/share/zoneinfo/$ZONE" /etc/localtime
  echo "$ZONE" > /etc/timezone
fi

id "$NEW_USER" >/dev/null 2>&1 || useradd -m -s /bin/bash "$NEW_USER"
# Root memakai password yang sama supaya "su" juga bisa dipakai, bukan cuma sudo
PASS_HASH="$(printf '%s\n' "$NEW_PASS" | openssl passwd -6 -stdin)"
usermod -p "$PASS_HASH" "$NEW_USER"
usermod -p "$PASS_HASH" root
echo "$NEW_USER ALL=(ALL:ALL) ALL" > /etc/sudoers.d/90-xfce-termux
chmod 440 /etc/sudoers.d/90-xfce-termux

# Shared memory tidak nyambung antara proot dan PulseAudio milik Termux
install -d /etc/pulse/client.conf.d
echo 'enable-shm = no' > /etc/pulse/client.conf.d/99-termux.conf

cat > /usr/local/bin/start-xfce-x11 <<'EOF'
#!/bin/bash
# Dipanggil oleh xfce-start dari Termux. Argumen: GPU(0/1)
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/games:/usr/games
export DISPLAY=:1 LANG=C.UTF-8 TMPDIR=/tmp
export PULSE_SERVER=unix:/tmp/xfce-pulse.sock
export XDG_RUNTIME_DIR="$HOME/.xdg-runtime"
unset LD_PRELOAD DBUS_SESSION_BUS_ADDRESS
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
[ "${1:-0}" = 0 ] || export GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0
cd "$HOME" || exit 1
exec dbus-launch --exit-with-session xfce4-session
EOF
chmod 755 /usr/local/bin/start-xfce-x11

apt-get clean

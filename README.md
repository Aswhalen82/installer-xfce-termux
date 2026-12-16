# Installer XFCE Termux

Pasang desktop XFCE di Android lewat Termux dan Termux:X11. Jalan langsung di Termux (native), tanpa root dan tanpa proot.

## Kebutuhan

- Termux versi terbaru dari [GitHub](https://github.com/termux/termux-app/releases) atau [F-Droid](https://f-droid.org/packages/com.termux/)
- Aplikasi [Termux:X11](https://github.com/termux/termux-x11/releases/tag/nightly), unduh `termux-x11-default-release.apk`
- Koneksi internet dan ruang kosong beberapa GB

## Pasang

```bash
pkg install -y git
git clone https://github.com/Aswhalen82/installer-xfce-termux
cd installer-xfce-termux
bash install.sh
```

Opsi installer, bisa digabung:

| Opsi | Fungsi |
| --- | --- |
| `--firefox` | Pasang browser Firefox |
| `--gpu` | Pasang virglrenderer untuk akselerasi GPU (eksperimental) |
| `--minimal` | XFCE saja, tanpa `xfce4-goodies` |

Installer juga meng-upgrade semua paket Termux yang sudah ada, supaya tidak ada library yang bentrok.

## Pakai

```bash
xfce-start   # nyalakan desktop
xfce-stop    # matikan desktop
```

| Opsi `xfce-start` | Fungsi |
| --- | --- |
| `--dpi 120` | Atur ukuran tulisan |
| `--gpu` | Pakai akselerasi GPU (pasang dulu dengan `install.sh --gpu`) |
| `--legacy` | Untuk layar hitam yang cuma menampilkan kursor |
| `--bgra` | Untuk warna yang tertukar |
| `--no-audio` | Tanpa suara |
| `--no-dbus` | Kalau `dbus-launch` bermasalah |

## Kalau ada masalah

**Layar hitam, cuma ada kursor.** Jalankan `xfce-stop`, lalu `xfce-start --legacy`.

**Termux mati sendiri dengan pesan `signal 9`.** Android 12 ke atas membatasi proses latar belakang. Di Android 14 ke atas, aktifkan **Disable child process restrictions** di Opsi Pengembang. Di Android 12L dan 13, jalankan lewat ADB:

```bash
adb shell settings put global settings_enable_monitor_phantom_procs false
```

**Aplikasi berat error atau tampilannya rusak saat pakai `--gpu`.** Jalankan ulang tanpa `--gpu`. Dukungannya beda-beda tergantung GPU HP.

**Gagal unduh paket.** Ganti mirror dengan `termux-change-repo`, lalu jalankan installer lagi.

**Masalah lain.** Cek log di `~/.xfce-x11.log`.

## Hapus

```bash
xfce-stop
rm "$PREFIX/bin/xfce-start" "$PREFIX/bin/xfce-stop"
pkg uninstall xfce xfce4-goodies termux-x11-nightly
```

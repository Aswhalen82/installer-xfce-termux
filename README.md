# Installer XFCE Termux

Pasang desktop XFCE di Android lewat Termux dan Termux:X11. Jalan langsung di Termux (native), tanpa root dan tanpa proot.

## Kebutuhan

- Aplikasi Termux dan Termux:X11 (cara pasangnya di bawah)
- Koneksi internet, sebaiknya Wi-Fi
- Ruang kosong beberapa GB

## Cara pasang

### 1. Pasang Termux

Unduh dari [F-Droid](https://f-droid.org/packages/com.termux/) atau [GitHub](https://github.com/termux/termux-app/releases). Jangan pakai versi Play Store, karena versinya beda dan paketnya bisa tidak cocok.

### 2. Pasang aplikasi Termux:X11

Aplikasi ini yang menampilkan desktopnya.

1. Buka [halaman rilis Termux:X11](https://github.com/termux/termux-x11/releases/tag/nightly).
2. Di bagian **Assets**, unduh `termux-x11-default-release.apk`.
3. Buka file-nya, lalu tap **Install**. Kalau diminta, izinkan browser memasang aplikasi dari sumber tidak dikenal.

Aplikasinya belum perlu dibuka dulu.

### 3. Jalankan installer

Buka Termux, lalu jalankan satu per satu:

```bash
pkg update -y
```

Kalau muncul pertanyaan `Y/n` atau `Y/I/N/O`, tekan **Enter** saja.

```bash
pkg install -y git
```

```bash
git clone https://github.com/Aswhalen82/installer-xfce-termux
```

```bash
cd installer-xfce-termux
```

```bash
bash install.sh
```

Prosesnya bisa lama. Biarkan Termux tetap terbuka sampai muncul `[+] Selesai!`.

Installer juga meng-upgrade semua paket Termux yang sudah ada, supaya tidak ada library yang bentrok.

Opsi installer, bisa digabung, contoh: `bash install.sh --firefox --gpu`

| Opsi | Fungsi |
| --- | --- |
| `--firefox` | Pasang browser Firefox |
| `--gpu` | Pasang virglrenderer untuk akselerasi GPU (eksperimental) |
| `--minimal` | XFCE saja, tanpa `xfce4-goodies` |

## Cara pakai

Nyalakan desktop:

```bash
xfce-start
```

Termux:X11 akan terbuka sendiri. Tunggu beberapa detik sampai desktop XFCE muncul. Kalau tidak terbuka otomatis, buka aplikasinya manual.

Matikan desktop, jalankan di Termux:

```bash
xfce-stop
```

Selanjutnya cukup pakai dua perintah ini, tidak perlu install ulang.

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

**Warna tertukar.** Jalankan `xfce-stop`, lalu `xfce-start --bgra`.

**Tulisan terlalu kecil.** Jalankan `xfce-stop`, lalu `xfce-start --dpi 160`.

**Termux mati sendiri dengan pesan `signal 9`.** Android 12 ke atas membatasi proses latar belakang. Di Android 14 ke atas, aktifkan **Disable child process restrictions** di Opsi Pengembang. Di Android 12L dan 13, jalankan lewat ADB:

```bash
adb shell settings put global settings_enable_monitor_phantom_procs false
```

**Aplikasi berat error atau tampilannya rusak saat pakai `--gpu`.** Jalankan ulang tanpa `--gpu`. Dukungannya beda-beda tergantung GPU HP.

**Gagal unduh paket.** Ganti mirror dengan `termux-change-repo`, lalu ulangi `bash install.sh`.

**Masalah lain.** Cek log di `~/.xfce-x11.log`.

## Hapus

```bash
xfce-stop
rm "$PREFIX/bin/xfce-start" "$PREFIX/bin/xfce-stop"
pkg uninstall xfce xfce4-goodies termux-x11-nightly
```

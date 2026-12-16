# Installer XFCE Termux

Pasang desktop XFCE di Android lewat Termux dan Termux:X11. Tanpa root. Ada dua versi:

| Versi | Perintah | Cocok untuk |
| --- | --- | --- |
| Native | `bash install.sh` | Paling ringan dan paling cepat |
| Ubuntu 24.04 / Debian 13 (proot) | `bash install-proot.sh` | Butuh `apt` dan aplikasi Linux yang lebih lengkap |

Dua-duanya boleh dipasang bersamaan.

## Kebutuhan

- Aplikasi Termux dan Termux:X11 (cara pasangnya di bawah)
- Koneksi internet, sebaiknya Wi-Fi
- Ruang kosong beberapa GB (versi proot butuh lebih banyak)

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

Lalu pilih salah satu.

**Versi native:**

```bash
bash install.sh
```

**Versi Ubuntu:**

```bash
bash install-proot.sh ubuntu
```

**Versi Debian:**

```bash
bash install-proot.sh debian
```

Prosesnya bisa lama. Biarkan Termux tetap terbuka sampai muncul `[+] Selesai!`.

Installer juga meng-upgrade semua paket Termux yang sudah ada, supaya tidak ada library yang bentrok. Kalau versi proot terputus di tengah jalan, jalankan lagi perintah yang sama untuk melanjutkan.

Opsi installer, bisa digabung, contoh: `bash install.sh --firefox --gpu`

| Opsi | Fungsi |
| --- | --- |
| `--firefox` | Pasang browser Firefox |
| `--gpu` | Pasang virglrenderer untuk akselerasi GPU (eksperimental) |
| `--minimal` | XFCE saja, tanpa `xfce4-goodies` |
| `--user NAMA` | Nama user di dalam distro (khusus `install-proot.sh`) |
| `--password PASS` | Password user tersebut (khusus `install-proot.sh`) |

Di versi proot, installer menanyakan nama user dan password di awal. Tekan **Enter** untuk memakai user `user` dan password yang dibuat otomatis. Di akhir, data loginnya ditampilkan:

```text
================ DATA LOGIN ================
  Distro   : ubuntu (xfce-ubuntu)
  User     : user
  Password : (password kamu)
============================================
```

Catat password-nya, karena tidak disimpan di mana pun. Kalau installer dijalankan ulang, password user itu dan root diganti dengan yang baru.

## Cara pakai

Nyalakan desktop:

```bash
xfce-start          # native
xfce-start ubuntu   # Ubuntu
xfce-start debian   # Debian
```

Termux:X11 akan terbuka sendiri. Tunggu beberapa detik sampai desktop XFCE muncul. Kalau tidak terbuka otomatis, buka aplikasinya manual.

Matikan desktop versi mana pun, jalankan di Termux:

```bash
xfce-stop
```

Selanjutnya cukup pakai dua perintah ini, tidak perlu install ulang. Mau pindah dari satu versi ke versi lain? Jalankan `xfce-stop` dulu.

| Opsi `xfce-start` | Fungsi |
| --- | --- |
| `--dpi 120` | Atur ukuran tulisan |
| `--gpu` | Pakai akselerasi GPU (pasang dulu lewat installer dengan `--gpu`) |
| `--legacy` | Untuk layar hitam yang cuma menampilkan kursor |
| `--bgra` | Untuk warna yang tertukar |
| `--no-audio` | Tanpa suara |
| `--no-dbus` | Kalau `dbus-launch` bermasalah (khusus native) |

### Khusus Ubuntu dan Debian

Masuk ke terminalnya tanpa desktop (ganti `user` dengan nama user kamu):

```bash
proot-distro login --user user xfce-ubuntu
proot-distro login --user user xfce-debian
```

- Pasang aplikasi seperti biasa, contoh: `sudo apt install gimp`. `sudo` dan `su` sama-sama memakai password dari data login.
- Lupa password? Jalankan `proot-distro login xfce-ubuntu -- passwd user` di Termux.
- Aplikasi snap dan service systemd tidak jalan di proot. Firefox di Ubuntu dipasang dari repo resmi Mozilla, bukan snap.
- Distro dipasang dengan nama `xfce-ubuntu` dan `xfce-debian`, jadi distro lain yang sudah kamu punya tidak tersentuh.

## Kalau ada masalah

**Layar hitam, cuma ada kursor.** Jalankan `xfce-stop`, lalu `xfce-start --legacy`.

**Warna tertukar.** Jalankan `xfce-stop`, lalu `xfce-start --bgra`.

**Tulisan terlalu kecil.** Jalankan `xfce-stop`, lalu `xfce-start --dpi 160`.

**Termux mati sendiri dengan pesan `signal 9`.** Android 12 ke atas membatasi proses latar belakang. Di Android 14 ke atas, aktifkan **Disable child process restrictions** di Opsi Pengembang. Di Android 12L dan 13, jalankan lewat ADB:

```bash
adb shell settings put global settings_enable_monitor_phantom_procs false
```

**Aplikasi berat error atau tampilannya rusak saat pakai `--gpu`.** Jalankan ulang tanpa `--gpu`. Dukungannya beda-beda tergantung GPU HP.

**Gagal unduh paket.** Ganti mirror dengan `termux-change-repo`, lalu ulangi installer-nya.

**Masalah lain.** Cek log di `~/.xfce-x11.log`.

## Uninstall

```bash
cd ~/installer-xfce-termux
bash uninstall.sh
```

Nanti muncul menu untuk memilih yang mau dihapus. Bisa juga langsung:

```bash
bash uninstall.sh native   # XFCE native saja
bash uninstall.sh ubuntu   # Ubuntu saja
bash uninstall.sh debian   # Debian saja
bash uninstall.sh all      # semuanya
```

- **Semua file di dalam Ubuntu/Debian ikut terhapus permanen.** Backup dulu yang penting.
- Paket bersama (Termux:X11, PulseAudio, proot-distro) baru dihapus kalau tidak ada lagi versi yang tersisa. proot-distro tetap dipertahankan kalau kamu punya distro lain.
- Pengaturan XFCE dan data Firefox versi native tetap disimpan. Tambahkan `--data` kalau mau ikut dihapus.
- Aplikasi Termux:X11 di Android dihapus manual seperti aplikasi biasa.

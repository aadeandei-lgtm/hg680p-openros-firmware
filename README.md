# Armbian + OpenROS for HG680P (Amlogic S905X / GXL)

Image Armbian trixie arm64 untuk STB **HG680P** (S905X, DTB `meson-gxl-s905x-p212.dtb`)
yang sudah membawa **lapisan OpenROS 0.5** (reimplementasi RouterOS: CLI `openros`,
WebFig, REST API, WinBox-protocol) di dalam rootfs.

Bukan produk MikroTik; OpenROS upstream: https://github.com/PawanOsman/OpenROS (MIT).
OpenROS berstatus eksperimental — jangan dipakai di produksi.

## Alur build (GitHub Actions)
1. `armbian/build` compile image dasar arm64 (BOARD=odroidn2) + hook `customize-image.sh`:
   - IP statis (netplan/NetworkManager), zram+ramlog, CPU floor 1.5 GHz,
     paket tambahan, opsional Tailscale
   - **menyalin `rootfs/usr/local/bin/*`, `/www`, `/etc/openros` dari repo OpenROS**
     dan mengaktifkan `openros-api.service` (WebFig/REST di `0.0.0.0:8080`)
2. `ophub/amlogic-s9xxx-armbian` rebuild untuk board **s905x**
3. Patch: FDT → `meson-gxl-s905x-p212.dtb` (uEnv.txt + extlinux.conf), buang netplan DHCP match-all
4. Verifikasi isi image: FDT, static IP, `openros` CLI, `/etc/openros/version` (aarch64),
   `openros-api.service`
5. Upload ke Release (tag `Armbian_HG680P_OpenROS_<release>_arm64_<YYYY.MM>`)

## Pakai
1. Unduh `.img.gz` dari halaman Release.
2. Flash ke SD/USB (BalenaEtcher / `dd`).
3. Colok ke HG680P, nyalakan. Box dapat IP statis (default `192.168.4.178/24`).
4. `ssh root@<ip>` (password default `1234`).
5. WebFig: `http://<ip>:8080` — user `admin`
6. CLI: `openros --help` (di SSH)

## Inputs workflow_dispatch
`set_release` (trixie/bookworm/noble), `armbian_kernel`, `build_minimal`, `extra_packages`,
`static_ip`, `gateway_ip`, `install_tailscale`, `config_board`, `builder_name`.

## Catatan
- OpenROS dijalankan di atas kernel Armbian (bukan image ISO x86_64 upstream) —
  jadi boot flow tetap Armbian/ophub (uEnv.txt + extlinux), tidak ada `blkdevparts` khusus.
- `rootfs/etc/openros/rc.boot` (init OpenROS upstream) tidak dipakai; layanan yang
  diaktifkan hanya `openros-api`. CLI `openros` bekerja terhadap konfigurasi
  `/etc/openros/config.json` dan live sistem.
- `/etc/openros/version` ditulis ulang menjadi `openros 0.5 (nordic) aarch64`.

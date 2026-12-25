#!/bin/bash
# Dipanggil di chroot rootfs (customize-image.sh) - pasang lapisan OpenROS.
set -e
SRC="${OPENROS_SRC:-/tmp/openros}"
[[ -f "$SRC/rootfs/usr/local/bin/openros" ]] || { echo "OPENROS: source tidak ada di $SRC"; exit 0; }
install -d /usr/local/bin /etc/openros /www
cp -a "$SRC/rootfs/usr/local/bin/." /usr/local/bin/
chmod +x /usr/local/bin/openros /usr/local/bin/openros-api /usr/local/bin/openros-console \
         /usr/local/bin/openros-rosapi /usr/local/bin/openros-winbox /usr/local/bin/openros-mndp 2>/dev/null || true
cp -a "$SRC/rootfs/www/." /www/ 2>/dev/null || true
cp -a "$SRC/rootfs/etc/openros/." /etc/openros/ 2>/dev/null || true
cp -a "$SRC/rootfs/etc/profile.d/." /etc/profile.d/ 2>/dev/null || true
echo "openros 0.5 (nordic) aarch64" > /etc/openros/version
# service web/API OpenROS di 8080 (WebFig) supaya tidak bentrok dengan layanan Armbian
cat > /etc/systemd/system/openros-api.service <<'UNIT'
[Unit]
Description=OpenROS API/WebFig
After=network-online.target
[Service]
ExecStart=/usr/local/bin/openros-api --http-port 8080 --tls-port 8443
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
systemctl enable openros-api.service 2>/dev/null || true
echo "OPENROS layer installed: $(ls /usr/local/bin/openros* | wc -l) files"

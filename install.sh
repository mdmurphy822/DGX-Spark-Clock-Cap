#!/bin/bash
# Run with sudo. Installs gpu-clock-cap.service, which locks the GPU graphics clock
# range at every boot. MAX_MHZ and MIN_MHZ (defaults 2100 and 300) are written to
# /etc/default/gpu-clock-cap; an existing file is left alone unless MAX_MHZ or MIN_MHZ is set.
set -eu
D=$(dirname "$(readlink -f "$0")")
command -v nvidia-smi >/dev/null || { echo "nvidia-smi not found"; exit 1; }
if [ ! -e /etc/default/gpu-clock-cap ] || [ -n "${MAX_MHZ:-}${MIN_MHZ:-}" ]; then
  install -m 644 "$D/etc/gpu-clock-cap.conf" /etc/default/gpu-clock-cap
  [ -z "${MIN_MHZ:-}" ] || sed -i "s/^MIN_MHZ=.*/MIN_MHZ=$MIN_MHZ/" /etc/default/gpu-clock-cap
  [ -z "${MAX_MHZ:-}" ] || sed -i "s/^MAX_MHZ=.*/MAX_MHZ=$MAX_MHZ/" /etc/default/gpu-clock-cap
fi
install -m 644 "$D/etc/gpu-clock-cap.service" /etc/systemd/system/gpu-clock-cap.service
systemctl daemon-reload
systemctl enable gpu-clock-cap.service
systemctl restart gpu-clock-cap.service
cat /etc/default/gpu-clock-cap
nvidia-smi --query-gpu=clocks.gr,clocks.max.gr --format=csv

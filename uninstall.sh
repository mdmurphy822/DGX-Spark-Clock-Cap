#!/bin/bash
# Run with sudo: releases the clock lock and removes the service installed by install.sh.
set -eu
systemctl disable --now gpu-clock-cap.service 2>/dev/null || true
nvidia-smi -rgc || true
rm -f /etc/systemd/system/gpu-clock-cap.service /etc/default/gpu-clock-cap
systemctl daemon-reload
echo "removed; the GPU clock range is back to the driver default"

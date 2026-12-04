# DGX Spark GPU clock cap

A small systemd service that caps the graphics clock of the NVIDIA GPU in a DGX Spark (GB10) at every boot, using `nvidia-smi --lock-gpu-clocks`. Lowering the ceiling trims the peak clock and so the peak power draw during sustained load, in exchange for some peak throughput.

## What this installs

| File | Purpose |
|---|---|
| `/etc/default/gpu-clock-cap` | `MIN_MHZ` and `MAX_MHZ`, the locked graphics clock range (defaults 300 and 2100) |
| `/etc/systemd/system/gpu-clock-cap.service` | One-shot unit that runs `nvidia-smi -lgc $MIN_MHZ,$MAX_MHZ` after `nvidia-persistenced`, and `nvidia-smi -rgc` on stop |

The lock does not survive a reboot or a driver reload on its own; the service reapplies it at boot.

## Install

```bash
sudo ./install.sh                 # cap at 2100 MHz
sudo MAX_MHZ=1800 ./install.sh    # choose a different ceiling
```

## Change the cap on a running system

```bash
sudo nvidia-smi -lgc 300,1800     # until the next boot or restart of the service
sudo nvidia-smi -rgc              # release the lock
```

To make a new value permanent, edit `/etc/default/gpu-clock-cap` and run `sudo systemctl restart gpu-clock-cap.service`.

## Uninstall

```bash
sudo ./uninstall.sh
```

## Verify

```bash
systemctl is-active gpu-clock-cap.service
nvidia-smi --query-gpu=clocks.gr,clocks.max.gr --format=csv
nvidia-smi -q -d CLOCK | grep -A1 -i 'graphics'
```

Under load, `clocks.gr` stays at or below `MAX_MHZ`.

## Notes and caveats

- Requires the NVIDIA driver and `nvidia-smi` with permission to lock clocks (root).
- The GB10 does not expose a settable power limit, so a clock ceiling is the available knob.
- Choose `MIN_MHZ` and `MAX_MHZ` within the range your GPU reports as supported; `nvidia-smi` rejects values outside it.
- Only the graphics clock is locked; memory clocks are untouched.

## License

Apache License 2.0. See [LICENSE](LICENSE).

#!/usr/bin/env bash
set -euo pipefail
# Private R14, R15 and R16 bakes must already exist in adjacent directories.
bash prep.sh
bash shade.sh
bash all.sh
sha256sum pack/*.bin > pages.sha256
python3 verify.py "${1:?pass the path to r16_motion.gd}"

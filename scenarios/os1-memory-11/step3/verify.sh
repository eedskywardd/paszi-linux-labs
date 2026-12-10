#!/usr/bin/env bash
set -euo pipefail
cd /root/mem11/work

[[ -f swap_summary.txt ]] || { echo "✗ Нет swap_summary.txt."; exit 1; }
[[ -f swaps.txt ]] || { echo "✗ Нет swaps.txt."; exit 1; }

grep -q '^SwapTotal:' swap_summary.txt || { echo "✗ Нет SwapTotal."; exit 1; }
grep -q '^SwapFree:' swap_summary.txt || { echo "✗ Нет SwapFree."; exit 1; }
[[ "$(wc -l < swap_summary.txt)" -eq 2 ]] || { echo "✗ В swap_summary.txt должно быть 2 строки."; exit 1; }

grep -q '^Filename' swaps.txt || { echo "✗ swaps.txt должен содержать заголовок /proc/swaps."; exit 1; }

echo "✓ Состояние swap исследовано."

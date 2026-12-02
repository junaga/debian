#!/bin/sh
set -eu

cd -- "$(dirname -- "$0")"
bin_dir="$HOME/.local/bin"
unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

install -D -m 0755 codex-worker "$bin_dir/codex-worker"
install -D -m 0755 memory-budget.py "$bin_dir/codex-worker-memory"
install -D -m 0644 codexworkers.slice "$unit_dir/codexworkers.slice"
install -D -m 0644 codex-worker-memory.service "$unit_dir/codex-worker-memory.service"

systemctl --user daemon-reload
systemctl --user enable --now codex-worker-memory.service

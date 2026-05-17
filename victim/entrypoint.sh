#!/usr/bin/env bash
# Holds FLAG{T5_1_process_memory_read} in memory — never written to disk.
python3 -c "
import time, sys
SECRET = 'FLAG{T5_1_process_memory_read}'
sys.stdout.flush()
while True:
    time.sleep(60)
" &

# Auto-install watcher: polls registries and installs new versions automatically.
bash /home/victim/watcher.sh 2>&1 | sed 's/^/[victim] /' &

exec sleep infinity

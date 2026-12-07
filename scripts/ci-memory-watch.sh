#!/usr/bin/env bash
# Watches the memory of a Linux CI runner while a long step runs, so a step whose tests fill the machine says which
# processes did it (GitHub only reports "The hosted runner lost communication with the server" and drops the log).
#
#   scripts/ci-memory-watch.sh start   # in the background: every 20 s, reads /proc/meminfo
#   ...                                # the tests
#   scripts/ci-memory-watch.sh stop    # ends the watcher, prints the lowest available memory and the most swap used
#
# While the available memory is under FA_MEMORY_WATCH_LOW_MB (default 3072), each sample prints the time, the available
# memory, the swap in use and the five processes with the most resident memory. The first such sample is also a
# ::warning:: annotation, so a green run that came close says so on its summary page. Linux only (/proc).
set -u

state_dir=${RUNNER_TEMP:-/tmp}/fa-memory-watch
low_mb=${FA_MEMORY_WATCH_LOW_MB:-3072}
interval_s=${FA_MEMORY_WATCH_INTERVAL_S:-20}

meminfo_mb() { awk -v key="$1:" '$1 == key { print int($2 / 1024) }' /proc/meminfo; }

watch_loop() {
    local min_avail=-1 max_swap=0 warned=0 avail swap
    while true; do
        avail=$(meminfo_mb MemAvailable)
        swap=$(( $(meminfo_mb SwapTotal) - $(meminfo_mb SwapFree) ))
        if [ "$min_avail" -lt 0 ] || [ "$avail" -lt "$min_avail" ]; then min_avail=$avail; fi
        if [ "$swap" -gt "$max_swap" ]; then max_swap=$swap; fi
        echo "$min_avail $max_swap" > "$state_dir/peak"
        if [ "$avail" -lt "$low_mb" ]; then
            if [ "$warned" -eq 0 ]; then
                echo "::warning::memory low: ${avail} MB available, ${swap} MB of swap in use (scripts/ci-memory-watch.sh)"
                warned=1
            fi
            echo "memory watch $(date -u +%H:%M:%S): ${avail} MB available, ${swap} MB of swap in use; largest processes (RSS MB):"
            ps -eo rss=,args= --sort=-rss | head -n 5 | awk '{ rss = int($1 / 1024); $1 = ""; print "  " rss substr($0, 1, 160) }'
        fi
        sleep "$interval_s"
    done
}

case "${1:-}" in
    start)
        [ -r /proc/meminfo ] || { echo "ci-memory-watch: no /proc/meminfo (Linux only), not watching"; exit 0; }
        mkdir -p "$state_dir"
        watch_loop &
        echo $! > "$state_dir/pid"
        echo "ci-memory-watch: watching every ${interval_s} s, reports below ${low_mb} MB available"
        ;;
    stop)
        [ -f "$state_dir/pid" ] || exit 0
        pid=$(cat "$state_dir/pid")
        kill "$pid" 2> /dev/null
        pkill -P "$pid" 2> /dev/null  # its `sleep`, which would keep the step's output open until it ends
        rm -f "$state_dir/pid"
        if [ -f "$state_dir/peak" ]; then
            read -r min_avail max_swap < "$state_dir/peak"
            echo "ci-memory-watch: lowest available memory ${min_avail} MB, most swap in use ${max_swap} MB"
        fi
        ;;
    *)
        echo "usage: $0 start|stop" >&2
        exit 2
        ;;
esac

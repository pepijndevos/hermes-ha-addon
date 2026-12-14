#!/bin/bash
# shellcheck shell=bash
# Mount the partitions of the localdisks option at /mnt/<basename of path>,
# e.g. /dev/disk/by-label/DATA at /mnt/DATA. Adapted from alexbelgium's
# localdisks (MIT): https://github.com/alexbelgium/hassio-addons
#
# The Supervisor only grants the container access to the configured partitions
# (never the system disk). A partition that fails to mount is logged and
# skipped, so the add-on still starts without it.

jq -r '.localdisks // [] | .[]' /data/options.json | while IFS= read -r dev; do
    target="/mnt/$(basename "$dev")"
    mkdir -p "$target"
    if mount -o nosuid,relatime,noexec "$dev" "$target"; then
        echo "[localdisks] Mounted $dev at $target"
    else
        echo "[localdisks] ERROR: could not mount $dev at $target" >&2
        rmdir "$target" 2>/dev/null || true
    fi
done

#!/bin/sh
#
# Samsung Galaxy A13 4G (SM-A137F / a13ve) Touchscreen & Display Wake Fix
# Fixes touchscreen freezing until physical screen sleep/wake cycle
#

log_msg() {
    echo "[TWRP TouchFix] $1"
}

fix_tsp() {
    # 1. Samsung TSP sysfs commands (Incell touch controller resume)
    for tsp_path in /sys/class/sec/tsp /sys/devices/virtual/sec/tsp; do
        if [ -d "$tsp_path" ]; then
            [ -e "$tsp_path/cmd" ] && echo "fw_update" > "$tsp_path/cmd" 2>/dev/null
            [ -e "$tsp_path/cmd" ] && echo "incell_power_control,0" > "$tsp_path/cmd" 2>/dev/null
            sleep 0.1
            [ -e "$tsp_path/cmd" ] && echo "incell_power_control,1" > "$tsp_path/cmd" 2>/dev/null
            [ -e "$tsp_path/cmd" ] && echo "clear_cover_mode,0" > "$tsp_path/cmd" 2>/dev/null
            [ -e "$tsp_path/input/enabled" ] && echo 0 > "$tsp_path/input/enabled" 2>/dev/null
            sleep 0.1
            [ -e "$tsp_path/input/enabled" ] && echo 1 > "$tsp_path/input/enabled" 2>/dev/null
        fi
    done

    # 2. Framebuffer / DRM blank toggle (Simula sleep/wake automatico del display)
    for fb in /sys/class/graphics/fb0/blank /sys/class/graphics/fb1/blank; do
        if [ -e "$fb" ]; then
            echo 1 > "$fb" 2>/dev/null
            sleep 0.15
            echo 0 > "$fb" 2>/dev/null
        fi
    done

    # 3. Input enabled toggle su tutti i dispositivi di input
    for inp in /sys/class/input/input*/enabled; do
        if [ -e "$inp" ]; then
            echo 1 > "$inp" 2>/dev/null
        fi
    done
}

# 1. Trigger immediato al boot
fix_tsp

# 2. Secondo trigger dopo che la GUI di TWRP ha completato il rendering
sleep 2
fix_tsp

# 3. Monitoraggio dinamico degli eventi tasto Power per sbloccare sempre il touch
getevent -l 2>/dev/null | while read -r line; do
    case "$line" in
        *KEY_POWER*UP*|*KEY_POWER*DOWN*)
            sleep 0.2
            fix_tsp
            ;;
    esac
done &

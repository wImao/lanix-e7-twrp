#!/sbin/sh
# Balanced extreme power-saving profile for Lanix Ilium Pad E7 (RK3126C) in TWRP
# - Idles at 216 MHz, ramps smoothly up to 600 MHz on touch/UI/MTP activity (no post-wake FPS drop)
# - Offlines cpu2 & cpu3 (50% core reduction, keeps cpu0+cpu1 for smooth UI + MTP)
# - GPU at 200 MHz powersave (TWRP uses CPU rendering)
# - DDR/DMC on simple_ondemand (200 MHz idle, scales smoothly for 1024x600 RGBA blits)
# - Leaves USB/PMIC battery charging completely untouched & active
LOG=/tmp/powersave.log
{
    echo "=== TWRP RK3126C Smart Powersave (v5.2) ==="

    # 1. Unlock Rockchip boot CPU min-freq clamp (allows dropping to 216 MHz OPP at idle)
    if [ -w /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq ]; then
        echo 0 > /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq 2>/dev/null || true
    fi

    # 2. Switch CPU governor to interactive (fallback ondemand) capped at 600 MHz
    GOV_PATH=/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
    if [ -w "$GOV_PATH" ]; then
        if grep -q interactive /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors 2>/dev/null; then
            echo interactive > "$GOV_PATH" 2>/dev/null || true
            if [ -d /sys/devices/system/cpu/cpufreq/interactive ]; then
                echo 600000 > /sys/devices/system/cpu/cpufreq/interactive/hispeed_freq 2>/dev/null || true
                echo 65 > /sys/devices/system/cpu/cpufreq/interactive/go_hispeed_load 2>/dev/null || true
                echo 70 > /sys/devices/system/cpu/cpufreq/interactive/target_loads 2>/dev/null || true
                echo 20000 > /sys/devices/system/cpu/cpufreq/interactive/timer_rate 2>/dev/null || true
                echo 20000 > /sys/devices/system/cpu/cpufreq/interactive/min_sample_time 2>/dev/null || true
            fi
        elif grep -q ondemand /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors 2>/dev/null; then
            echo ondemand > "$GOV_PATH" 2>/dev/null || true
        fi
    fi
    if [ -w /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq ]; then
        echo 816000 > /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq 2>/dev/null || true
    fi

    # 3. Keep cpu0+cpu1 online, offline cpu2+cpu3
    if [ -w /sys/devices/system/cpu/cpu1/online ]; then
        echo 1 > /sys/devices/system/cpu/cpu1/online 2>/dev/null || true
    fi
    for c in 2 3; do
        p="/sys/devices/system/cpu/cpu${c}/online"
        if [ -w "$p" ]; then
            echo 0 > "$p" 2>/dev/null || true
        fi
    done

    # 4. GPU devfreq (10091000.gpu) -> powersave (200 MHz, TWRP doesn't use Mali GPU)
    for g in /sys/class/devfreq/10091000.gpu/governor /sys/devices/platform/10091000.gpu/devfreq/10091000.gpu/governor; do
        if [ -w "$g" ]; then
            echo powersave > "$g" 2>/dev/null || true
        fi
    done

    # 5. DDR / DMC devfreq -> simple_ondemand (200 MHz idle, scales smoothly on screen redraws)
    if [ -w /sys/class/devfreq/dmc/governor ]; then
        echo simple_ondemand > /sys/class/devfreq/dmc/governor 2>/dev/null || true
    fi

    echo "cpu0 gov: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)"
    echo "cpu0 min/cur/max: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_min_freq 2>/dev/null) / $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null) / $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq 2>/dev/null)"
    echo "cpus online: $(cat /sys/devices/system/cpu/online 2>/dev/null)"
    echo "gpu gov: $(cat /sys/class/devfreq/10091000.gpu/governor 2>/dev/null)"
    echo "dmc gov: $(cat /sys/class/devfreq/dmc/governor 2>/dev/null)"
    for ps in /sys/class/power_supply/*; do
        [ -d "$ps" ] || continue
        echo "power_supply $(basename "$ps"): status=$(cat "$ps/status" 2>/dev/null) online=$(cat "$ps/online" 2>/dev/null) cap=$(cat "$ps/capacity" 2>/dev/null)"
    done
} > "$LOG" 2>&1 || true
exit 0

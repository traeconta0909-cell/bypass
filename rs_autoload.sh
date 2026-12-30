#!/system/bin/sh
rm -f /data/local/tmp/rs_autoload.log >/dev/null 2>&1
exec >/dev/null 2>&1

if [ "$(uname -r)" != "4.19.195" ] || [ "$(uname -m)" != "x86_64" ]; then
    echo "kernel mismatch: $(uname -r) $(uname -m)"
    exit 0
fi

if grep -q '^BstkModuleControll ' /proc/modules && [ ! -r /sys/class/misc/bstk_control/dev ]; then
    [ -w /sys/module/BstkModuleControll/parameters/prepare_unload ] && echo 1 > /sys/module/BstkModuleControll/parameters/prepare_unload 2>/dev/null
    rmmod BstkModuleControll 2>/dev/null || true
fi

if ! grep -q '^BstkModuleControll ' /proc/modules; then
    insmod /data/local/rs/BstkModuleControll.ko || { echo "insmod BstkModuleControll.ko failed rc=$?"; exit 0; }
fi

if [ ! -c /dev/bstk_control ] && [ -r /sys/class/misc/bstk_control/dev ]; then
    rm -f /dev/bstk_control 2>/dev/null || true
    IFS=: read -r MAJ MIN < /sys/class/misc/bstk_control/dev
    mknod /dev/bstk_control c "$MAJ" "$MIN"
fi
[ -c /dev/bstk_control ] && chmod 600 /dev/bstk_control

if [ -r /data/local/rs/ff_battery_profile.ko ]; then
    if ! grep -q '^ff_battery_profile ' /proc/modules; then
        insmod /data/local/rs/ff_battery_profile.ko 2>/dev/null || true
    fi
    if [ "$(readlink -f /sys/class/power_supply/battery 2>/dev/null)" = "/sys/devices/bv9800-battery-profile/power_supply/battery" ] && [ -e /sys/class/power_supply/AC ]; then
        if [ "$(readlink -f /sys/class/power_supply/AC 2>/dev/null)" = "/sys/devices/LNXSYSTM:00/LNXSYBUS:00/PNP0A03:00/ACPI0003:00/power_supply/AC" ] && [ -w /sys/bus/acpi/drivers/ac/unbind ]; then
            printf '%s' 'ACPI0003:00' > /sys/bus/acpi/drivers/ac/unbind 2>/dev/null || true
        fi
        if [ -e /sys/class/power_supply/AC ] && [ -w /sys/bus/acpi/drivers/ac/bind ]; then
            printf '%s' 'ACPI0003:00' > /sys/bus/acpi/drivers/ac/bind 2>/dev/null || true
        fi
    fi
fi

if [ -r /data/local/rs/ff_cpu_thermal.ko ]; then
    if ! grep -q '^ff_cpu_thermal ' /proc/modules; then
        insmod /data/local/rs/ff_cpu_thermal.ko 2>/dev/null || true
    fi
    found_tz=0
    for zone in /sys/class/thermal/thermal_zone*; do
        [ -r "$zone/type" ] && [ "$(cat "$zone/type" 2>/dev/null)" = "cpu-virtual" ] && found_tz=1
    done
    [ "$found_tz" -eq 1 ] || rmmod ff_cpu_thermal 2>/dev/null || true
fi

if grep -qw hpet /sys/devices/system/clocksource/clocksource0/available_clocksource 2>/dev/null; then
    echo hpet > /sys/devices/system/clocksource/clocksource0/current_clocksource 2>/dev/null || true
fi

if [ -x /data/local/rs/rs_zygote_build ]; then
    /data/local/rs/rs_zygote_build >/dev/null 2>&1 || true
fi

exit 0

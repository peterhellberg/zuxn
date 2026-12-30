#!/bin/sh
# Create a Varvara .theme file (6 raw bytes) in the current directory.
#
# Usage:   make-theme.sh COLOR0 COLOR1 COLOR2 COLOR3
# Example: make-theme.sh 000 a5c 6ca fff
#
# Colors are RGB or RRGGBB, with an optional (quoted) leading '#'. Varvara has
# 4 bits per channel, so only the high digit of each RRGGBB pair is used.
set -eu

if [ $# -ne 4 ]; then
    echo "Usage: $0 COLOR0 COLOR1 COLOR2 COLOR3 (e.g. 000 a5c 6ca fff)" >&2
    exit 1
fi

r= g= b=

for arg in "$@"; do
    color=${arg#\#}

    case $color in
        *[!0-9a-fA-F]*) color= ;;
        ??????) color=$(echo "$color" | cut -c1,3,5) ;;
        ???) ;;
        *) color= ;;
    esac

    if [ -z "$color" ]; then
        echo "$0: invalid color '$arg' (expected RGB or RRGGBB)" >&2
        exit 1
    fi

    gb=${color#?}
    r=$r${color%??} g=$g${gb%?} b=$b${gb#?}
done

# Octal escapes, since \x is not supported by every printf.
escapes=
for word in "$r" "$g" "$b"; do
    escapes=$escapes$(printf '\\%03o\\%03o' "0x${word%??}" "0x${word#??}")
done

printf "$escapes" > .theme
echo "Wrote .theme: $r $g $b"

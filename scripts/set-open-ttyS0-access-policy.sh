#!/bin/sh
set -eu

file=/etc/rc.local
line='chmod a+rw /dev/ttyS0 && stty -F /dev/ttyS0 9600'

if grep -Fqx "$line" "$file"; then
    exit 0
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' 0

awk -v line="$line" '
    { lines[NR] = $0 }
    END {
        for (i = NR; i >= 1; i--) {
            if (lines[i] == "exit 0") {
                insert = i
                break
            }
        }

        if (!insert) {
            print "Error: no line exactly matching exit 0 found" > "/dev/stderr"
            exit 1
        }

        for (i = 1; i <= NR; i++) {
            if (i == insert) print line
            print lines[i]
        }
    }
' "$file" > "$tmp"

cat "$tmp" > "$file"


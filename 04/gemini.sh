#!/usr/bin/env bash
LC_ALL=C

line=$(tr -d '\n' < "$1")
n=${#line}

declare -a pos val
declare -A seen
count=0

# 1. Pre-filter once: store only non-'?' indices and characters
for (( i = 0; i < n; i++ )); do
    ch=${line:i:1}
    if [[ $ch != '?' ]]; then
        pos[count]=$i
        val[count]=$ch
        seen["$ch"]=1
        (( count++ ))
    fi
done

min_j=${#seen[@]}
(( min_j == 0 )) && { echo 1; exit 0; }

# 2. Check candidate periods using only the filtered positions
for (( j = min_j; j < n; j++ )); do
    shortest_seq=()
    fail=0

    for (( idx = 0; idx < count; idx++ )); do
        (( key = pos[idx] % j ))
        ch=${val[idx]}

        if [[ -z ${shortest_seq[key]} ]]; then
            shortest_seq[key]=$ch
        elif [[ ${shortest_seq[key]} != "$ch" ]]; then
            fail=1
            break
        fi
    done

    if (( ! fail )); then
        echo "$j"
        exit 0
    fi
done

echo "$n"

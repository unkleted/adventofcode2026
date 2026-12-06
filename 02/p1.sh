#!/usr/bin/env bash

declare -A map
map[r]=0
map[o]=1
map[y]=2
map[g]=3
map[b]=4
map[v]=5

distance=0
previous=r

while read -rn 1 current; do
    # c_minus_p=$(( ${map[$current]} - ${map[$previous]} ))
    c_minus_p=$(( map["$current"] - map["$previous"] ))
    if (( c_minus_p > 0 )); then
        distance=$(( distance + c_minus_p ))
    elif (( c_minus_p == 0 )); then
        distance=$(( distance + 6 ))
    else
        distance=$(( distance + 6 + c_minus_p ))
    fi
    previous=$current
done < "$1"

echo $distance
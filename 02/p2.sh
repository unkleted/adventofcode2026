#!/usr/bin/env bash

declare -A map=([r]=0 [o]=1 [y]=2 [g]=3 [b]=4 [v]=5)
declare -A letters

# 1. Read safely with IFS= and -r, ignoring newlines/unmapped chars
while IFS= read -r -n 1 current; do
    [[ -n "$current" ]] && letters["$current"]+="$current"
done < "$1"

# 2. Build sorted string (no need for the -n check; unset keys expand to empty)
new_string=""
for letter in r v b g y o; do
    new_string+="${letters[$letter]}"
done

# 3. Walk the string in memory instead of spawning a process substitution
distance=0
previous=r

for (( i = 0; i < ${#new_string}; i++ )); do
    current="${new_string:i:1}"
    c_minus_p=$(( map["$current"] - map["$previous"] ))

    if (( c_minus_p > 0 )); then
        (( distance += c_minus_p ))
    elif (( c_minus_p == 0 )); then
        (( distance += 6 ))
    else
        (( distance += 6 + c_minus_p ))
    fi

    previous="$current"
done

echo "$distance"

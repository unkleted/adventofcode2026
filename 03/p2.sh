#!/usr/bin/env bash

mapfile -t lines < "$1"

squares=0

declare -a rows cols

for (( r = 0; r < ${#lines[@]}; r++ )); do
    for (( i = 0; i < ${#lines["$r"]}; i++ )); do
        if [[ ${lines["$r"]:$i:1} == '#' ]]; then
            rows[j]="$r"
            cols[j++]="$i"
        fi
    done
done

for (( j=0; j < (${#rows[@]}-1); j++)); do
    for (( k=j+1; k < (${#rows[@]}-2); k++)); do
        if (( rows[k] >= rows[j] && cols[k] > cols[j] )); then
            (( dr = rows[k] - rows[j] ))
            (( dc = cols[k] - cols[j] ))
            (( r3 = rows[j] + dc ))
            (( c3 = cols[j] - dr ))
            (( r4 = rows[k] + dc ))
            (( c4 = cols[k] - dr ))
            
            (( c3 >= 0 && c4 >= 0 && r3 < ${#lines[@]} && r4 < ${#lines[@]} )) || continue
            
            if [[ ${lines["$r3"]:$c3:1} == '#' \
                && ${lines["$r4"]:$c4:1} == '#' ]]; then
                # echo "⌜(${rows["$j"]}, ${cols["$j"]}) (${rows["$k"]}, ${cols["$k"]})⌝"
                # echo "⌞($r3, $c3} ($r4, $c4)⌟"
                (( squares++ ))
            fi
        fi
    done
done

echo "$squares squares"
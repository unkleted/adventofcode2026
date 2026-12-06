#!/usr/bin/env bash

num_instructions_req=0

while read -r line || [[ -n "$line" ]]; do
    unset letters
    declare -A letters

    for (( i=0; i < ${#line}; i++)); do
        letter=${line:$i:1}
        if [[ $letter != '?' ]]; then
            (( letters["$letter"]++ ))
        fi
    done
    
    if (( ${#letters[@]} == 0 )); then
        ((num_instructions_req++))
        continue
    fi

    found=""
    for (( j=${#letters[@]}; j < ${#line}; j++ )); do
            unset shortest_seq
            declare -a shortest_seq
            fail=''
            key=-1
            for (( k=0; k < ${#line}; k++)); do
                (( ++key == j )) && key=0
                if [[ ${line:$k:1} == '?' ]]; then
                    continue
                fi
                if [[ -z ${shortest_seq["$key"]} ]]; then
                    shortest_seq["$key"]=${line:$k:1}
                elif [[ -n ${shortest_seq["$key"]} \
                    && ${shortest_seq["$key"]} != "${line:$k:1}" ]]; then
                    fail=1
                    break
                fi      
            done
            if [[ -z $fail ]]; then
                # echo $line $j
                ((num_instructions_req+=j))
                found=$j
                break
            fi
    done
    
    if [[ -z $found ]]; then
        (( num_instructions_req += ${#line} ))
    fi


done < "$1"

echo $num_instructions_req
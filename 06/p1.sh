#!/usr/bin/env bash

declare -A graph

while IFS='-' read -r id rest || [[ -n $id ]]; do
    
    if [[ -z ${graph["$id"]} ]]; then
        graph["$id"]="$rest"
    else
        graph["$id"]+=",$rest"
    fi

    IFS=',' read -ra neighbors <<< "$rest"
    for n in "${neighbors[@]}"; do
        if [[ -z ${graph["$n"]} ]]; then
            graph["$n"]="$id"
        else
            graph["$n"]+=",$id"
        fi
    done
done < "$1"


while (( ${#graph[@]} > 1 )); do
    not_center=()

    # check for IDs with fewer than 4 neighbors. Those jerks are corners and 
    # edges and we don't want them
    for key in "${!graph[@]}"; do
        IFS=',' read -ra neighbors <<< "${graph[$key]}"
        # declare -p neighbors
        if [[ ${#neighbors[@]} -ne  4 ]]; then
            not_center+=("$key")
            unset "graph[$key]"
        fi
    done
    
    # Look through all the IDs that are left. Un-neighbor any of the ID's 
    # that were removed in the above pass. 
    for key in "${!graph[@]}"; do
        unset neighbors
        IFS=',' read -ra neighbors <<< "${graph[$key]}"
        for i in "${!neighbors[@]}"; do
            neighbor="${neighbors[$i]}"
            for gone in "${not_center[@]}"; do
                if [[ $neighbor == "$gone" ]]; then
                    unset 'neighbors[i]'
                fi
            done
        done
        csv=''
        for n in "${neighbors[@]}"; do
            csv+="$n,"
        done
        [[ -n $csv ]] && csv=${csv:0:-1}
        graph["$key"]="$csv"
    done
    # declare -p not_center
done
declare -p graph

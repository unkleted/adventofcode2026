#!/usr/bin/env bash
LC_ALL=C

[[ -f "$1" ]] || { echo "Usage: $0 <input_file>"; exit 1; }

LIMIT="$2"

read -ra raw_buttons < "$1"

declare -a op arg1 arg2
btn_count=0

for b in "${raw_buttons[@]}"; do
    b=${b#[}
    b=${b%]}
    [[ -z $b ]] && continue

    case "$b" in
        oct)   op[btn_count]=1 ;;
        bksp)  op[btn_count]=2 ;;
        \**)   op[btn_count]=3; arg1[btn_count]=${b#\*} ;;
        /*)    op[btn_count]=4; arg1[btn_count]=${b#/} ;;
        *-\>*) op[btn_count]=5; arg1[btn_count]=${b%->*}; arg2[btn_count]=${b#*->} ;;
        *)     op[btn_count]=6; arg1[btn_count]=$b ;;
    esac
    (( btn_count++ ))
done

# Associative array = O(1) C hash table (instead of O(N) linked-list indexed array)
declare -A seen=([0]=1)
declare -A frontier=([0]=1)
sum=0

while (( ${#frontier[@]} > 0 )); do
    declare -A next_frontier=()

    for num in "${!frontier[@]}"; do
        for (( b = 0; b < btn_count; b++ )); do
            case ${op[b]} in
                1) printf -v result '%o' "$num" ;;
                2) result=${num:0:-1}; [[ -z $result ]] && result=0 ;;
                3) (( result = num * arg1[b] )) ;;
                4) (( result = num / arg1[b] )) ;;
                5) result=${num//"${arg1[b]}"/"${arg2[b]}"} ;;
                6) (( num == 0 )) && result=${arg1[b]} || result=$num${arg1[b]} ;;
            esac

            (( result = 10#${result:-0} ))
            if (( result < LIMIT )) && [[ -z ${seen[$result]} ]]; then
                seen[$result]=1
                next_frontier[$result]=1
                (( sum += result ))
            fi
        done
    done

    unset frontier
    declare -A frontier
    for n in "${!next_frontier[@]}"; do
        frontier[$n]=1
    done
done

echo "$sum"

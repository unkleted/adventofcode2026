#!/usr/bin/env bash

declare -a seen=( [0]=0 )
declare -a frontier=( [0]=0 )

readarray -d ' ' buttons < "$1"

# begone ye fucking brackets
regex='\[(.+)\]'
for (( i=0; i < ${#buttons[@]}; i++ )); do
    if [[ ${buttons["$i"]} =~ ${regex} ]]; then
        buttons["$i"]=${BASH_REMATCH[1]}
    fi
done
# brackets are gone!

for (( press = 1; press <= 3; press++ )); do
    declare -a next_frontier=()
    for num in "${!frontier[@]}"; do
        for button in ${buttons[@]}; do
            case $button in
                oct)
                    # literal match
                    # echo you got an octal
                    # result=$(printf '%o' $num)
                    printf -v result '%o' $num
                    ;;
                bksp)
                    # literal match
                    # echo you got a backspace
                    result=${num:0:-1}
                    [[ -z $result ]] && result=0
                    ;;
                \**)
                    # starts with '*'
                    A=${button#\*}
                    # echo multiplying by $A
                    result=$(( $num * $A ))
                    ;;
                /*)
                    # starts with '/'
                    A=${button#/}
                    # echo dividing by $A
                    result=$(( $num / $A ))
                    ;;
                *-\>*)
                    # contains '->'
                    A=${button%->*}
                    B=${button#*->}
                    # echo Swapping $A with $B
                    result=${num//$A/$B}
                    ;;
                *)
                    A=$button
                    # echo pressing $A
                    if (( $num == 0 )); then
                        result=$A
                    else
                        result=$num$A
                    fi
                    ;;
            esac

            result=$(( 10#$result ))    # strip leading 0000zeros0000
            if [[ -z ${seen[$result]} ]]; then
                # this looks new. lets go exploring!
                next_frontier[$result]=$press
            fi
        done
    done
    
    # Add numbers to seen
    for n in "${!next_frontier[@]}"; do
        seen[$n]=$press
    done

    # make next_frontier frontier
    unset frontier
    declare -a frontier
    for n in "${!next_frontier[@]}"; do
        frontier[$n]=$press
    done

done

declare -p seen

echo ${#seen[@]}

# sum all the numbers in seen
sum=0
for n in "${!seen[@]}"; do
    (( sum += n ))
done

echo $sum

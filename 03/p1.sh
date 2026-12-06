#!/usr/bin/env bash

mapfile -t lines < "$1"

squares=0

# this might be the corner of a square. try not to get too excited
top_left_corner_candidate() {
    local row_index column_index i r length
    row_index="$1"
    column_index="$2"
    
    for (( i = column_index + 1; i < ${#lines["$row_index"]}; i++ )); do
        if [[ ${lines["$row_index"]:$i:1} == '#' ]]; then
            (( length = i - column_index ))
            if (( row_index + length <  ${#lines[@]} )); then
                top_right_corner_candidate "$row_index" "$column_index" "$i"
            fi
        fi
    done
}

# omg this could be another corner! now we know the length and can look for 
# the other 2!
top_right_corner_candidate() {
    local top_left_row_i top_left_col_i top_right_row_i top_right_col_i
    local bot_left_row_i bot_left_col_i bot_right_row_i bot_right_col_i
    local side_length

    top_left_row_i="$1"
    top_right_row_i="$1"
    
    top_left_col_i="$2"
    top_right_col_i="$3"

    (( side_length = top_right_col_i - top_left_col_i))
    
    (( bot_left_row_i = top_left_row_i + side_length ))
    (( bot_right_row_i = top_right_row_i + side_length ))
    bot_left_col_i=$top_left_col_i
    bot_right_col_i=$top_right_col_i
    
    [[ ${lines["$bot_left_row_i"]:$bot_left_col_i:1} == '#' ]] \
        && [[ ${lines["$bot_right_row_i"]:$bot_right_col_i:1} == '#' ]] \
        && (( squares++ ))
        # && echo "we found a squrae? ($top_left_row_i, $top_left_col_i) ($top_right_row_i, $top_right_col_i) ($bot_left_row_i, $bot_left_col_i) ($bot_right_row_i, $bot_right_col_i)"

}

# for row in ${lines[@]}; do 
for (( r = 0; r < (${#lines[@]} - 1); r++ )); do
    for (( i = 0; i < (${#lines["$r"]} - 1); i++ )); do
        if [[ ${lines["$r"]:$i:1} == '#' ]]; then
            top_left_corner_candidate $r $i
        fi
    done
done

echo "found $squares"
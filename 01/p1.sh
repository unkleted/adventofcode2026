#!/usr/bin/env bash

INPUT="./input.txt"

i=1; while read -r _ n; do (( i *= n )); done < <(sort $INPUT | uniq -c | sort -n | tail -3); echo $i

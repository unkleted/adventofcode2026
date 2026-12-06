#!/usr/bin/env bash

INPUT="./input.txt"

i=1; while read -r _ n; do i=$(( i * n )); done < <(sort -r $INPUT | uniq -c | sort | head -3); echo $i

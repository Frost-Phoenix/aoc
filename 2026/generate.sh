#!/usr/bin/env bash

set -e

TEMPLATE="day00"

generate_day() {
    local name="$1"
    local template_file="$TEMPLATE/$TEMPLATE.odin"
    local dir="$name"
    local file="$dir/$name.odin"

    mkdir "$dir"
    cp "$template_file" "$file"
    sed -i "s/package $TEMPLATE/package $name/" "$file"
    touch "$dir/test.txt"
    touch "$dir/input.txt"
}

days=${1:-$(seq 1 12)}

for day in $days; do
    name="day$(printf "%02d" "$day")"

    if [ -d "$name" ]; then
        echo "skipping $name (already exists)"
        continue
    fi

    generate_day "$name"
    echo "generated $name"
done

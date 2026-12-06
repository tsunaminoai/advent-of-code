#!/usr/bin/env bash
set -e

if [ "$#" -ne 1 ]; then
    echo "Usage: devbox run new-day <day>"
    exit 1
fi

DAY=$1
# zero pad
DAY_STR=$(printf '%02d' "$DAY")

YEAR_DIR="src/2026"
DATA_DIR="$YEAR_DIR/data"
TEMPLATE="$YEAR_DIR/template.zig"
NEW_ZIG="$YEAR_DIR/day${DAY_STR}.zig"
NEW_DATA="$DATA_DIR/day${DAY_STR}.txt"

# create directories if missing
mkdir -p "$DATA_DIR"

# copy template
cp "$TEMPLATE" "$NEW_ZIG"

# replace day number and data path
sed -i "s/DAYNUMBER/${DAY}/g" "$NEW_ZIG"
sed -i "s/data\/day01.txt/data\/day${DAY_STR}.txt/g" "$NEW_ZIG"

# create blank data file
echo "" > "$NEW_DATA"

echo "Created $NEW_ZIG and $NEW_DATA"
echo ""
echo "Run `zig build --watch day${DAY_STR}_test` to build and test the new day."
echo ""

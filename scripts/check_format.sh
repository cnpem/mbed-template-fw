#!/usr/bin/env bash

set -euo pipefail

# Find all tracked C/C++ source files inside app/.
mapfile -d '' source_files < <(
    git ls-files -z -- \
        ':(glob)app/**/*.c' \
        ':(glob)app/**/*.h' \
        ':(glob)app/**/*.cc' \
        ':(glob)app/**/*.hh' \
        ':(glob)app/**/*.cpp' \
        ':(glob)app/**/*.hpp' \
        ':(glob)app/**/*.cxx' \
        ':(glob)app/**/*.hxx'
)

if ((${#source_files[@]} == 0)); then
    echo "No C/C++ source files found."
    exit 0
fi

# Check formatting.
if clang-format --dry-run --Werror "${source_files[@]}"; then
    echo "All files are correctly formatted."
    exit 0
fi

# Print formatting differences.
echo
echo "Formatting violations found. Expected changes:"
echo

for file in "${source_files[@]}"; do
    diff --color=always -u \
        --label "$file (current)" \
        --label "$file (clang-format)" \
        "$file" <(clang-format "$file") || true
done

echo
echo "Run clang-format -i <files> to fix formatting."

exit 1

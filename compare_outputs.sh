#!/usr/bin/env bash

set -u
set -o pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOTAL_TESTS=15

normalize_actual_output() {
    tail -n +5 "$1" | sed '$d' | sed '$d' | sed -E \
        -e 's/^Soot started on .*/Soot started on <normalized>/' \
        -e 's/^Soot finished on .*/Soot finished on <normalized>/'
}

run_one() {
    local test_name="$1"
    local testcase_dir="$ROOT_DIR/testcases/$test_name"
    local expected_file="$testcase_dir/Test"

    if [[ ! -d "$testcase_dir" ]]; then
        echo "[$test_name] skipped: missing testcase directory"
        return 0
    fi

    if [[ ! -f "$expected_file" ]]; then
        echo "[$test_name] skipped: missing expected output file"
        return 0
    fi

    local actual_file
    actual_file="$(mktemp)"
    local actual_normalized
    actual_normalized="$(mktemp)"

    if bash "$ROOT_DIR/run.sh" "$test_name" >"$actual_file" 2>&1; then
        normalize_actual_output "$actual_file" >"$actual_normalized"

        if diff -u "$expected_file" "$actual_normalized" >/dev/null; then
            echo "[$test_name] PASS"
        else
            echo "[$test_name] FAIL"
            diff -u "$expected_file" "$actual_normalized" || true
        fi
    else
        echo "[$test_name] FAIL: run.sh returned a non-zero exit code"
        cat "$actual_file"
    fi

    rm -f "$actual_file"
    rm -f "$actual_normalized"
}

if [[ $# -gt 0 ]]; then
    for test_name in "$@"; do
        run_one "$test_name"
    done
else
    for i in $(seq 1 "$TOTAL_TESTS"); do
        run_one "Test$i"
    done
fi
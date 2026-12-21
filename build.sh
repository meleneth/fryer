#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
cmake -S . -B build/native -DCMAKE_BUILD_TYPE=Debug "$@"
cmake --build build/native --parallel
ctest --test-dir build/native --output-on-failure

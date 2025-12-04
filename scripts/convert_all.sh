#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/_build/bin"

mkdir -p "${BUILD_DIR}"

echo "Compiling BRIGHT egr_to_csr converter..."
nvcc -O3 "${ROOT_DIR}/libBright/egr_to_csr.cu" -o "${BUILD_DIR}/egr_to_csr"

echo "Converting .egr files in data/ to .csr..."
for egr_file in "${ROOT_DIR}"/data/*.egr; do
    if [ -f "$egr_file" ]; then
        csr_file="${egr_file%.egr}.csr"
        echo "Converting $egr_file to $csr_file"
        "${BUILD_DIR}/egr_to_csr" "$egr_file" "$csr_file"
    fi
done

echo "Conversion complete."
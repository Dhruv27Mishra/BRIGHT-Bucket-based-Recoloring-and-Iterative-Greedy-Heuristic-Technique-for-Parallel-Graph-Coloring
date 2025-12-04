#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/_build/bin"

mkdir -p "${BUILD_DIR}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "Compiling BRIGHT kernel..."
nvcc -O3 -arch=sm_75 "${ROOT_DIR}/libBright/BRIGHT.cu" -o "${BUILD_DIR}/bright"

RESULTS_CSV="${ROOT_DIR}/results_bright.csv"
echo "Dataset,BRIGHT Colors" > "${RESULTS_CSV}"

run_and_measure_colors() {
    local dataset=$1
    local total_colors=0
    for i in {1..10}; do
        local output
        output=$("${BUILD_DIR}/bright" "$dataset")
        local colors
        colors=$(echo "$output" | grep "No of colors used:" | awk '{print $5}')
        total_colors=$(echo "$total_colors + $colors" | bc)
    done
    local avg_colors
    avg_colors=$(echo "scale=2; $total_colors / 10" | bc)
    echo "$avg_colors"
}

process_dataset() {
    local dataset=$1
    local dataset_name
    dataset_name=$(basename "$dataset")
    echo -e "${BLUE}Processing $dataset_name...${NC}"
    bright_colors=$(run_and_measure_colors "$dataset")
    echo "$dataset_name,$bright_colors" >> "${RESULTS_CSV}"
    echo -e "${YELLOW}Results for $dataset_name:${NC}"
    echo -e "${GREEN}BRIGHT (CUDA):${NC} Colors: ${bright_colors}"
    echo "----------------------------------------"
}

echo -e "${BLUE}Starting BRIGHT color-count experiments on all CSR graphs...${NC}"
for dataset in "${ROOT_DIR}"/data/*.csr; do
    [ -f "$dataset" ] || continue
    process_dataset "$dataset"
done

echo -e "\n${YELLOW}Final BRIGHT Color Results Table:${NC}"
echo -e "${BLUE}=============================================${NC}"
echo -e "${BLUE}| Dataset | BRIGHT Colors |${NC}"
echo -e "${BLUE}=============================================${NC}"

tail -n +2 "${RESULTS_CSV}" | while IFS=, read -r dataset bright_colors; do
    printf "| %-20s | %-13.2f |\n" \
        "$dataset" "$bright_colors"
done

echo -e "${BLUE}=============================================${NC}"
echo -e "\n${GREEN}All processing complete! Results saved in ${RESULTS_CSV}${NC}"
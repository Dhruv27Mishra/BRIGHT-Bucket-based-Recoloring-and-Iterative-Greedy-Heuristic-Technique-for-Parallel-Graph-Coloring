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

RESULTS_CSV="${ROOT_DIR}/results.csv"
echo "Dataset,BRIGHT Time (s),BRIGHT Colors" > "${RESULTS_CSV}"

run_and_measure_bright() {
    local dataset=$1
    local total_time=0
    local total_colors=0
    for i in {1..10}; do
        local output
        output=$("${BUILD_DIR}/bright" "$dataset")
        local time
        time=$(echo "$output" | grep "Average time in seconds:" | awk '{print $5}')
        local colors
        colors=$(echo "$output" | grep "No of colors used:" | awk '{print $5}')
        total_time=$(echo "$total_time + $time" | bc)
        total_colors=$(echo "$total_colors + $colors" | bc)
    done
    local avg_time
    avg_time=$(echo "scale=6; $total_time / 10" | bc)
    local avg_colors
    avg_colors=$(echo "scale=2; $total_colors / 10" | bc)
    echo "$avg_time $avg_colors"
}

process_dataset() {
    local csr_file=$1
    local dataset_name
    dataset_name=$(basename "$csr_file")
    echo -e "${BLUE}Processing $dataset_name...${NC}"

    read bright_time bright_colors < <(run_and_measure_bright "$csr_file")

    echo "$dataset_name,$bright_time,$bright_colors" >> "${RESULTS_CSV}"

    echo -e "${YELLOW}Results for $dataset_name:${NC}"
    echo -e "${GREEN}BRIGHT:${NC} ${bright_time}s, Colors: ${bright_colors}"
    echo "----------------------------------------"
}

echo -e "${BLUE}Starting BRIGHT experiments over all CSR graphs in data/...${NC}"
for csr_file in "${ROOT_DIR}"/data/*.csr; do
    [ -f "$csr_file" ] || continue
    process_dataset "$csr_file"
done

echo -e "\n${YELLOW}Final BRIGHT Results Table:${NC}"
echo -e "${BLUE}==============================================${NC}"
echo -e "${BLUE}| Dataset | BRIGHT Time (s) | BRIGHT Colors |${NC}"
echo -e "${BLUE}==============================================${NC}"

tail -n +2 "${RESULTS_CSV}" | while IFS=, read -r dataset bright_time bright_colors; do
    printf "| %-20s | %-14.3f | %-13.2f |\n" \
        "$dataset" "$bright_time" "$bright_colors"
done

echo -e "${BLUE}==============================================${NC}"
echo -e "\n${GREEN}All processing complete! Results saved in ${RESULTS_CSV}${NC}"
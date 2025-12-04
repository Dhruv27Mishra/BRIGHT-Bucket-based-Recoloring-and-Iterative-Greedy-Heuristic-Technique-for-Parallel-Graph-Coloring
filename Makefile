CUDA_ARCH ?= sm_75
NVCC      ?= nvcc

ROOT_DIR  := $(CURDIR)
BUILD_DIR := $(ROOT_DIR)/_build/bin

BRIGHT_SRC      := $(ROOT_DIR)/libBright/BRIGHT.cu
CONVERTER_SRC   := $(ROOT_DIR)/libBright/egr_to_csr.cu

BRIGHT_BIN      := $(BUILD_DIR)/bright
CONVERTER_BIN   := $(BUILD_DIR)/egr_to_csr

.PHONY: all bright converter run-all run-bright clean

all: bright

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

bright: $(BRIGHT_BIN)

$(BRIGHT_BIN): $(BRIGHT_SRC) | $(BUILD_DIR)
	$(NVCC) -O3 -arch=$(CUDA_ARCH) $(BRIGHT_SRC) -o $(BRIGHT_BIN)

converter: $(CONVERTER_BIN)

$(CONVERTER_BIN): $(CONVERTER_SRC) | $(BUILD_DIR)
	$(NVCC) -O3 $(CONVERTER_SRC) -o $(CONVERTER_BIN)

run-all: bright
	cd scripts && chmod +x run_all.sh && ./run_all.sh

run-bright: bright
	cd scripts && chmod +x run_sga.sh && ./run_sga.sh

clean:
	rm -rf $(BUILD_DIR) results.csv results_bright.csv



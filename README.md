## BRIGHT: Bucket-based Recoloring and Iterative Greedy Heuristic Technique for Parallel Graph Coloring on GPUs

This repository contains the GPU implementation and experimental scripts for **BRIGHT**, a bucket-based parallel graph coloring algorithm implemented in CUDA, intended for **research on graph analytics, graph coloring, and cache replacement policies**.

BRIGHT is designed as a **research artifact** to support:

- **High-throughput graph coloring experiments** on large graphs stored in CSR format.
- **Reproducible evaluation workflows** for cache replacement and graph analytics studies.
- **Easy integration as a baseline or component** in larger experimental frameworks (e.g., simulator stacks, cache simulators).

---

### Repo Structure (Research Artifact)

- **Core implementation**
  - `libBright/BRIGHT.cu`: BRIGHT CUDA kernel and driver.
  - `libBright/ECLgraph.h`: Common graph data structure and helper routines.
  - `libBright/egr_to_csr.cu`: Tool to convert `.egr` graphs to `.csr`.
- **Experimental data (excluded from version control)**
  - `data/`: Place your graph inputs in `.egr` and/or `.csr` formats here.
- **Experiment scripts**
  - `scripts/convert_all.sh`: Build the converter and turn all `.egr` graphs in `data/` into `.csr`.
  - `scripts/run_all.sh`: Build BRIGHT and run timing + color-count experiments over all `.csr` graphs; writes `results.csv`.
  - `scripts/run_sga.sh`: Alternate BRIGHT script focusing on average color counts; writes `results_bright.csv`.
- **Build & configuration**
  - `Makefile`: Convenience targets for building binaries and running experiments.
  - `_build/bin/`: Auto-created output directory for compiled CUDA binaries.

---

### Requirements

- NVIDIA GPU with CUDA support (the scripts currently assume a compute capability compatible with `-arch=sm_75`; adjust as needed for your hardware).
- CUDA toolkit (`nvcc`) installed and available on your `PATH`.
- POSIX-compatible shell environment (tested with `bash`).
- (Optional) Python 3 if you want to post-process the CSV results yourself.

---

### Usage

All commands below are run from the repository root. You can either use the provided `Makefile` targets or call the scripts in `scripts/` directly.

#### 0. Build with Makefile (recommended)

```bash
make bright        # build _build/bin/bright
make converter     # build _build/bin/egr_to_csr
make run-all       # run timing + color-count experiments (results.csv)
make run-bright    # run color-count-only experiments (results_bright.csv)
```

#### 1. Convert `.egr` graphs to `.csr`

```bash
cd scripts
chmod +x convert_all.sh
./convert_all.sh
```

This will:

- Build the converter at `_build/bin/egr_to_csr`.
- Convert every `.egr` file in `data/` into a corresponding `.csr` file.

#### 2. Run BRIGHT timing + color-count experiments

```bash
cd scripts
chmod +x run_all.sh
./run_all.sh
```

This will:

- Build BRIGHT at `_build/bin/bright`.
- Iterate over all `.csr` graphs in `data/`.
- Run each configuration multiple times, averaging execution time and color count.
- Append results to `results.csv` in the repository root.

#### 3. Run BRIGHT color-count-only experiments

```bash
cd scripts
chmod +x run_sga.sh
./run_sga.sh
```

This will:

- Build BRIGHT at `_build/bin/bright`.
- Iterate over all `.csr` graphs in `data/`.
- Run BRIGHT multiple times per graph and write averaged color counts to `results_bright.csv`.

---

### Datasets

For reproducible, research-grade experiments we rely on **externally hosted, curated datasets** rather than storing graphs directly in this repository.

- **DMACS / DMAC-style traces**: For cache-replacement and access-trace style workloads, you can use datasets derived from the *Detroit Metro Area Communities Study (DMACS)* or similar sources. An example DMACS dataset release is available at the University of Michigan Deep Blue archive: [`DMACS Wave 20`](https://deepblue.lib.umich.edu/data/concern/data_sets/02870w86w).
- **SNAP graphs**: For large-scale graph coloring benchmarks we recommend the **Stanford Large Network Dataset Collection (SNAP)**, which provides many real-world graphs (social, web, road, citation, etc.). See the SNAP collection at [`https://snap.stanford.edu/data/`](https://snap.stanford.edu/data/).

To run BRIGHT on these datasets:

1. Download suitable graphs/traces from DMACS/DMAC-style sources and/or SNAP.
2. Convert them into the expected `.egr` / `.csr` formats (you can customize `libBright/egr_to_csr.cu` or your own converters).
3. Place the converted files under `data/` (which is intentionally empty by default and can be git-ignored in your own fork).

---

### License

This code is released for research and educational use. If you plan to use it in a commercial setting or need a different license, please contact the authors.

# PETSc Direct Solvers Comparison

This project provides an experimental comparison of selected **direct linear solvers**
available in the **PETSc** library:

- SuperLU  
- MUMPS  
- PaStiX  

The goal is to compare:

- **Factorization time (setup time)**  
- **Solution time (solve time)**  
- Influence of **thread count**  
- Practical usability of direct solvers for **CFD matrices**  

---

## Project Structure

```
petsc_direct_solvers_comparison/
├── direct_solvers.c      # Main PETSc program
├── Makefile              # PETSc build system
├── mm2petsc.py           # MatrixMarket → PETSc binary converter
├── mats/                 # Input .mtx matrices (SuiteSparse)
├── petscmats/            # Converted .bin matrices
└── README.md
```

---

## Requirements

- Linux (tested on Ubuntu)
- PETSc with support for:
  - MPI
  - MUMPS
  - SuperLU
  - PaStiX
- Python 3 with:
  - `numpy`
  - `scipy`

---

## Build

Ensure PETSc environment variables are correctly set:

```bash
export PETSC_DIR=/path/to/petsc
export PETSC_ARCH=arch-linux-c-opt-direct
export PATH=$PETSC_DIR/$PETSC_ARCH/bin:$PATH
```

Then compile:

```bash
make direct_solvers
```

---

## Downloading Test Matrices

Example for **DK01R** from SuiteSparse:

```bash
mkdir -p mats && cd mats
wget -c https://sparse.tamu.edu/MM/Fluorem/DK01R.tar.gz
tar -xzf DK01R.tar.gz --strip-components=1
```

---

## Converting to PETSc Format

```bash
python3 mm2petsc.py mats/DK01R.mtx
```

This produces:

```
petscmats/DK01R.bin
```

---

## Running Solvers

### SuperLU (sequential)

```bash
./direct_solvers -f petscmats/DK01R.bin \
  -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type superlu
```

### MUMPS (MPI parallel)

```bash
mpiexec -n 2 ./direct_solvers -f petscmats/DK01R.bin -mat_type mpiaij \
  -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type mumps
```

### PaStiX (multithreaded)

```bash
export OMP_NUM_THREADS=6
mpiexec -n 1 ./direct_solvers -f petscmats/DK01R.bin -mat_type mpiaij \
  -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type pastix
```

---

## Performance Measurement

Measured quantities:

- **Setup time** – factorization (`KSPSetUp`)  
- **Solve time** – solution phase (`KSPSolve`)  

Each configuration is executed **multiple times**

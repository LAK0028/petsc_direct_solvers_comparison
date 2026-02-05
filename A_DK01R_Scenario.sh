#!/usr/bin/env bash
set -e

echo "=== PETSc direct solver benchmark ==="

export PETSC_DIR=/home/flack/petsc
export PETSC_ARCH=arch-linux-c-opt-direct
export PATH=$PETSC_DIR/$PETSC_ARCH/bin:$PATH

BIN="./direct_solvers -f petscmats/DK01R.bin"

OUT="results_direct_solvers_DK01R.txt"
rm -f "$OUT"

run_block () {
  TITLE="$1"
  CMD="$2"

  echo "" | tee -a "$OUT"
  echo "===== $TITLE =====" | tee -a "$OUT"

  for i in {1..5}; do
    echo "--- run $i ---" | tee -a "$OUT"
    eval "$CMD" 2>&1 | tee -a "$OUT"
  done
}

# SCENARIO A: 1 THREAD
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export PASTIX_NUM_THREADS=1
export STARPU_NCPU=1

run_block "SuperLU (1 thread)" \
"$BIN -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type superlu"

run_block "MUMPS (1 thread)" \
"mpiexec -n 1 $BIN -mat_type mpiaij -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type mumps"

run_block "PaStiX (1 thread)" \
"mpiexec -n 1 $BIN -mat_type mpiaij -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type pastix"

# SCENARIO B: 6 THREADS
export OMP_NUM_THREADS=6
export OPENBLAS_NUM_THREADS=6
export MKL_NUM_THREADS=6
export PASTIX_NUM_THREADS=6
export STARPU_NCPU=6

run_block "MUMPS (6 threads)" \
"mpiexec -n 1 $BIN -mat_type mpiaij -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type mumps"

run_block "PaStiX (6 threads)" \
"mpiexec -n 1 $BIN -mat_type mpiaij -ksp_type preonly -pc_type lu -pc_factor_mat_solver_type pastix"

echo ""
echo "=== DONE ==="
echo "Results saved to: $OUT"


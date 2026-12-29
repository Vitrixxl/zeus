/* The five kernels of SciMark 2 with a fixed amount of work (the original measures itself against a clock). */
#include <stdio.h>
#include <stdlib.h>
#include "FFT.h"
#include "LU.h"
#include "MonteCarlo.h"
#include "Random.h"
#include "SOR.h"
#include "SparseCompRow.h"
#include "array.h"

int main(int argc, char **argv) {
  int k = atoi(argv[1]), n = 500, nz = 5 * 20000;
  Random r = new_Random_seed(101010);
  double *x = RandomVector(2 << 14, r);
  for (int i = 0; i < k; i++) FFT_transform(2 << 14, x), FFT_inverse(2 << 14, x);
  double **g = RandomMatrix(n, n, r);
  SOR_execute(n, n, 1.25, g, 5 * k);
  double **a = RandomMatrix(n / 2, n / 2, r), **lu = new_Array2D_double(n / 2, n / 2);
  int *pivot = malloc(n * sizeof(int)), *row = malloc(20001 * sizeof(int)), *col = malloc(nz * sizeof(int));
  for (int i = 0; i < k / 4; i++) Array2D_double_copy(n / 2, n / 2, lu, a), LU_factor(n / 2, n / 2, lu, pivot);
  double *v = RandomVector(20000, r), *val = RandomVector(nz, r), *y = calloc(20000, sizeof(double));
  for (int i = 0; i <= 20000; i++) row[i] = 5 * i;
  for (int i = 0; i < nz; i++) col[i] = (int)((i / 5 + (long)(i % 5) * 3001) % 20000);
  SparseCompRow_matmult(20000, y, val, row, col, v, 10 * k);
  double s = MonteCarlo_integrate(100000 * k);
  for (int i = 0; i < 20000; i++) s += y[i];
  printf("%.9e %.9e %.9e %.9e\n", x[77], g[n / 2][n / 3], lu[n / 2 - 1][n / 2 - 1], s);
}

// Eigen: products, solvers, small fixed-size matrices. usage: eigen_bench size
#include "common.h"
#include <Eigen/Dense>
using namespace Eigen;

int main(int, char **argv) {
  int n = atoi(argv[1]);
  auto fill = [](double) { return (double)(rnd() % 2001) / 1000 - 1; };
  MatrixXd a = MatrixXd::Zero(n, n).unaryExpr(fill), b = MatrixXd::Zero(n, n).unaryExpr(fill);
  MatrixXf f = a.cast<float>();
  MatrixXd c = a * b;
  VectorXd x = b.col(0), y = a.partialPivLu().solve(x);
  MatrixXd spd = a.transpose() * a + n * MatrixXd::Identity(n, n);
  VectorXd z = spd.llt().solve(x);
  VectorXd q = (a.topRows(n / 2) * b).colwise().squaredNorm();
  Matrix4d m = Matrix4d::Identity();
  for (int i = 0; i < 200000; i++) {
    Matrix4d r;
    r << 1, 1e-6 * i, 0, 0, -1e-6 * i, 1, 0, 0, 0, 0, 1, 1e-7, 0, 0, 0, 1;
    m = (m * r).eval();
    if (m.norm() > 100) m /= m.norm();
  }
  printf("%.6e %.6e %.6e %.6e %.6e %.4e\n", c.sum(), (a * y - x).norm() < 1e-6 ? y.sum() : NAN, z.sum(), q.sum(), m.sum(), (double)(f * f).norm());
}

// The seven scenes of Bullet's BenchmarkDemo for a chosen number of steps (its own main always does 100). usage: bullet steps
#include "BenchmarkDemo.h"
#include "btBulletDynamicsCommon.h"
#include <stdio.h>
#include <stdlib.h>

extern bool gDisableDeactivation;

template <class Demo> static void run(const char *name, int steps) {
  Demo demo;
  demo.initPhysics();
  for (int i = 0; i < steps; i++) demo.clientMoveAndDisplay();
  printf("%s: %d steps\n", name, steps);
}
int main(int, char **argv) {
  int n = atoi(argv[1]);
  gDisableDeactivation = true;
  run<BenchmarkDemo1>("3000 fall", n);
  run<BenchmarkDemo2>("1000 stack", n);
  run<BenchmarkDemo3>("136 ragdolls", n);
  run<BenchmarkDemo4>("1000 convex", n);
  run<BenchmarkDemo5>("prim-trimesh", n);
  run<BenchmarkDemo6>("convex-trimesh", n);
  run<BenchmarkDemo7>("raytests", n);
}

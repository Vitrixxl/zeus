/* One scene of Box2D's own benchmark, on one thread. usage: box2d_bench scene steps */
#include "benchmarks.h"
#include "box2d/box2d.h"
#include "common.h"

int main(int argc, char **argv) {
  const char *s = argv[1];
  b2WorldDef def = b2DefaultWorldDef();
  def.workerCount = 1;
  b2WorldId w = b2CreateWorld(&def);
  if (!strcmp(s, "pyramid")) CreateLargePyramid(w);
  else if (!strcmp(s, "joints")) CreateJointGrid(w);
  else if (!strcmp(s, "tumbler")) CreateTumbler(w);
  else if (!strcmp(s, "smash")) CreateSmash(w);
  else return 1;
  for (int i = atoi(argv[2]); i--;) b2World_Step(w, 1.0f / 60, 4);
  b2Counters c = b2World_GetCounters(w);
  printf("bodies %d shapes %d contacts %d joints %d islands %d tree %d\n", c.bodyCount, c.shapeCount, c.contactCount, c.jointCount, c.islandCount, c.treeHeight);
  b2DestroyWorld(w);
}

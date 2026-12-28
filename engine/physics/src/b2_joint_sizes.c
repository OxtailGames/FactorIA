// The sizes of Box2D's two joint structs, for b2_image.cpp: joint.h includes solver.h, whose compound literals MSVC
// refuses in C++ (error C4576), so a C file reads it.
#include "joint.h"

int fa_b2_joint_size(void) { return (int)sizeof(b2Joint); }

int fa_b2_joint_sim_size(void) { return (int)sizeof(b2JointSim); }

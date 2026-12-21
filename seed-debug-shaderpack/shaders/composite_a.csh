#version 430 compatibility
#include "/seed.glsl"
// Tests 2^24 candidates for the high 32 bits each frame
layout(local_size_x = 256) in;
const ivec3 workGroups = ivec3(4096, 16, 1);

void main() {
    if (status != SEARCHING) return;
    uint hi = cursor << 24 | gl_GlobalInvocationID.y << 20 | gl_GlobalInvocationID.x;
    seedRandom(uvec2(num[0], hi));
    if (nextInt() != num[1] || nextInt() != num[2] || nextInt() != num[3]) return;
    // keep counting after a hit, a second one means we can't trust either imposter
    atomicAdd(hits, 1u);
    foundHi = hi;
}

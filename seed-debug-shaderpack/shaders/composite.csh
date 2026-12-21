#version 430 compatibility
#include "/seed.glsl"
layout(local_size_x = 1) in;
const ivec3 workGroups = ivec3(1, 1, 1);
uniform int frameCounter;
uniform float viewWidth;

bool readLine(out uint v[4]) {
    int slashes = 0, last = -1;
    uint value = 0u;
    bool negative = false;
    for (int x = 0; x < min(int(viewWidth), 4096); x++) {
        uint e = line[x];
        int code = e >> 5 == uint(frameCounter) ? int(e & 31u) : -1;
        bool sameGlyph = last >= 0 && code >> 1 == last >> 1 && (code & 1) >= (last & 1);
        last = code;
        if (code < 0 || sameGlyph) continue;
        int c = code >> 1;
        if (c == 11) {
            if (slashes > 4) return false;
            if (slashes > 0) v[slashes - 1] = negative ? 0u - value : value;
            slashes++;
            value = 0u;
            negative = false;
        } else if (slashes == 0) {
            return false;
        } else if (c == 10) {
            negative = true;
        } else {
            value = value * 10u + uint(c);
        }
    }
    return slashes == 5;
}

void main() {
    uint v[4];
    // New world or the input changes means ya RRRRRRRUN it back
    if (readLine(v) && (status == 0u || v[0] != num[0] || v[1] != num[1] || v[2] != num[2] || v[3] != num[3])) {
        num = v;
        cursor = 0u;
        hits = 0u;
        status = SEARCHING;
    } else if (status == SEARCHING && ++cursor == 256u) { // 256 chunks of 2^24 covers each high half of the seed
        status = hits == 1u ? FOUND : FAILED;
    }
}

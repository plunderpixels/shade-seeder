#version 430 compatibility
#include "/seed.glsl"
uniform sampler2D colortex0;
uniform float viewWidth, viewHeight;

// Debug overlay: four decoded numbers, then the search progress, the seed, or the match count if it failed
const int GLYPHS[11] = int[11](31599, 11415, 29671, 29647, 23497, 31183, 31215, 29257, 31727, 31695, 448);
const int PX = 4;

uvec2 div10(uvec2 v, out uint r) {
    uint q3 = (v.y >> 16) / 10u;
    r = (v.y >> 16) % 10u;
    uint t = r << 16 | v.y & 0xFFFFu;
    uint q2 = t / 10u;
    r = t % 10u;
    t = r << 16 | v.x >> 16;
    uint q1 = t / 10u;
    r = t % 10u;
    t = r << 16 | v.x & 0xFFFFu;
    r = t % 10u;
    return uvec2(q1 << 16 | t / 10u, q3 << 16 | q2);
}

// true if pixel p is lit when the signed 64-bit value v is written with its first digit at p = 0.
bool lit(uvec2 v, ivec2 p) {
    if (p.x < 0 || p.y < 0 || p.y >= 5 * PX) return false;
    bool negative = v.y >> 31 != 0u;
    if (negative) v = add64(~v, uvec2(1u, 0u));
    int digits[20];
    int n = 0;
    do {
        uint r;
        v = div10(v, r);
        digits[n++] = int(r);
    } while (v != uvec2(0u));
    int col = p.x / (4 * PX) - (negative ? 1 : 0);
    if (col >= n) return false;
    int glyph = col < 0 ? 10 : digits[n - 1 - col];
    ivec2 q = ivec2(p.x % (4 * PX), p.y) / PX;
    return q.x < 3 && (GLYPHS[glyph] >> ((4 - q.y) * 3 + 2 - q.x) & 1) != 0;
}

uvec2 signed64(uint v) {
    return uvec2(v, int(v) < 0 ? 0xFFFFFFFFu : 0u);
}

void main() {
    vec3 color = texelFetch(colortex0, ivec2(gl_FragCoord.xy), 0).rgb;
    ivec2 p = ivec2(gl_FragCoord.x, viewHeight - gl_FragCoord.y) - 16;
    for (int row = 0; row < 5 && status != 0u; row++) {
        uvec2 v = row < 4 ? signed64(num[row])
            : status == SEARCHING ? uvec2(cursor, 0u)
            : status == FOUND ? uvec2(num[0], foundHi)
            : uvec2(hits, 0u);
        if (lit(v, p - ivec2(0, row * 8 * PX))) color = row < 4 ? vec3(0.2, 1.0, 0.3) : status == FOUND ? vec3(0.3, 0.8, 1.0) : vec3(1.0, 0.9, 0.2);
    }
    gl_FragColor = vec4(color, 1.0);
}

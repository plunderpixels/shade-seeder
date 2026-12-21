layout(std430, binding = 0) buffer seedState {
    uint line[4096];
    uint num[4];
    uint cursor;
    uint hits;
    uint foundHi;
    uint status;
};

const uint SEARCHING = 1u;
const uint FOUND = 2u;
const uint FAILED = 3u;

const uvec2 SILVER = uvec2(0xF3BCC909u, 0x6A09E667u);
const uvec2 GOLDEN = uvec2(0x7F4A7C15u, 0x9E3779B9u);

uvec2 add64(uvec2 a, uvec2 b) {
    uint lo = a.x + b.x;
    return uvec2(lo, a.y + b.y + (lo < a.x ? 1u : 0u));
}

uvec2 mul64(uvec2 a, uvec2 b) {
    uint hi, lo;
    umulExtended(a.x, b.x, hi, lo);
    return uvec2(lo, hi + a.x * b.y + a.y * b.x);
}

uvec2 shr64(uvec2 a, int n) {
    return n >= 32 ? uvec2(a.y >> (n - 32), 0u) : uvec2((a.x >> n) | (a.y << (32 - n)), a.y >> n);
}

uvec2 shl64(uvec2 a, int n) {
    return n >= 32 ? uvec2(0u, a.x << (n - 32)) : uvec2(a.x << n, (a.y << n) | (a.x >> (32 - n)));
}

uvec2 rotl64(uvec2 a, int n) {
    return shl64(a, n) | shr64(a, 64 - n);
}

uvec2 mix13(uvec2 z) {
    z = mul64(z ^ shr64(z, 30), uvec2(0x1CE4E5B9u, 0xBF58476Du));
    z = mul64(z ^ shr64(z, 27), uvec2(0x133111EBu, 0x94D049BBu));
    return z ^ shr64(z, 31);
}

/* Minecraft's Xoroshiro128++ seed mixing, done with uvec2 (x = low, y = high) since we can't
   count on 64-bit ints in GLSL. Has to match XoroshiroRandomSource perfectly. */
uvec2 s0, s1;

void seedRandom(uvec2 seed) {
    s0 = mix13(seed ^ SILVER);
    s1 = mix13(add64(seed ^ SILVER, GOLDEN));
}

// Lemire's method. Done as vanilla does
uint nextInt() {
    uint hi, lo;
    do {
        uvec2 r = add64(rotl64(add64(s0, s1), 17), s0);
        uvec2 t = s1 ^ s0;
        s0 = rotl64(s0, 49) ^ t ^ shl64(t, 21);
        s1 = rotl64(t, 28);
        umulExtended(r.x, 2147483647u, hi, lo);
    } while (lo < 2u);
    return hi;
}

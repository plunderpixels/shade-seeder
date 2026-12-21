#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:oit.glsl>

uniform sampler2D Sampler0;
uniform sampler2D DepthBoundsSampler;

layout(location = 0) in vec2 texCoord;

layout(location = 0) out vec4 fragColor;

int seedCode(ivec2 p) {
    vec4 v = texelFetch(Sampler0, p, 0);
    if (v.a < 1.25) return -1;
    ivec3 k = ivec3(v.rgb / 1.5);
    return k.r + 3 * k.g + 9 * k.b;
}

bool readSeed(out uint v[4]) {
    ivec2 size = textureSize(Sampler0, 0);
    int y = 0;
    while (y < size.y && seedCode(ivec2(size.x / 2, y)) < 0) y++;
    int slashes = 0, last = -1;
    uint value = 0u;
    bool negative = false;
    for (int x = 0; x < size.x; x++) {
        int code = seedCode(ivec2(x, y + 1));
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
    ivec2 pixelCoords = ivec2(gl_FragCoord.xy);
    vec4 accumulatedColor = texelFetch(Sampler0, pixelCoords, 0);
    // take the marker back out so what's behind the display comes out unchanged
    if (accumulatedColor.a >= 1.25) accumulatedColor -= vec4(floor(accumulatedColor.rgb / 1.5) * 1.5, 1.5);

    // Readout, top left: the four numbers as 32 cells each, white = 1, lowest bit first.
    ivec2 cell = ivec2(pixelCoords.x, textureSize(Sampler0, 0).y - 1 - pixelCoords.y) / 8;
    if (cell.x < 32 && cell.y < 4) {
        uint v[4];
        fragColor = readSeed(v) ? vec4(vec3(v[cell.y] >> cell.x & 1u), 1.0) : vec4(1.0, 0.0, 0.0, 1.0);
        gl_FragDepth = 0.0;
        return;
    }

    float sampledTransmittance = sampleTransmittance(pixelCoords, 100000.0f, 1.0);
    float coverage = 1.0 - (sampledTransmittance < OIT_FULLY_OPAQUE_TOTAL_TRANSMITTANCE ? 0.0 : sampledTransmittance);

    // Additive surfaces contribute colour but no coverage, so they only show up in rgb.
    // Discard pixels that have neither coverage nor additive light.
    if (coverage < 0.00001 && dot(accumulatedColor.rgb, vec3(1.0)) < 0.00001) {
        discard;
    }

    // Additive-only pixels have accumulatedColor.a ~ 0 (no coverage), so we skip the renormalization and let their
    // premultiplied light pass through untouched.
    float normalization = accumulatedColor.a > 0.00001 ? coverage / accumulatedColor.a : 1.0;
    fragColor = vec4(accumulatedColor.rgb * normalization, coverage);

    float closestBoundDeviceDepth = texelFetch(DepthBoundsSampler, pixelCoords, 0).b;
    gl_FragDepth = closestBoundDeviceDepth;
}

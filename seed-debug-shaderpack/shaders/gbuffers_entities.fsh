#version 430 compatibility
#include "/seed.glsl"
uniform sampler2D gtexture;
uniform int frameCounter;
varying vec2 texcoord;
varying vec4 glcolor;

void main() {
    vec4 raw = texture2D(gtexture, texcoord);
    ivec4 t = ivec4(raw * 255.0 + 0.5);
    // seed glyph texels are (character, column, magic). Recorded but never drawn.
    if (t.b == 173 && t.a == 8 && t.r < 12 && t.g < 8) {
        // One entry per screen column,frame, character, and which half of the glyph.
        int x = int(gl_FragCoord.x);
        if (x < 4096) line[x] = uint(frameCounter) << 5 | uint(t.r * 2 + t.g / 4);
        discard;
    }
    vec4 c = raw * glcolor;
    if (c.a < 0.1) discard;
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = c;
}

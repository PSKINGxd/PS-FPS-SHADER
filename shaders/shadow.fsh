#version 330 compatibility

uniform sampler2D gtexture;

in vec2 texcoord;
in vec4 glcolor;

/*
 * Shadow settings.
 * These are intentionally conservative for Intel UHD-class GPUs.
 */
const int shadowMapResolution = 2048; // [512 1024 2048 4096] Shadow map texture resolution
const float shadowDistance = 80.0; // [48.0 56.0 64.0 72.0 80.0 88.0 96.0 104.0 112.0 120.0 128.0] Shadow distance in blocks
const float shadowDistanceRenderMul = 1.25;

const bool shadowtex0Nearest = true;
const bool shadowtex1Nearest = true;
const bool shadowcolor0Nearest = true;

layout(location = 0) out vec4 color;

void main() {
    color = texture(gtexture, texcoord) * glcolor;

    /* Keep alpha-cutout geometry (leaves, grass, etc.) in the shadow map. */
    if (color.a < 0.1) {
        discard;
    }
}

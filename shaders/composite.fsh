#version 330 compatibility

uniform sampler2D colortex0;
uniform sampler2D depthtex0;
uniform sampler2D shadowtex0;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

in vec2 texcoord;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

const int shadowMapResolution = 2048; // [512 1024 2048 4096] Shadow map texture resolution
const float SHADOW_BIAS = 0.0012000;
const float SHADOW_STRENGTH = 0.58;

// Iris feature: render entity shadows in a tighter region of the
// shadow map so player/mob silhouettes get more useful resolution.
const float entityShadowDistanceMul = 0.125;

vec3 projectAndDivide(mat4 projectionMatrix, vec3 position) {
    vec4 homPos = projectionMatrix * vec4(position, 1.0);
    return homPos.xyz / homPos.w;
}

float sampleShadow(vec3 shadowScreenPos) {
    // Outside the valid shadow frustum must be fully lit. The narrow
    // fade band below makes that transition continuous instead of
    // producing a hard, straight strip at the shadow-map boundary.
    if (shadowScreenPos.x < 0.0 || shadowScreenPos.x > 1.0 ||
        shadowScreenPos.y < 0.0 || shadowScreenPos.y > 1.0 ||
        shadowScreenPos.z < 0.0 || shadowScreenPos.z > 1.0) {
        return 1.0;
    }

    // Exact texel sampling avoids hardware bilinear filtering.
    ivec2 texel = ivec2(
        floor(shadowScreenPos.xy * float(shadowMapResolution))
    );

    texel.x = clamp(texel.x, 0, shadowMapResolution - 1);
    texel.y = clamp(texel.y, 0, shadowMapResolution - 1);

    float rawShadow = step(
        shadowScreenPos.z,
        texelFetch(shadowtex0, texel, 0).r
    );

    // Fade over the last ~8 shadow texels at XY and the near/far Z
    // planes. This softens only the projection boundary, not all edges.
    float edgeDistance = min(
        min(min(shadowScreenPos.x, 1.0 - shadowScreenPos.x),
            min(shadowScreenPos.y, 1.0 - shadowScreenPos.y)),
        min(shadowScreenPos.z, 1.0 - shadowScreenPos.z)
    );
    float edgeFade = smoothstep(0.0, 8.0 / float(shadowMapResolution), edgeDistance);

    return mix(1.0, rawShadow, edgeFade);
}

float getShadow(vec4 shadowClipPos) {
    shadowClipPos.z -= SHADOW_BIAS;

    vec3 shadowNDC = shadowClipPos.xyz / shadowClipPos.w;
    vec3 shadowScreen = shadowNDC * 0.5 + 0.5;

    // One exact depth sample: avoids four almost-identical texelFetch calls.
    // This is sharper and cheaper than the former tiny 2x2 PCF kernel.
    return sampleShadow(shadowScreen);
}

void main() {
    color = texture(colortex0, texcoord);

    float depth = texture(depthtex0, texcoord).r;

    if (depth >= 0.999999) {
        return;
    }

    vec3 ndcPos = vec3(texcoord, depth) * 2.0 - 1.0;
    vec3 viewPos = projectAndDivide(gbufferProjectionInverse, ndcPos);

    vec3 playerPos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
    vec3 shadowViewPos = (shadowModelView * vec4(playerPos, 1.0)).xyz;
    vec4 shadowClipPos = shadowProjection * vec4(shadowViewPos, 1.0);

    float shadow = getShadow(shadowClipPos);

    // Do not re-light the scene here. Only attenuate the existing
    // Minecraft/Iris result where the sun/moon is blocked.
    float shadowMask = mix(1.0, shadow, SHADOW_STRENGTH);
    color.rgb *= shadowMask;
}

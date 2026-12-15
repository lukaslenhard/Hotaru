#version 300 es
#define ALLOW_INCLUDES
#extension GL_ARB_shading_language_include : enable

// Hotaru liquid glass: replaces Hyprland's acrylic blur finish (blur variant 8).
// Hyprland loads this from ~/.config/hypr/shaders/ instead of its built-in copy;
// `hyprctl reloadshaders` applies edits live. Delete the file to get acrylic back.
//
// Unlike acrylic, the rim bends the backdrop *inward* (a convex lens shows what lies
// further inside, magnified), so it never pulls in the dark shadow outside the window,
// and the light on the rim takes the colour of what's behind it instead of grey.
// Settings (decoration:blur:acrylic:*): refraction = how far the lens bends (px),
// bulb = rim width (px), clarity = 0 frosted .. 1 clear, aberration = colour fringe,
// tint = colour wash (only a third of its alpha is used).

precision highp float;

// Seam where glass touches the screen edge: 0.0 off, 1.0 on
// (Hotaru Settings > Windows > Glass edges rewrites this line)
const float SCREEN_EDGE_SEAM = 0.0;

in vec2 v_texcoord;
uniform sampler2D tex;
uniform sampler2D sharpTex;

uniform int acrylicEnabled;
uniform vec4 acrylicExtent;
uniform float acrylicRadius;
uniform float acrylicRoundingPower;
uniform float acrylicRefraction;
uniform float acrylicBulb;
uniform float acrylicClarity;
uniform float acrylicAberration;
uniform vec4 acrylicTint;
uniform float acrylicStrength;
uniform int acrylicTransferFunction;
uniform float acrylicLuminanceScale;
uniform float noise;
uniform float brightness;

#include "defines.h"
#if USE_CM
uniform int sourceTF;
uniform int targetTF;
#include "CM.glsl"
#endif

#include "cm_helpers.glsl"
#include "blurFinish.glsl"

layout(location = 0) out vec4 fragColor;

float acrylicLength(vec2 value, float power) {
    value = abs(value);
    return pow(pow(value.x, power) + pow(value.y, power), 1.0 / power);
}

float roundedBoxSDF(vec2 position, vec2 halfSize, float radius, float power) {
    radius = clamp(radius, 0.0, min(halfSize.x, halfSize.y));
    vec2 offset = abs(position) - (halfSize - vec2(radius));
    vec2 outside = max(offset, vec2(0.0));
    float cornerDistance = (outside.x > 0.0 || outside.y > 0.0) ? acrylicLength(outside, power) : 0.0;
    return cornerDistance + min(max(offset.x, offset.y), 0.0) - radius;
}

float smootherstep(float edge0, float edge1, float value) {
    float progress = clamp((value - edge0) / max(edge1 - edge0, 0.0001), 0.0, 1.0);
    return progress * progress * progress * (progress * (progress * 6.0 - 15.0) + 10.0);
}

float nestedRoundedBoxSDF(vec2 position, vec2 halfSize, float radius, float power, float inset) {
    vec2 nestedHalfSize = max(halfSize - vec2(inset), vec2(0.001));
    float nestedRadius = clamp(radius, 0.0, min(nestedHalfSize.x, nestedHalfSize.y));
    return roundedBoxSDF(position, nestedHalfSize, nestedRadius, power);
}

float roundedProfileDepth(vec2 position, vec2 halfSize, float radius, float power, float width, float boundarySdf) {
    if (boundarySdf >= 0.0)
        return 0.0;

    if (nestedRoundedBoxSDF(position, halfSize, radius, power, width) <= 0.0)
        return width;

    float lower = 0.0;
    float upper = width;
    for (int i = 0; i < 8; ++i) {
        float middle = (lower + upper) * 0.5;
        if (nestedRoundedBoxSDF(position, halfSize, radius, power, middle) <= 0.0)
            lower = middle;
        else
            upper = middle;
    }

    return (lower + upper) * 0.5;
}

vec2 roundedProfileNormal(vec2 position, vec2 halfSize, float radius, float power, float inset) {
    vec2 nestedHalfSize = max(halfSize - vec2(inset), vec2(0.001));
    float nestedRadius = clamp(radius, 0.0, min(nestedHalfSize.x, nestedHalfSize.y));
    vec2 corner = max(abs(position) - (nestedHalfSize - vec2(nestedRadius)), vec2(0.0));
    vec2 gradient;

    if (corner.x > 0.0001 || corner.y > 0.0001) {
        if (power <= 1.0001)
            gradient = vec2(corner.x > 0.0001 ? 1.0 : 0.0, corner.y > 0.0001 ? 1.0 : 0.0);
        else
            gradient = pow(corner, vec2(power - 1.0));
    } else {
        vec2 edgeDistance = nestedHalfSize - abs(position);
        gradient = edgeDistance.x < edgeDistance.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
    }

    gradient *= sign(position);
    return gradient / max(length(gradient), 0.0001);
}

float availableTextureTravel(vec2 origin, vec2 direction, vec2 minimumUV, vec2 maximumUV) {
    float travel = 1e10;

    if (direction.x > 0.000001)
        travel = min(travel, (maximumUV.x - origin.x) / direction.x);
    else if (direction.x < -0.000001)
        travel = min(travel, (minimumUV.x - origin.x) / direction.x);

    if (direction.y > 0.000001)
        travel = min(travel, (maximumUV.y - origin.y) / direction.y);
    else if (direction.y < -0.000001)
        travel = min(travel, (minimumUV.y - origin.y) / direction.y);

    return max(travel, 0.0);
}

vec3 liquidSample(sampler2D source, vec2 uv) {
    vec4 c = texture(source, uv);
    return toLinearRGB(c.rgb / max(c.a, 0.001), acrylicTransferFunction);
}

// three taps with colour fringing: red bends a little further than blue
vec3 liquidFringed(sampler2D source, vec2 uv, vec2 shift, float fringe, vec2 lo, vec2 hi) {
    return vec3(liquidSample(source, clamp(uv + shift * (1.0 + fringe), lo, hi)).r,
                liquidSample(source, clamp(uv + shift, lo, hi)).g,
                liquidSample(source, clamp(uv + shift * (1.0 - fringe), lo, hi)).b);
}

vec4 applyAcrylic(vec4 blurred) {
    float effect = clamp(acrylicStrength, 0.0, 1.0);
    if (effect <= 0.0)
        return blurred;

    // glass that runs off the screen has no edge there: unless SCREEN_EDGE_SEAM is on,
    // a side flush with the screen edge (a full-width bar, a panel) gets no rim, lens
    // or rounding, only the sides facing into the screen do. The rim width still
    // comes from the real box.
    float minimumHalfSize = min(acrylicExtent.z, acrylicExtent.w) * 0.5;
    vec2 screen = vec2(textureSize(tex, 0));
    vec2 boxMin = acrylicExtent.xy;
    vec2 boxMax = acrylicExtent.xy + acrylicExtent.zw;
    const float OFFSCREEN = 16384.0;
    if (SCREEN_EDGE_SEAM < 0.5) {
        boxMin = mix(boxMin, boxMin - OFFSCREEN, lessThanEqual(boxMin, vec2(0.5)));
        boxMax = mix(boxMax, boxMax + OFFSCREEN, greaterThanEqual(boxMax, screen - 0.5));
    }
    vec2 halfSize = (boxMax - boxMin) * 0.5;
    vec2 center = boxMin + halfSize;
    vec2 position = gl_FragCoord.xy - center;
    float power = clamp(acrylicRoundingPower, 1.0, 10.0);
    float boundaryRadius = clamp(acrylicRadius, 0.0, minimumHalfSize);
    float rimWidth = clamp(acrylicBulb, 1.0, max(minimumHalfSize * 0.8, 1.0));
    float boundarySdf = roundedBoxSDF(position, halfSize, boundaryRadius, power);
    float antialias = max(fwidth(boundarySdf), 0.75);
    float shape = 1.0 - smoothstep(-antialias, antialias, boundarySdf);
    vec2 texcoordDx = dFdx(v_texcoord);
    vec2 texcoordDy = dFdy(v_texcoord);
    if (shape <= 0.0)
        return blurred;

    float depth = roundedProfileDepth(position, halfSize, boundaryRadius, power, rimWidth, boundarySdf);
    float progress = clamp(depth / rimWidth, 0.0, 1.0);          // 0 at the rim, 1 where the flat glass starts
    vec2 outward = roundedProfileNormal(position, halfSize, boundaryRadius, power, depth);

    // the lens: strongest at the rim, fading out where the glass turns flat
    float lens = (1.0 - progress) * (1.0 - progress);
    vec2 shiftPixels = -outward * max(acrylicRefraction, 0.0) * lens * effect;
    vec2 shift = shiftPixels.x * texcoordDx + shiftPixels.y * texcoordDy;
    vec2 lo = 0.5 / vec2(textureSize(tex, 0));
    vec2 hi = vec2(1.0) - lo;
    float fringe = clamp(acrylicAberration, 0.0, 0.25) * 2.0 * lens;

    vec3 soft = liquidFringed(tex, v_texcoord, shift, fringe, lo, hi);
    vec3 sharp = liquidFringed(sharpTex, v_texcoord, shift, fringe, lo, hi);
    vec3 glass = mix(soft, sharp, clamp(acrylicClarity, 0.0, 1.0) * effect);

    // glass over a backdrop reads a little richer and brighter, never greyer
    float luma = dot(glass, vec3(0.2126, 0.7152, 0.0722));
    glass = max(mix(vec3(luma), glass, 1.0 + 0.2 * effect) * (1.0 + 0.05 * effect), vec3(0.0));
    glass = mix(glass, acrylicTint.rgb, clamp(acrylicTint.a, 0.0, 1.0) * 0.33 * effect);

    // light: a hairline rim lit from the top left (fainter on the far side) and a soft
    // sheen just inside it, both in the backdrop's own colour
    // gl_FragCoord y runs down in Hyprland's framebuffer, so "up" is -y here
    // (with +y the light sat on the bottom-left edges and washed them grey)
    const vec2 LIGHT_DIRECTION = vec2(-0.451219, -0.892413);
    float facing = dot(outward, LIGHT_DIRECTION);
    float rim = 1.0 - smoothstep(0.0, 1.6, depth);
    float sheen = smoothstep(1.0, 3.0, depth) * (1.0 - smoothstep(3.0, max(rimWidth * 0.45, 4.0), depth));
    float peak = max(max(glass.r, glass.g), max(glass.b, 0.02));
    vec3 hue = glass / peak;
    vec3 lightColour = mix(vec3(1.0), hue, 0.45) * acrylicLuminanceScale;
    float light = rim * (0.28 + 0.6 * max(facing, 0.0) + 0.22 * max(-facing, 0.0));
    glass += lightColour * light * effect;
    // the sheen brightens the backdrop instead of adding light: added light turned
    // into a flat grey band up to ~30px wide wherever the glass sat over dark colours
    glass *= 1.0 + sheen * 0.35 * max(facing, 0.0) * effect;

    float alpha = blurred.a;
    vec4 liquid = fromLinear(vec4(glass * alpha, alpha), acrylicTransferFunction);
    return mix(blurred, liquid, shape);
}

void main() {
    vec4 color = texture(tex, v_texcoord);
    if (acrylicEnabled != 0)
        color = applyAcrylic(color);

    fragColor = blurFinish(color, v_texcoord, noise, brightness
#if USE_CM
                           ,
                           sourceTF, targetTF, convertMatrix, srcTFRange, dstTFRange
#endif
    );
}

#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:fog.glsl>
#include <minecraft:dynamictransforms.glsl>
#include <minecraft:oit.glsl>

#include <minecraft:globals.glsl>
#include <minecraft:eg_custom_outline_creator/config.glsl>
#include <minecraft:eg_custom_outline_creator/util.glsl>
#define EG_OUTLINES__VARYING_LOCATION_0 3
#define EG_OUTLINES__VARYING_LOCATION_1 4
#define EG_OUTLINES__VARYING_LOCATION_2 5
#define EG_OUTLINES__VARYING_LOCATION_3 6
#define EG_OUTLINES__VARYING_LOCATION_4 7
#define EG_OUTLINES__VARYING_LOCATION_5 8
#include <minecraft:eg_custom_outline_creator/lines_fsh.glsl>

layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
layout(location = 2) in vec4 vertexColor;

#ifndef OIT_ALPHA_ONLY
layout(location = 0) out vec4 fragColor;
#endif

vec4 calculateFinalColor(vec4 color) {
    #ifdef OIT_ACCUMULATE
    color = sampleColorForAccumulation(color);
    vec4 fogColor = vec4(FogColor.rgb * color.a, FogColor.a);
    #else
    vec4 fogColor = FogColor;
    #endif
    return apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, fogColor);
}

void main() {
    vec4 color = main_modifyLineColour(vertexColor, GameTime) * ColorModulator;
    #ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(gl_FragCoord.z, color.a);
    #else
    fragColor = calculateFinalColor(color);
    #endif
}

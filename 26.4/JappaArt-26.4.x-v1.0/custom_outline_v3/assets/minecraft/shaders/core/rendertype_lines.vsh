#version 460
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:fog.glsl>
#include <minecraft:globals.glsl>
#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>

#include <minecraft:eg_custom_outline_creator/config.glsl>
#include <minecraft:eg_custom_outline_creator/util.glsl>
#define EG_OUTLINES__REVERSE_Z
#define EG_OUTLINES__VULKAN_TARGETTED
#define EG_OUTLINES__VARYING_LOCATION_0 3
#define EG_OUTLINES__VARYING_LOCATION_1 4
#define EG_OUTLINES__VARYING_LOCATION_2 5
#define EG_OUTLINES__VARYING_LOCATION_3 6
#define EG_OUTLINES__VARYING_LOCATION_4 7
#define EG_OUTLINES__VARYING_LOCATION_5 8
#include <minecraft:eg_custom_outline_creator/lines_vsh.glsl>

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec3 Normal;
layout(location = 3) in float LineWidth;

layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
layout(location = 2) out vec4 vertexColor;

const float VIEW_SHRINK = 1.0 - (1.0 / 256.0);
const mat4 VIEW_SCALE = mat4(
    VIEW_SHRINK, 0.0, 0.0, 0.0,
    0.0, VIEW_SHRINK, 0.0, 0.0,
    0.0, 0.0, VIEW_SHRINK, 0.0,
    0.0, 0.0, 0.0, 1.0
);

vec2[] CORNERS = vec2[](
    vec2(0, 1),
    vec2(0, 0),
    vec2(1, 0),
    vec2(1, 1)
);

void main() {
    vec4 linePosStart = ProjMat * VIEW_SCALE * ModelViewMat * vec4(Position, 1.0);
    vec4 linePosEnd = ProjMat * VIEW_SCALE * ModelViewMat * vec4(Position + Normal, 1.0);

    vec3 ndc1 = linePosStart.xyz / linePosStart.w;
    vec3 ndc2 = linePosEnd.xyz / linePosEnd.w;

    vec2 lineScreenDirection = normalize((ndc2.xy - ndc1.xy) * ScreenSize);
    vec2 lineOffset = vec2(-lineScreenDirection.y, lineScreenDirection.x) * main_modifyLineWidth(LineWidth, Color, Position, GameTime) / ScreenSize;

    if (lineOffset.x < 0.0) {
        lineOffset *= -1.0;
    }

    if (gl_VertexIndex % 2 == 0) {
        gl_Position = main_setVertexPosVarying(vec4((ndc1 + vec3(lineOffset, 0.0)) * linePosStart.w, linePosStart.w));
    } else {
        gl_Position = main_setVertexPosVarying(vec4((ndc1 - vec3(lineOffset, 0.0)) * linePosStart.w, linePosStart.w));
    }

    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    // vertexColor = vec4(CORNERS[(gl_VertexIndex - gl_BaseVertex) % 4], 0, 1);
    vertexColor = Color;
}

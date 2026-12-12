#if defined(EG_OUTLINES__VARYING_LOCATION_0)
layout(location = EG_OUTLINES__VARYING_LOCATION_0)
#endif
flat in int eg_outlines_lineType;

#if defined(EG_OUTLINES__VARYING_LOCATION_1)
layout(location = EG_OUTLINES__VARYING_LOCATION_1)
#endif
in float eg_outlines_lineGradient;

#if defined(EG_OUTLINES__VARYING_LOCATION_2)
layout(location = EG_OUTLINES__VARYING_LOCATION_2)
#endif
in vec3 eg_outlines_vertexPos;


#if defined(EG_OUTLINES__VARYING_LOCATION_3)
layout(location = EG_OUTLINES__VARYING_LOCATION_3)
#endif
in vec4 eg_outlines_pos1;

#if defined(EG_OUTLINES__VARYING_LOCATION_4)
layout(location = EG_OUTLINES__VARYING_LOCATION_4)
#endif
in vec4 eg_outlines_pos2;

#if defined(EG_OUTLINES__VARYING_LOCATION_5)
layout(location = EG_OUTLINES__VARYING_LOCATION_5)
#endif
in vec4 eg_outlines_pos3;


float _gradientMix(bool animAlongLines, float lineGradient, float lineLength, float fragDistance) {
    return animAlongLines ? lineGradient * lineLength : fragDistance / 2.0;
}

float _gradientAnimation(float time, bool animAlongLines, float gradientMix, bool animWithDistance, float animSpeed, int animDirection, float colourPeriod) {
    float animMix = animAlongLines ? gradientMix : gradientMix * int(animWithDistance);
    return fract((animMix + time * animSpeed * animDirection) / colourPeriod);
}

float _figureOutLineLength() {
    vec3 pos1 = eg_outlines_pos1.xyz / eg_outlines_pos1.w;
    vec3 pos2 = eg_outlines_pos2.xyz / eg_outlines_pos2.w;
    vec3 pos3 = eg_outlines_pos3.xyz / eg_outlines_pos3.w;
    vec3 topleft     = min(pos1.xyz, min(pos2.xyz, pos3.xyz));
    vec3 bottomright = max(pos1.xyz, max(pos2.xyz, pos3.xyz));
    vec3 size = bottomright - topleft;

    return max(size.x, max(size.y, size.z));
}

vec4 main_modifyLineColour(vec4 colourAttribute, float gameTime) {
    if(eg_outlines_lineType == EG_OUTLINES_LINE_TYPE__NONE) return colourAttribute;

    float lineLength = _figureOutLineLength();
    float fragDistance = length(eg_outlines_vertexPos);

    vec4 gradient = colourAttribute;
    float gradientMix = 0.0;
    float gradientAnimation = 0.0;

    switch (eg_outlines_lineType) {
        case EG_OUTLINES_LINE_TYPE__NORMAL:
            gradientMix = _gradientMix(
                block_ANIMATE_ALONG_LINES, 
                eg_outlines_lineGradient, 
                lineLength, 
                fragDistance
            );
            gradientAnimation = _gradientAnimation(
                gameTime, 
                block_ANIMATE_ALONG_LINES, 
                gradientMix, 
                block_ANIMATE_WITH_DISTANCE, 
                block_ANIM_SPEED, 
                block_ANIM_DIRECTION, 
                float(block_COLOUR_PERIOD)
            );
            gradient = drawGradient_block(gradientAnimation, block_SMOOTHNESS);
            break;
        case EG_OUTLINES_LINE_TYPE__HC_INNER:
            gradientMix = _gradientMix(
                hc_block_ANIMATE_ALONG_LINES, 
                eg_outlines_lineGradient, 
                lineLength, 
                fragDistance
            );
            gradientAnimation = _gradientAnimation(
                gameTime, 
                hc_block_ANIMATE_ALONG_LINES, 
                gradientMix, 
                hc_block_ANIMATE_WITH_DISTANCE, 
                hc_block_ANIM_SPEED, 
                hc_block_ANIM_DIRECTION, 
                float(hc_block_COLOUR_PERIOD)
            );
            gradient = drawGradient_hc_block(gradientAnimation, hc_block_SMOOTHNESS);
            break;
        case EG_OUTLINES_LINE_TYPE__HC_OUTER:
            gradientMix = _gradientMix(
                hc_block_outer_ANIMATE_ALONG_LINES, 
                eg_outlines_lineGradient, 
                lineLength, 
                fragDistance
            );
            gradientAnimation = _gradientAnimation(
                gameTime, 
                hc_block_outer_ANIMATE_ALONG_LINES, 
                gradientMix, 
                hc_block_outer_ANIMATE_WITH_DISTANCE, 
                hc_block_outer_ANIM_SPEED, 
                hc_block_outer_ANIM_DIRECTION, 
                float(hc_block_outer_COLOUR_PERIOD)
            );
            gradient = drawGradient_hc_block_outer(gradientAnimation, hc_block_outer_SMOOTHNESS);
            break;
        case EG_OUTLINES_LINE_TYPE__ENTITY_HITBOX:
            gradientMix = _gradientMix(
                hitbox_ANIMATE_ALONG_LINES, 
                eg_outlines_lineGradient, 
                lineLength, 
                fragDistance
            );
            gradientAnimation = _gradientAnimation(
                gameTime, 
                hitbox_ANIMATE_ALONG_LINES, 
                gradientMix, 
                hitbox_ANIMATE_WITH_DISTANCE, 
                hitbox_ANIM_SPEED, 
                hitbox_ANIM_DIRECTION, 
                float(hitbox_COLOUR_PERIOD)
            );
            gradient = drawGradient_hitbox(gradientAnimation, hitbox_SMOOTHNESS);
            break;
    }

    return gradient;
}
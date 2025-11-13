#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / uSize.xy;
    float d = distance(uv, vec2(0.5));
    fragColor = vec4(d, 0.0, 0.0, 1.0);
}

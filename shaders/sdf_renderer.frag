#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform sampler2D iChannel0;

out vec4 fragColor;

void main() {
    vec2 uv = FlutterFragCoord().xy / uSize.xy;
    float d = texture(iChannel0, uv).r;
    if (d < 0.2) {
        fragColor = vec4(1.0, 0.0, 0.0, 1.0);
    } else {
        fragColor = vec4(0.0, 0.0, 1.0, 1.0);
    }
}

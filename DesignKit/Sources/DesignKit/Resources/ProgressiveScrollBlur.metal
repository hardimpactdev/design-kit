#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Blur the SwiftUI content, not the native scroll host. Positions are translated
// into the viewport so the blur stays at the edge while content scrolls below it.
[[ stitchable ]] half4 progressiveScrollBlur(
    float2 position, SwiftUI::Layer layer, float4 bounds, float2 origin, float2 viewport,
    float topActive, float bottomActive, float2 axis
) {
    float y = position.y + origin.y;
    // The scroll coordinate space already excludes the safe-area bars.
    float top = topActive * (1.0 - smoothstep(0.0, 48.0, y));
    float bottom = bottomActive * (1.0 - smoothstep(0.0, 43.0, viewport.y - y));
    float edge = max(top, bottom);
    // Ease the blur in more slowly than the fade: adjacent text lines should
    // lose contrast before they become strongly blurred.
    float radius = 18.0 * edge * edge;
    // Fade premultiplied RGBA only after both blur passes. Fading before the
    // vertical pass would sample faded neighbours and spread alpha into the edge.
    half opacity = axis.y > 0.0 ? half(1.0 - edge) : half(1.0);
    if (radius < 0.01) return layer.sample(position) * opacity;
    half4 color = half4(0);
    float weightSum = 0;
    for (int tap = -24; tap <= 24; ++tap) {
        float normalized = float(tap) / 24.0;
        float weight = exp(-4.5 * normalized * normalized);
        float2 samplePosition = clamp(position + axis * normalized * radius,
                                      bounds.xy + 0.5, bounds.xy + bounds.zw - 0.5);
        color += layer.sample(samplePosition) * half(weight);
        weightSum += weight;
    }
    return color / half(weightSum) * opacity;
}

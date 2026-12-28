#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

static inline float sdRoundBox(float2 p, float2 b, float r) {
    float2 q = abs(p) - b + float2(r);
    return min(max(q.x, q.y), 0.0f) + length(max(q, 0.0f)) - r;
}

static inline float smin(float a, float b, float k) {
    if (k <= 0.001f) return min(a, b);
    float h = clamp(0.5f + 0.5f * (b - a) / k, 0.0f, 1.0f);
    return mix(b, a, h) - k * h * (1.0f - h);
}

static inline float evalSandboxSDF(
    float2 p,
    float4 drop1,   // cx, cy, radius, unused
    float4 drop2,   // cx, cy, radius, unused
    float4 pill,    // cx, cy, halfW, halfH
    float blendK
) {
    float d1 = length(p - drop1.xy) - drop1.z;
    float d2 = length(p - drop2.xy) - drop2.z;
    float d3 = sdRoundBox(p - pill.xy, pill.zw, pill.w);
    return smin(smin(d1, d2, blendK), d3, blendK * 0.85f);
}

static inline half3 sampleFrosted(SwiftUI::Layer layer, float2 pos, float blurPx) {
    if (blurPx < 0.2f) {
        return layer.sample(pos).rgb;
    }
    half3 acc = layer.sample(pos).rgb * half(0.28);
    float r1 = blurPx;
    float r2 = blurPx * 1.85f;
    acc += layer.sample(pos + float2( r1,  0.0f)).rgb * half(0.11);
    acc += layer.sample(pos + float2(-r1,  0.0f)).rgb * half(0.11);
    acc += layer.sample(pos + float2( 0.0f,  r1)).rgb * half(0.11);
    acc += layer.sample(pos + float2( 0.0f, -r1)).rgb * half(0.11);
    acc += layer.sample(pos + float2( r2,  r2) * 0.7f).rgb * half(0.07);
    acc += layer.sample(pos + float2(-r2,  r2) * 0.7f).rgb * half(0.07);
    acc += layer.sample(pos + float2( r2, -r2) * 0.7f).rgb * half(0.07);
    acc += layer.sample(pos + float2(-r2, -r2) * 0.7f).rgb * half(0.07);
    return acc;
}

static inline half4 shadeGlass(
    SwiftUI::Layer layer,
    float2 position,
    float d,
    float2 n,
    float shadowD,
    float refractAmt,
    float chromaAmt,
    float frostAmt,
    float2 lightDir
) {
    half4 baseBg = layer.sample(position);

    if (d > 1.2f) {
        float rimShadow = exp(-max(d - 1.2f, 0.0f) * 0.11f) * 0.28f;
        float dropShadow = smoothstep(22.0f, -2.0f, shadowD) * 0.24f;
        float darken = 1.0f - max(rimShadow * 0.55f, dropShadow);
        return half4(baseBg.rgb * half(darken), baseBg.a);
    }

    // 边缘凸透镜弯曲折射曲线：边缘斜率陡峭、中心清澈微放大
    float edgeDepth = clamp(-d / 24.0f, 0.0f, 1.0f);
    float rimSlope = pow(1.0f - edgeDepth, 2.15f);
    float centerDome = (1.0f - rimSlope) * 0.14f;
    float bendPx = (rimSlope * 26.0f + centerDome * 5.0f) * refractAmt;

    // RGB 三通道棱镜色散采样
    float2 dispBase = -n * bendPx;
    float dispSpread = (0.14f + rimSlope * 0.36f) * chromaAmt;
    float blurPx = frostAmt * (4.2f - rimSlope * 1.8f);

    half rCh = sampleFrosted(layer, position + dispBase * (1.0f + dispSpread), blurPx).r;
    half gCh = sampleFrosted(layer, position + dispBase, blurPx).g;
    half bCh = sampleFrosted(layer, position + dispBase * (1.0f - dispSpread), blurPx).b;
    half3 refracted = half3(rCh, gCh, bCh);

    // 轻提饱和度与通透高光，保持苹果级鲜活质感（绝不灰暗）
    half lum = dot(refracted, half3(0.2126h, 0.7152h, 0.0722h));
    refracted = mix(half3(lum), refracted, half(1.14));
    refracted = mix(refracted, half3(1.0h), half(0.085f + rimSlope * 0.06f));

    // 菲涅尔双侧高光 + 陀螺仪动态光照方向
    float2 ld = normalize(lightDir + float2(1e-4f));
    float fresnel = smoothstep(6.0f, 0.0f, -d);
    float specTop = pow(max(dot(-n, ld), 0.0f), 2.3f);
    float specBot = pow(max(dot(-n, -ld), 0.0f), 2.8f) * 0.52f;
    float rimLine = smoothstep(2.4f, 0.4f, abs(d + 0.8f));

    half3 glassCol = refracted;
    glassCol += half3(1.0h, 0.99h, 0.97h) * half(fresnel * (0.28f + specTop * 0.52f + specBot * 0.24f));
    glassCol += half3(0.95h, 0.98h, 1.0h) * half(rimLine * (0.24f + specTop * 0.55f));

    float innerRimDark = smoothstep(7.5f, 2.0f, -d) * smoothstep(0.0f, 2.2f, -d) * 0.085f;
    glassCol *= half(1.0f - innerRimDark);

    float mask = smoothstep(1.2f, -0.8f, d);
    return half4(mix(baseBg.rgb, clamp(glassCol, half3(0.0h), half3(1.0h)), half(mask)), baseBg.a);
}

/// 沙盒多体液态融合着色器（两颗可拖拽水滴 + 自由细度胶囊实时 SDF 融合）
[[ stitchable ]] half4 liquidGlassSandbox(
    float2 position,
    SwiftUI::Layer layer,
    float4 drop1,
    float4 drop2,
    float4 pill,
    float4 params,     // x: refract, y: chroma, z: blendK, w: frost
    float2 lightDir
) {
    float blendK = params.z;
    float d = evalSandboxSDF(position, drop1, drop2, pill, blendK);
    float shadowD = evalSandboxSDF(position - float2(0.0f, 7.0f), drop1, drop2, pill, blendK);

    float eps = 1.25f;
    float dx = evalSandboxSDF(position + float2(eps, 0.0f), drop1, drop2, pill, blendK)
             - evalSandboxSDF(position - float2(eps, 0.0f), drop1, drop2, pill, blendK);
    float dy = evalSandboxSDF(position + float2(0.0f, eps), drop1, drop2, pill, blendK)
             - evalSandboxSDF(position - float2(0.0f, eps), drop1, drop2, pill, blendK);
    float2 n = normalize(float2(dx, dy) + float2(1e-5f));

    return shadeGlass(layer, position, d, n, shadowD, params.x, params.y, params.w, lightDir);
}

/// 单胶囊纯自研 Metal 液态玻璃（用于同屏 PK 对比页与自由巡航放大水滴）
[[ stitchable ]] half4 liquidGlassSingle(
    float2 position,
    SwiftUI::Layer layer,
    float4 shape,      // cx, cy, halfW, halfH
    float4 params,     // x: refract, y: chroma, z: cornerRadius, w: frost
    float2 lightDir
) {
    float r = min(params.z, min(shape.z, shape.w));
    float d = sdRoundBox(position - shape.xy, shape.zw, r);
    float shadowD = sdRoundBox(position - float2(0.0f, 7.0f) - shape.xy, shape.zw, r);

    float eps = 1.25f;
    float dx = sdRoundBox(position + float2(eps, 0.0f) - shape.xy, shape.zw, r)
             - sdRoundBox(position - float2(eps, 0.0f) - shape.xy, shape.zw, r);
    float dy = sdRoundBox(position + float2(0.0f, eps) - shape.xy, shape.zw, r)
             - sdRoundBox(position - float2(0.0f, eps) - shape.xy, shape.zw, r);
    float2 n = normalize(float2(dx, dy) + float2(1e-5f));

    return shadeGlass(layer, position, d, n, shadowD, params.x, params.y, params.w, lightDir);
}

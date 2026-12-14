#include <metal_stdlib>
using namespace metal;

// The ink swatches are display-referred. The finish never depends on the
// current monitor, its EDR headroom, or the colour profile of the desktop.
struct Exposure {
    uint frame;
    uint taps;
    uint hdr;
    uint metered;
};

static inline uint hash32(uint x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    return x ^ (x >> 16);
}

static inline float fleck(uint2 p) {
    return float(hash32(p.x + 17881u * p.y) >> 8) * (1.f / 16777216.f) - .5f;
}

// Fine paper tooth and two creeping, oblique screens. Their contrast falls
// away towards the black ink and the enamel highlights. No additive glow.
static inline float3 paper(float3 color, uint2 pixel, uint width, uint frame) {
    const float2 xy = float2(pixel) * (1920.f / float(width));
    const float2 p = float2(.9563f * xy.x + .2924f * xy.y, -.2924f * xy.x + .9563f * xy.y);
    const float luma = dot(color, float3(.2126f, .7152f, .0722f));
    const float grain =
        fleck(pixel) + .56f * fleck(uint2(p + 2048.f)) + .23f * fleck(pixel + uint2(11u, 97u) * (frame / 3u));
    const float screen = sin(p.x * 1.647f) * sin(p.y * 1.647f);
    const float dots = smoothstep(.445f, .978f, screen) - .117f;
    const float contrast = smoothstep(.0f, .088f, luma) * (1.f - smoothstep(.89f, 1.f, luma));
    const float tooth = .021f * grain + .0044f * fleck(uint2(xy / float2(3.3f, 1.11f)));
    const float shadow = smoothstep(.021f, .25f, luma) * (1.f - smoothstep(.45f, .85f, luma));
    const float3 ink = color + contrast * tooth - shadow * .021f * dots;
    const float2 edge = (xy - float2(960.f, 540.f)) / float2(1101.f, 966.f);
    const float roll = smoothstep(.16f, 1.22f, dot(edge, edge));
    return saturate(ink * (1.f - .039f * roll));
}

// Interpolate primaries between BT.709 and Display P3-D65, then express the
// light in BT.2020 RGB. Ivory is diffuse and only tiny, neutral glints have
// access to the top stop. All terms are in cd/m² before applying PQ.
static inline float3 hdrLight(float3 ink, float3 original) {
    constexpr float3x3 from709 =
        float3x3(float3(.6274040f, .0690970f, .0163916f), float3(.3292820f, .9195404f, .0880132f),
                 float3(.0433139f, .0113626f, .8955952f));
    constexpr float3x3 fromP3 =
        float3x3(float3(.7538330f, .0457440f, -.0012103f), float3(.1985974f, .9417772f, .0176017f),
                 float3(.0475696f, .0124788f, .9836086f));
    constexpr float3x3 to2020 = from709 * .29f + fromP3 * .71f;
    const float3 wide = to2020 * powr(ink, float3(2.37f));
    const float silver = smoothstep(.977f, .992f, min3(original.x, original.y, original.z));
    const float vermilion = smoothstep(.71f, .91f, original.r - original.b);
    return wide * (181.f + 81.f * vermilion + 355.f * silver);
}

// Inverse ST 2084 EOTF. The input is absolute display light.
static inline float3 pq(float3 nits) {
    const float3 a = powr(saturate(nits * .0001f), float3(2610.f / 16384.f));
    return powr((3424.f / 4096.f + (2413.f / 128.f) * a) / (1.f + (2392.f / 128.f) * a),
                float3(2523.f / 32.f));
}

// Integrate all channels at the same location. Even a one-pixel shift
// of the red plate leaves a fringe on the outline of a moving face.
static inline float3 shutter(device const half4* art, uint offset, uint count, uint taps) {
    const float3 base = float3(art[offset].rgb);
    if (taps != 3u)
        return base;
    const float3 before = float3(art[offset + count].rgb);
    const float3 after = float3(art[offset + count * 2u].rgb);
    return sqrt(.60f * base * base + .20f * (before * before + after * after));
}

// dispatchThreads sizes the last tile to the image. All active lanes have a
// pixel, even when the bottom row of threadgroups is shorter than 16 rows.
kernel void grade(device const half4* art [[buffer(0)]], device ushort* planes [[buffer(1)]],
                  device float2* meter [[buffer(2)]], constant Exposure& exposure [[buffer(3)]],
                  uint2 pixel [[thread_position_in_grid]], uint2 size [[threads_per_grid]],
                  uint2 tile [[threadgroup_position_in_grid]], uint2 tiles [[threadgroups_per_grid]],
                  uint lane [[thread_index_in_simdgroup]], uint wave [[simdgroup_index_in_threadgroup]],
                  uint waves [[simdgroups_per_threadgroup]]) {
    const uint count = size.x * size.y;
    const uint offset = pixel.x + size.x * pixel.y;
    const float3 base = shutter(art, offset, count, exposure.taps);
    const float3 ink = paper(base, pixel, size.x, exposure.frame);

    float3 rgb = ink;
    float peak = 0.f;
    if (exposure.hdr) {
        const float3 nits = hdrLight(ink, base);
        peak = max3(nits.x, nits.y, nits.z);
        rgb = pq(nits);
    } else if (exposure.metered) {
        peak = powr(max3(ink.x, ink.y, ink.z), 2.4f) * 100.f;
    }

    // FFmpeg reads full-range planar GBR. Chroma subsampling happens later.
    const ushort3 code = ushort3(rint(saturate(rgb) * 65535.f));
    planes[offset] = code.g;
    planes[offset + count] = code.b;
    planes[offset + 2u * count] = code.r;

    if (!exposure.metered)
        return;

    // A 16 × 16 tile has at most eight 32-lane SIMD groups. Share their
    // MaxRGB peaks and sums before the first group combines the tile.
    threadgroup float2 partial[8];
    const float2 stats = float2(simd_max(peak), simd_sum(peak));
    if (lane == 0)
        partial[wave] = stats;
    threadgroup_barrier(mem_flags::mem_threadgroup, memory_order_acq_rel);

    if (wave == 0) {
        const float2 pair = lane < waves ? partial[lane] : float2(0.f);
        const float2 totals = float2(simd_max(pair.x), simd_sum(pair.y));
        if (lane == 0)
            meter[tile.x + tiles.x * tile.y] = totals;
    }
}

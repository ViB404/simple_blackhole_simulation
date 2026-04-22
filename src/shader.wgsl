struct VertexOutput {
    @builtin(position) clip_position: vec4<f32>,
    @location(0) uv: vec2<f32>,
}

struct Uniforms {
    resolution: vec2<f32>,
    time: f32,
    _pad: f32,
}

@group(0) @binding(0)
var<uniform> uniforms: Uniforms;
@group(0) @binding(1) var galaxy_texture: texture_2d<f32>;
@group(0) @binding(2) var galaxy_sampler: sampler;

@fragment
fn fs_main(in: VertexOutput) -> @location(0) vec4<f32> {
    let aspect_ratio = uniforms.resolution.x / uniforms.resolution.y;
    let math_uv = in.uv * vec2<f32>(aspect_ratio, 1.0);

    let time = uniforms.time;
    let bh_pos = vec2<f32>(
        sin(time * 0.4) * 0.5,
        cos(time * 0.53) * 0.25
    );

    let local_uv = math_uv - bh_pos;
    let dist = distance(local_uv, vec2<f32>(0.0, 0.0));

    let G = 1.0;
    let c = 1.0;
    let M = 0.05;

    let r_s = (2.0 * G * M) / (c * c);
    let r_shadow = 2.6 * r_s;

    if (dist < r_shadow) {
        return vec4<f32>(0.0, 0.0, 0.0, 1.0);
    }

    let dist_from_edge = dist - r_shadow;

    let distortion = (r_shadow * 0.04) / max(dist_from_edge, 0.0001);

    let lensed_math_uv = math_uv - normalize(local_uv) * distortion;
    let drift_x = time * 0.015;

    let tex_uv = vec2<f32>(
        fract((lensed_math_uv.x / aspect_ratio) * 0.5 + 0.5),
        fract(0.5 - lensed_math_uv.y * 0.5)
    );

    let galaxy_color = textureSample(galaxy_texture, galaxy_sampler, tex_uv).rgb;

    return vec4<f32>(galaxy_color, 1.0);
}

@vertex
fn vs_main(@builtin(vertex_index) in_vertex_index: u32) -> VertexOutput {
    var out: VertexOutput;
    let x = f32(i32(in_vertex_index == 1u) * 4 - 1);
    let y = f32(i32(in_vertex_index == 2u) * 4 - 1);
    out.uv = vec2<f32>(x, y);
    out.clip_position = vec4<f32>(x, y, 0.0, 1.0);
    return out;
}
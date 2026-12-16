shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 asphalt_color : source_color = vec3(0.075, 0.095, 0.105);
uniform vec3 line_color : source_color = vec3(0.82, 0.76, 0.56);
uniform float roughness_value = 0.78;
uniform float grain_scale = 3.8;
uniform float crack_scale = 0.42;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
    vec2 world = WORLD_POSITION.xz;
    float fine_grain = noise2(world * grain_scale);
    float broad_variation = noise2(world * 0.16);
    float crack_noise = noise2(world * crack_scale + vec2(13.7, 4.2));
    float cracks = smoothstep(0.79, 0.84, crack_noise) * 0.22;
    float aggregate = fine_grain * 0.10 + broad_variation * 0.14;
    vec3 asphalt = asphalt_color * (0.78 + aggregate) - vec3(cracks);
    float road_mark = 0.0;
    float center_line = 1.0 - smoothstep(0.035, 0.09, abs(world.x));
    float dash = step(0.46, fract(world.y * 0.055));
    road_mark = center_line * dash;
    ALBEDO = mix(asphalt, line_color, road_mark * 0.78);
    ROUGHNESS = roughness_value + fine_grain * 0.08;
    NORMAL = normalize(vec3((noise2(world + vec2(0.02, 0.0)) - fine_grain) * 0.28,
                            1.0,
                            (noise2(world + vec2(0.0, 0.02)) - fine_grain) * 0.28));
}

shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 concrete_color : source_color = vec3(0.34, 0.37, 0.38);
uniform vec3 glass_color : source_color = vec3(0.018, 0.065, 0.085);
uniform vec3 glow_color : source_color = vec3(0.10, 0.42, 0.58);
uniform float window_density = 8.0;
uniform float glow_strength = 0.32;
uniform float weathering = 0.10;

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec2 grid_uv = UV * window_density;
    vec2 cell = fract(grid_uv);
    vec2 id = floor(grid_uv);
    float inner_x = step(0.075, cell.x) * (1.0 - step(0.925, cell.x));
    float inner_y = step(0.09, cell.y) * (1.0 - step(0.91, cell.y));
    float window_mask = inner_x * inner_y;
    float frame = 1.0 - window_mask;
    float random_value = hash21(id);
    float lit = step(0.76, random_value);
    float streak = smoothstep(0.88, 1.0, hash21(floor(UV * vec2(90.0, 12.0))));
    float concrete_noise = hash21(floor(UV * 180.0));
    vec3 facade = concrete_color * (0.88 + concrete_noise * weathering);
    vec3 glass = glass_color * (0.72 + random_value * 0.35);
    glass += glow_color * lit * glow_strength;
    ALBEDO = mix(glass, facade, frame);
    EMISSION = glow_color * lit * window_mask * glow_strength * 0.20;
    ROUGHNESS = mix(0.18 + streak * 0.12, 0.84, frame);
    METALLIC = mix(0.32, 0.04, frame);
}

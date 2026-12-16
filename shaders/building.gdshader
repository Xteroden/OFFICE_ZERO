shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 concrete_color : source_color = vec3(0.22, 0.27, 0.29);
uniform vec3 glass_color : source_color = vec3(0.018, 0.065, 0.085);
uniform vec3 glow_color : source_color = vec3(0.04, 0.55, 0.68);
uniform float window_density = 8.0;
uniform float glow_strength = 0.45;

void fragment() {
    vec2 grid_uv = UV * window_density;
    vec2 cell = fract(grid_uv);
    float frame_edge = step(0.10, cell.x) * step(cell.x, 0.90) * step(0.12, cell.y) * step(cell.y, 0.88);
    float floors = step(0.10, cell.y);
    float window_mask = frame_edge * floors;
    float lit = step(0.78, fract(sin(dot(floor(grid_uv), vec2(12.9898, 78.233))) * 43758.5453));
    vec3 facade = concrete_color;
    vec3 glass = glass_color + glow_color * lit * glow_strength;
    ALBEDO = mix(facade, glass, window_mask);
    EMISSION = glow_color * lit * window_mask * glow_strength * 0.32;
    ROUGHNESS = mix(0.92, 0.24, window_mask);
    METALLIC = 0.12;
}

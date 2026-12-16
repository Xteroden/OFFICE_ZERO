shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 asphalt_color : source_color = vec3(0.075, 0.095, 0.105);
uniform vec3 line_color : source_color = vec3(0.10, 0.22, 0.25);
uniform float grid_scale = 0.22;
uniform float roughness_value = 0.88;

void fragment() {
    vec2 p = WORLD_POSITION.xz * grid_scale;
    vec2 cell = abs(fract(p - 0.5) - 0.5) / fwidth(p);
    float grid = 1.0 - min(min(cell.x, cell.y), 1.0);
    float grain = fract(sin(dot(floor(WORLD_POSITION.xz * 3.0), vec2(127.1, 311.7))) * 43758.5453);
    vec3 base = asphalt_color * (0.92 + grain * 0.12);
    base = mix(base, line_color, grid * 0.13);
    ALBEDO = base;
    ROUGHNESS = roughness_value;
}

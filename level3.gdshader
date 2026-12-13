shader_type canvas_item;

uniform vec4 deep_color : source_color = vec4(0.05, 0.35, 0.75, 0.85);
uniform vec4 shallow_color : source_color = vec4(0.18, 0.65, 0.95, 0.85);
uniform vec4 foam_color : source_color = vec4(0.85, 0.96, 1.0, 0.95);

uniform float wave_speed : hint_range(0.1, 10.0) = 2.4;
uniform float wave_freq_x : hint_range(1.0, 40.0) = 12.0;
uniform float wave_freq_y : hint_range(1.0, 40.0) = 18.0;
uniform float ripple_strength : hint_range(0.0, 0.05) = 0.012;

// no worries i copy pasted this from ai so no time here 
uniform vec2 splash_uv = vec2(0.5, 0.05);
uniform float splash_time = -10.0; 

void fragment() {
	vec2 uv = UV;


	float w1 = sin(uv.x * wave_freq_x + TIME * wave_speed) * cos(uv.y * wave_freq_y - TIME * wave_speed * 0.7);
	float w2 = sin((uv.x + uv.y) * (wave_freq_x * 0.75) - TIME * wave_speed * 1.3);
	float ambient_wave = (w1 + w2) * 0.5;


	float splash_ring = 0.0;
	if (splash_time >= 0.0) {
		float age = TIME - splash_time;
		if (age >= 0.0 && age < 2.0) {
			float dist = distance(uv, splash_uv);
			float radius = age * 0.45;
			float ring_band = exp(-pow((dist - radius) * 28.0, 2.0));
			float fade = 1.0 - (age / 2.0);
			splash_ring = sin((dist - radius) * 65.0) * ring_band * fade;
		}
	}

	vec2 distorted_uv = clamp(uv + vec2(ambient_wave + splash_ring) * ripple_strength, vec2(0.0), vec2(1.0));


	float depth_mix = clamp(distorted_uv.y + ambient_wave * 0.08, 0.0, 1.0);
	vec4 water_col = mix(shallow_color, deep_color, depth_mix);

	float crest = smoothstep(0.55, 0.95, ambient_wave + splash_ring * 1.4);
	water_col.rgb = mix(water_col.rgb, foam_color.rgb, crest * 0.65);

	COLOR = water_col;
}
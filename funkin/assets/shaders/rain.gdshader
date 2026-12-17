shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float uScale = 3.6;
uniform float uIntensity = 0.0;
uniform float uTime = 0.0;
uniform vec3 uRainColor = vec3(0.4, 0.502, 0.8);

uniform vec2 cam_pos;
uniform float cam_zoom = 1.0;
uniform vec2 screen_size = vec2(1280.0, 720.0);

uniform bool sprite_mode = false;

float rand(vec2 a) {
	return fract(sin(dot(mod(a, vec2(1000.0)).xy, vec2(12.9898, 78.233))) * 43758.5453);
}

float ease(float t) {
	return t * t * (3.0 - 2.0 * t);
}

float rainDist(vec2 p, float scale, float intensity) {
	// scale everything
	p *= 0.1;
	// sheer
	p.x += p.y * 0.1;
	// scroll
	p.y -= TIME * 500.0 / scale;
	// expand Y
	p.y *= 0.03;
	float ix = floor(p.x);
	// shift Y
	p.y += mod(ix, 2.0) * 0.5 + (rand(vec2(ix)) - 0.5) * 0.3;
	float iy = floor(p.y);
	vec2 index = vec2(ix, iy);
	// mod
	p -= index;
	// shift X
	p.x += (rand(index.yx) * 2.0 - 1.0) * 0.35;
	// distance
	vec2 a = abs(p - 0.5);
	float res = max(a.x * 0.8, a.y * 0.5) - 0.1;
	// decimate
	bool empty = rand(index) < mix(1.0, 0.1, intensity);
	return empty ? 1.0 : res;
}


void fragment() {
	vec2 wpos = cam_pos + SCREEN_UV * screen_size / cam_zoom;
	vec3 add = vec3(0.0);
	float rainSum = 0.0;
	float scales[4] = float[](1.0, 1.8, 2.6, 4.8);
	for (int i = 0; i < 4; i++) {
		float scale = scales[i];
		float r = rainDist(wpos * scale / uScale + 500.0 * float(i), scale, uIntensity);
		if (r < 0.0) {
			float v = (1.0 - exp(r * 5.0)) / scale * 2.0;
			wpos.x += v * 10.0 * uScale;
			wpos.y -= v * 2.0 * uScale;
			add += vec3(0.1, 0.15, 0.2) * v;
			rainSum += (1.0 - rainSum) * 0.75;
		}
	}
	if (sprite_mode) {
		vec4 own = texture(TEXTURE, UV + (wpos - cam_pos - SCREEN_UV * screen_size / cam_zoom) * TEXTURE_PIXEL_SIZE);
		COLOR = vec4(mix(own.rgb + add, uRainColor, 0.1 * rainSum), own.a);
	} else {
		vec2 uv = (wpos - cam_pos) * cam_zoom / screen_size;
		vec3 color = textureLod(screen_tex, uv, 0.0).rgb + add;
		COLOR = vec4(mix(color, uRainColor, 0.1 * rainSum), 1.0);
	}
}

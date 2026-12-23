shader_type canvas_item;

// Darkness with round lights in it. Around each light it thickens in steps, dithered into each
// other, in whole pixels of the space it covers

const int MOST_LIGHTS = 32;
const float STEPS = 5.0;
const float BAYER[16] = { 0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0 };

uniform vec3 lights[MOST_LIGHTS]; // Place, then radius
uniform int light_count = 0;
uniform float edge; // Pixels inside the radius over which the light fades

varying vec2 place;


void vertex() {
	place = VERTEX;
}


void fragment() {
	vec2 pixel = floor(place);
	float shade = 1.0;
	for (int i = 0; i < light_count; i++) {
		float inside = lights[i].z - distance(pixel + 0.5, lights[i].xy);
		shade = min(shade, 1.0 - clamp(inside / edge, 0.0, 1.0));
	}
	ivec2 cell = ivec2(mod(pixel, 4.0));
	float threshold = (BAYER[cell.y * 4 + cell.x] + 0.5) / 16.0;
	COLOR.a *= floor(shade * STEPS + threshold) / STEPS;
}

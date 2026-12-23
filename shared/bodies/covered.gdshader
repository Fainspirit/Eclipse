shader_type canvas_item;

// Hides what is below the water and behind higher ground to the left and right

uniform float waterline = 1.0; // In the texture, from 0 at the top to 1
uniform float left_end = -1e9; // Global x positions
uniform float right_end = 1e9;

varying float x;

void vertex() {
	x = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
}

void fragment() {
	if (UV.y > waterline || x < left_end || x > right_end) discard;
}

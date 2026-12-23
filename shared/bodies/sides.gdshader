shader_type canvas_item;

// Shows only the left and right end of each frame

uniform float frames = 1.0; // Side by side in the texture
uniform bool is_mirrored = false;
uniform float left_end = 0.0; // Parts of a frame, as seen
uniform float right_start = 1.0;

void fragment() {
	float x = fract(UV.x * frames);
	if (is_mirrored) x = 1.0 - x;
	if (x > left_end && x < right_start) discard;
}

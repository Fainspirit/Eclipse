shader_type canvas_item;

// Hides what is below the water

uniform float waterline = 1.0; // In the texture, from 0 at the top to 1

void fragment() {
	if (UV.y > waterline) discard;
}

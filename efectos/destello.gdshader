shader_type canvas_item;
// Pinta el dibujo de un color plano sin perder su silueta.

uniform vec4 color : source_color = vec4(1.0);
uniform float destello : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, color.rgb, destello);
}

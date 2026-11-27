shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D grad_0: hint_default_black;
uniform sampler2D grad_1: hint_default_black;
uniform sampler2D grad_2: hint_default_black;
uniform sampler2D grad_3: hint_default_black;

uniform bool contour_activated = true;
uniform vec4 contour_color : source_color = vec4(1.2,1.0,0.9,0.65);

float lightness(vec3 x)
{
	return 0.2126 * x.r + 0.7152 * x.g + 0.0722 * x.b;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
  	if (contour_activated && t.a < 0.5)
	{
		vec4 right = texture(TEXTURE,UV+vec2(TEXTURE_PIXEL_SIZE.x,0.));
		vec4 left = texture(TEXTURE,UV+vec2(-TEXTURE_PIXEL_SIZE.x,0.));
		vec4 down = texture(TEXTURE,UV+vec2(0.,TEXTURE_PIXEL_SIZE.y));
		vec4 up = texture(TEXTURE,UV+vec2(0.,-TEXTURE_PIXEL_SIZE.y));
		if ((right.a > 0.6 ) ||
			(left.a > 0.6 ) ||
			(down.a > 0.6 ) ||
			(up.a > 0.6 ) )
		{
			COLOR = contour_color;
		}
	}
	else
	{
		if (t.r == t.b && t.r == t.g) {
			COLOR = vec4(texture(grad_0, vec2(t.r, 0.0)).rgba);
		}
		else if (t.r == 1.0) {
			COLOR = vec4(texture(grad_1, vec2(t.g, 0.0)).rgba);
		}
		else if (t.g == 1.0) {
			COLOR = vec4(texture(grad_2, vec2(t.b, 0.0)).rgba);
		}
		else if (t.b == 1.0) {
			COLOR = vec4(texture(grad_3, vec2(t.r, 0.0)).rgba);
		}
		COLOR.a *= t.a;
	}
}
void light() {
	if (contour_activated && COLOR == contour_color && LIGHT_ENERGY <= 0.02)
	{
		LIGHT = vec4(LIGHT_COLOR.rgb * COLOR.rgb, LIGHT_COLOR.a);
	}
	else
	{
		LIGHT = vec4(LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY, LIGHT_COLOR.a);
	}
}
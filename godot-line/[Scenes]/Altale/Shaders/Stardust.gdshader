shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
varying vec3 tint;
void vertex(){
	vec3 center = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec4 screen = VIEW_MATRIX*vec4(center,1.);
	screen.xy += VERTEX.xy*size;
	POSITION = PROJECTION_MATRIX*screen;
	tint = COLOR.rgb;
}
void fragment(){
	vec2 point = UV*2.-1.;
	float radius = length(point);
	float rays = pow(max(0.,1.-min(abs(point.x),abs(point.y))*16.),3.);
	float fade = 1.-smoothstep(.0,.99,radius);
	ALBEDO = tint*(.43+1.2*rays+1.1*exp(-radius*radius*40.));
	ALPHA = fade*fade;
}

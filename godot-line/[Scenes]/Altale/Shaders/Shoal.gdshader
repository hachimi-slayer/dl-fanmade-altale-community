shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform float song;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	if (world.y < -4.01) discard;
	vec2 pos = vec2(world.x-world.z,world.x+world.z)*.70710678;
	float edge = 1.-smoothstep(12.,26.,abs(pos.x-4.));
	float tide = song*.36;
	vec2 drift = pos*.46+vec2(sin(pos.y*.22+tide),cos(pos.x*.24-tide))*.63;
	float swell = sin(drift.x*.86+drift.y*1.27+tide)+.7*cos(drift.y*.79-tide);
	float beam = cos(drift.x*1.82-drift.y*.46+swell)+.58*sin(drift.y*1.45+swell*.73);
	float glint = smoothstep(.86,1.56,beam)*smoothstep(-.48,.91,swell);
	float cloud = smoothstep(-1.1,1.65,sin(pos.x*.21+pos.y*.15)+cos(pos.y*.32-tide));
	ALBEDO = mix(vec3(.009,.19,.26),vec3(.16,.54,.58),glint*cloud);
	ALPHA = edge*(.21+.07*cloud+.11*glint);
}

shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float song;
varying vec3 local;
varying vec3 tint;
varying float drift;

void vertex() {
	local = VERTEX*2.;
	tint = COLOR.rgb;
	drift = song*2.7+MODEL_MATRIX[3].x*.38;
	float frill = cos(atan(local.x,local.z)*12.+.84*sin(drift));
	VERTEX.y += .06*frill*(1.-smoothstep(.0,.54,abs(local.y)));
}

void fragment() {
	float u = atan(local.x,local.z);
	float facing = clamp(abs(dot(NORMAL,VIEW)),.0,1.);
	float edge = (1.-facing)*(1.-facing);
	float bell = .5+.5*sin(9.*local.y+drift);
	float ribs = pow(.5+.5*cos(12.*u+.95*sin(drift)+local.y*1.2),11.);
	float fringe = 1.-smoothstep(.02,.09,abs(local.y+.08));
	vec3 core = mix(tint,vec3(.44,.71,1.),.05+.13*bell);
	ALBEDO = core*(.62+.34*bell)+vec3(.39,.78,.97)*(.28*edge+.45*ribs+.56*fringe);
	ALPHA = .33+.33*edge+.073*bell+.12*fringe;
}

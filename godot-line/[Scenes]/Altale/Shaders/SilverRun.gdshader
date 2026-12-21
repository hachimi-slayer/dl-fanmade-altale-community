shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float song;
varying vec3 tint;
varying vec2 local;

void vertex() {
	local = VERTEX.xy;
	float tail = 1.-smoothstep(-.52,.07,VERTEX.x);
	float phase = float(INSTANCE_ID)*2.3+song*17.;
	VERTEX.y += .045*tail*sin(phase+3.*VERTEX.x);
	VERTEX.z += .16*tail*cos(phase+3.*VERTEX.x);
	tint = COLOR.rgb*(.78+.18*sin(phase*.24));
}

void fragment() {
	float iris = length(local-vec2(.342,.036));
	float stripe = 1.-smoothstep(.002,.013,abs(local.y-.021-.018*sin(local.x*6.)));
	ALBEDO = tint+vec3(.15,.48,.51)*stripe*smoothstep(-.28,.15,local.x)*(1.-smoothstep(.2,.29,local.x));
	ALBEDO += vec3(1.,.73,.29)*(1.-smoothstep(.011,.022,iris));
}

shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float song;
uniform float signal_power;
uniform bool asleep;

void vertex() {
	VERTEX.z -= .14*VERTEX.x*VERTEX.x;
}
void fragment() {
	vec2 point = UV*2.-1.;
	vec2 corner = abs(point)-vec2(.86,.77);
	float edge = length(max(corner*vec2(1.67,1.),0.))-.22;
	if (edge>.0) discard;
	float sheen = exp(-pow(abs(point.x+.35*point.y-.5),2.)*6.);
	vec3 panel = vec3(.002,.016,.026)+vec3(.004,.052,.063)*(1.-point.y)*sheen;
	float wave = .018*sin(point.x*13.+song*6.) + signal_power*.17*sin(point.x*17.-song*12.)*exp(-point.x*point.x*6.);
	float dist = length(vec2(max(abs(point.x)-.71,0.),point.y-.16+wave));
	if (!asleep) {
		panel += vec3(.06,.85,.64)*(exp(-dist*9.)*.42+1.-smoothstep(.018,.049,dist));
	} else {
		panel = vec3(.002,.006,.015)+vec3(.075,.037,.008)*smoothstep(.38,1.,point.y);
	}
	panel += vec3(.19,.49,.39)*smoothstep(-.06,0.,edge);
	ALBEDO = panel;
}

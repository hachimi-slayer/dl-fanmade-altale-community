shader_type spatial;
render_mode unshaded;
uniform float song;
varying vec3 pigment;
varying vec3 local;

void vertex() {
	local = VERTEX*2.;
	pigment = COLOR.rgb;
}
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 p = normalize(local);
	float u = atan(p.z,p.x)+song*.37;
	float v = p.y+.064*sin(u*3.+p.y*9.)+.046*sin(5.*u-1.4*song+p.y*7.);
	float cloud = .47+.19*sin(16.*v)+.28*cos(31.*v)+.13*cos(81.*v+sin(u*6.));
	float haze = smoothstep(.44,.89,cloud);
	vec3 base = mix(.4*pigment,pigment+vec3(.33,.26,.14),haze);
	float light = dot(n,normalize(vec3(.76,.63,-.02)));
	float rim = pow(1.-max(.0,dot(n,VIEW)),2.);
	vec3 shade = pigment*.068+vec3(.012,.008,.048);
	ALBEDO = mix(shade,base,smoothstep(-.19,.68,light))+rim*(pigment+.26)*(.29+.71*smoothstep(-.56,.4,light));
}

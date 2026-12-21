shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "Constellations.gdshaderinc"

uniform float song;
varying vec3 ray;

void vertex() {
	ray = mat3(MODEL_MATRIX)*VERTEX;
	POSITION = PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
	POSITION.z = .000001*POSITION.w;
}

void fragment() {
	vec3 d = normalize(ray);
	vec3 sky = firmament(d,song,1./VIEWPORT_SIZE.y);
	vec2 plane = vec2(-d.x,d.y)/max(.24,d.z);
	float rain = smoothstep(141.,146.,song)*(1.-smoothstep(147.5,150.3,song));
	for (int i=0; i<15; i++) {
		float k = float(i);
		float f = fract(song*(.4+.21*fract(k*.722))+k*.382);
		vec2 offset = vec2(fract(k*.75488)*2.5-1.3,.12+.48*fract(k*.472));
		vec2 dir = normalize(vec2(.71+.16*sin(k),1.));
		vec2 q = plane-offset+dir*f*.75;
		float y = dot(q,dir);
		float x = abs(dot(q,vec2(-dir.y,dir.x)));
		float streak = exp(-x*760.)*smoothstep(-.005,.003,y)*(1.-smoothstep(0.,.26,y));
		sky += vec3(.49,.62,1.)*rain*streak*sin(f*PI)*.52*smoothstep(.0,.096,d.y);
	}
	ALBEDO = sky;
}

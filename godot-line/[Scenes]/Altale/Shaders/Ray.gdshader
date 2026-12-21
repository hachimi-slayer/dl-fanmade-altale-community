shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float clock;
uniform float strike = -5.;
uniform float depth;
varying vec3 chart;
varying vec3 local_pos;

void vertex() {
	chart = COLOR.rgb;
	local_pos = VERTEX;
	float u = abs(VERTEX.x)/13.4;
	float flow = smoothstep(4.,18.,-VERTEX.z);
	float phase = (clock-54.)*3.141593 - 2.75*u + VERTEX.z*.186;
	if(chart.z>.28 && chart.z<.34) {
		VERTEX.y += sin(clock*2.+VERTEX.z*.9+VERTEX.x)*.83;
		VERTEX.z += 1.52*sin(clock*1.4+VERTEX.x*.21);
	}
	VERTEX.y += (3.36*sin(phase)+.74*cos(phase*1.63))*pow(u,1.67);
	VERTEX.y += .61*sin(.53*phase+1.4)*u;
	VERTEX.x += flow*(1.52+.069*abs(VERTEX.z))*sin(clock*2.56+VERTEX.z*.46+flow*VERTEX.x*.08);
	VERTEX.y += flow*1.46*cos(clock*2.85+VERTEX.z*.42);
}

float stroke(float s,float w) {
	return 1.-smoothstep(w,w+max(.002,fwidth(s)*.83),abs(s));
}

void fragment() {
	float u = chart.x;
	float v = chart.y;
	float kind = chart.z;
	float t = clock-54.;
	float age = max(0.,clock-strike);
	vec3 ice = vec3(.29,1.,.97);
	vec3 pearl = vec3(1.,.79,.37);
	vec3 amethyst = vec3(.27,.099,.73);
	vec3 cyan = vec3(.03,.63,.89);
	vec3 ink = vec3(.009,.021,.117);
	vec3 paint;
	if(kind<.15) {
		float w = sin(23.*u+v*4.+t*1.22)*.034+cos(11.*u-t)*.037;
		float front = v-.25-.28*pow(u,.7)-w;
		float back = v-.8+.21*u+w;
		float aurora = .5+.5*sin(9.*v+6.*u-t*1.8);
		paint = mix(ink,amethyst,.28+aurora*.42);
		paint = mix(paint,cyan,.69*exp(-abs(front)*8.)+.47*exp(-abs(back)*9.));
		float gild = stroke(front,.007)+.52*stroke(front+.059,.005)+.52*stroke(back,.006);
		float quill = u*9.-.4*(v-.8);
		float vein = stroke(fract(quill+.5)-.5,.009)*smoothstep(.32,.66,v);
		paint += gild*mix(ice,pearl,.5+.5*sin(7.*u-t))*.92+ice*.44*vein;
		float line = length(vec2(u*2.55,(v-.39)*1.76));
		paint = mix(paint,ink,.7*(1.-smoothstep(.18,.27,line)));
		paint += pearl*(stroke(line-.235,.009)+.64*stroke(line-.293,.006)+.38*stroke(u,.01));
		paint += ice*exp(-line*line*155.);
		float rim = min(v,min(1.-u,1.-v));
		paint = mix(paint,ice,1.-smoothstep(.011,.05,rim));
		float arc = u+.25*abs(v-.48);
		paint += vec3(.79,.46,.18)*exp(-abs(arc-age*3.21)*13.)*exp(-age*1.26);
	} else if(kind<.27) {
		paint = mix(vec3(.045,.27,.56),ice,.24+.51*u);
	} else if(kind<.34) {
		float glint = .48+.46*sin(clock*4.1+local_pos.z*3.2+local_pos.x*5.);
		paint = mix(ink,mix(ice,pearl,.4+.4*sin(local_pos.x)),glint);
	} else if(kind<.49) {
		paint = mix(cyan,pearl,u);
	} else if(kind<.7) {
		float wave = .5+.5*cos(14.*u-5.*clock+kind*50.);
		paint = mix(mix(cyan,amethyst,u),pearl,wave*.74+stroke(v-.5,.079)*.25);
		paint *= .09+1.03*(1.-u*u);
	} else if(kind<.8) {
		paint = pearl;
	} else if(kind<.9) {
		paint = ink;
	} else {
		if(kind>.95 && length(chart.xy-.5)>.48) discard;
		float spark = sin(local_pos.x*3.+local_pos.z*2.+clock*3.);
		paint = mix(ice,vec3(1.,.94,.71),.5+.5*spark);
	}
	ALBEDO = mix(paint,vec3(.009,.064,.103),depth*.86);
}

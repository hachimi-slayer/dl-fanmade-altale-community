shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float song;
varying vec2 page;
varying vec2 dims;
varying float fold;
varying float style;
varying float sidewall;

void vertex() {
	page = VERTEX.xz*2.;
	dims = vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[2].xyz));
	style = COLOR.b;
	sidewall = abs(NORMAL.y);
	float depth = clamp((-MODEL_MATRIX[3].y-12.055)/2.48,0.,1.);
	float rim = smoothstep(.10,.74,depth);
	float peak = smoothstep(.43,.99,depth);
	fold = .5*(rim+peak);

	vec2 q = abs(page);
	float outer = max(0.,2.*q.x-1.);
	float bow = max(0.,2.*q.y-1.);
	float ridge = max(0.,1.-2.*q.x-1.6*q.y);
	float width = (1.-.24*q.y-.74*bow)*(.96*q.x+.28*outer);
	float phase = song*2.28+COLOR.r*6.283;
	float rock = .064*sin(phase)+.115*page.y*cos(phase)+.09*page.x*sin(phase*.7);
	float hull = .54+.74*outer+.77*bow+.16*q.y;
	VERTEX.y += depth*(rim*hull+peak*(1.76*ridge+rock))/length(MODEL_MATRIX[1].xyz);
	VERTEX.x = mix(VERTEX.x,sign(page.x)*width/dims.x,rim);
	VERTEX.z *= mix(1.,min(1.,7.1/dims.y),rim);
}

vec3 envelope(vec2 q, vec3 paper, vec3 ink) {
	vec2 pos = page*dims*.5;
	vec2 inset = (1.-q)*dims*.5;
	float edge = min(inset.x,inset.y);
	float seam = pos.y+.89*abs(pos.x)-.39;
	float back = pos.y-.89*abs(pos.x)+.39;
	vec3 stock = mix(paper*.67,paper*.90,smoothstep(-.035,.035,back));
	stock *= 1.-.19*exp(-abs(back)*8.);
	stock = mix(paper*(.96-.11*page.y),stock,smoothstep(-.01,.04,seam));
	stock *= 1.-.36*exp(-abs(seam-.045)*6.);
	float piping = 1.-smoothstep(.02,.072,abs(seam+.1));
	stock = mix(stock,vec3(1.,.8,.46),piping*.78);
	stock = mix(ink,stock,smoothstep(.064,.11,edge));
	if (dims.y>9.36) {
		vec2 wax = pos-vec2(0.,.39);
		float radius = length(wax);
		float star = min(abs(wax.x),abs(wax.y))*2.45+max(abs(wax.x),abs(wax.y));
		stock *= 1.-.34*(1.-smoothstep(.34,.5,length(wax-vec2(.04,.06))));
		stock = mix(stock,vec3(.46,.052,.032),1.-smoothstep(.345,.385,radius));
		stock = mix(stock,vec3(1.,.73,.29),1.-smoothstep(.185,.26,star));
	}
	return stock;
}

void fragment() {
	vec2 q = abs(page);
	vec3 paper = mix(vec3(.94,.405,.184),vec3(.23,.615,.79),style);
	vec3 ink = mix(vec3(.32,.047,.031),vec3(.017,.128,.235),style);
	vec3 stock = envelope(q,paper,ink);
	vec3 ivory = mix(vec3(1.,.76,.37),vec3(.94,.96,.91),style);
	vec3 boat = mix(ink,paper,.32+.22*q.y);
	float ridge = 2.*q.x+1.6*q.y;
	boat = mix(boat,ivory*(page.x>.0 ? 1. : .68),1.-smoothstep(.94,1.04,ridge));
	vec3 hull = mix(ink,paper,.47+.43*step(q.x,q.y+.25));
	hull *= .74+.26*step(.0,page.x);
	hull = mix(hull,ivory,smoothstep(.86,.9,q.x));
	boat = mix(boat,hull,smoothstep(.49,.52,q.x));
	vec3 color = mix(stock,boat,smoothstep(.09,.86,fold));
	ALBEDO = mix(mix(ink,ivory,fold),color,sidewall);
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float song;
uniform float reveal;
uniform float scatter;
uniform float surface;
varying float height;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX,1.)).y - surface;
}

float stroke(vec2 pos, vec2 start, vec2 end) {
	vec2 span = end-start;
	return length(pos-start-span*clamp(dot(pos-start,span)/dot(span,span),0.,1.));
}

float emblem(vec2 pos) {
	float ring = abs(length(pos-vec2(0.,1.08))-.66)-.098;
	float stem = stroke(pos,vec2(0.,.45),vec2(0.,-.49));
	stem = min(stem,stroke(pos,vec2(0.,-.49),vec2(.24,-.66)));
	stem = min(stem,stroke(pos,vec2(.24,-.66),vec2(-.18,-.94)));
	stem = min(stem,stroke(pos,vec2(-.18,-.94),vec2(.19,-1.12)));
	stem = min(stem,stroke(pos,vec2(.19,-1.12),vec2(0.,-1.24)));
	stem = min(stem,stroke(pos,vec2(0.,-1.24),vec2(0.,-1.63)));
	stem = min(stem,stroke(pos,vec2(-.7,0.),vec2(.66,0.)))-.083;
	vec2 moon = pos-vec2(.87,.055);
	float crescent = max(length(moon)-.369,.335-length(moon-vec2(.155,.096)));
	vec2 point = pos+vec2(.83,0.);
	float angle = mod(atan(point.x,point.y)+.6283185,1.256637)-.6283185;
	float star = dot(vec2(cos(angle),abs(sin(angle)))*length(point),vec2(.47,.883))-.193;
	return min(min(star,crescent),min(ring,stem));
}

void fragment() {
	vec2 pos = (UV-.5)*vec2(6.,-6.);
	float wet = 1.-smoothstep(-.08,.06,height);
	pos.x += wet*.054*sin(height*22.+song*6.);
	float dist = emblem(pos);
	float grain = fract(sin(dot(floor(pos*66.),vec2(37.51,52.3)))*15731.);
	float dissolve = smoothstep(0.,.1,1.12-scatter*1.25-grain*.52-.24*pos.y);
	float stroke_width = max(.009,fwidth(dist)*.78);
	float metal = 1.-smoothstep(-stroke_width,stroke_width,dist);
	float bevel = smoothstep(-.049,-.004,dist);
	float shine = exp(-24.*pow(abs(pos.y+.31*pos.x-1.36*sin((song-81.4)*3.)),2.));
	vec3 gold = mix(vec3(1.,.63,.045),vec3(.55,.20,.012),bevel);
	gold += vec3(.32,.28,.09)*cos(pos.y*8.+pos.x*4.+song*2.)*.45;
	gold += vec3(.68,.71,.53)*shine + vec3(.1,.12,.04)*grain;
	vec3 glow = vec3(1.,.56,.025);
	float halo = exp(-max(dist,0.)*5.)*.39 + .12*exp(-dot(pos,pos)*.67);
	vec3 tint = mix(glow,gold,metal);
	ALBEDO = mix(tint,vec3(.34,.84,.74),wet*.76)+vec3(.55,.5,.27)*exp(-abs(height)*18.);
	ALPHA = min(1.,halo+metal)*reveal*dissolve*mix(1.,.43*exp(min(height,0.)*.8),wet)*(1.-smoothstep(.89,1.,scatter));
}

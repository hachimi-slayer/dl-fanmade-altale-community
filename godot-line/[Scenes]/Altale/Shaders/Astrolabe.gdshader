shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float clock;
uniform float rim_radius;
varying vec2 dial;

void vertex() {
	dial = VERTEX.xz;
}

float line(float offset, float width, float pixel) {
	return min(1.,width/pixel)*(1.-smoothstep(max(0.,width-pixel),width+pixel,abs(offset)));
}

float sector(float angle, float count) {
	float span = TAU/count;
	return mod(angle+.5*span,span)-.5*span;
}

void fragment() {
	float radius = length(dial);
	float pixel = max(.012,.55*length(fwidth(dial)));
	float angle = atan(dial.y,dial.x+.00001);
	float rim = radius-rim_radius;
	float phase = .5+.5*cos(2.*angle-.38*clock);
	vec3 gold = mix(vec3(.93,.47,.15),vec3(1.,.89,.56),phase);
	float face = 1.-smoothstep(-pixel,pixel,rim);
	float tick = sector(angle,120.)*radius;
	float major = abs(sector(angle,24.))*radius;
	float span = .34+.48*exp(-major*major*2.);
	float range_mask = smoothstep(.23-pixel,.23+pixel,rim)*(1.-smoothstep(.23+span-pixel,.23+span+pixel,rim));
	float ruler = range_mask*line(tick,.053,pixel);
	float edge = line(rim,.078,pixel);
	float glow = exp(-abs(rim)*3.7)*.25;
	float age = clock+3.78;
	float arrival = smoothstep(-.68,.0,age)*(1.-smoothstep(.03,.5,age));
	vec2 mark = vec2(-.7071,.7071)*rim_radius;
	vec2 offset = dial-mark-vec2(9.,9.)*max(0.,-age);
	float comet = exp(-length(offset)*2.9)+.58*exp(-abs(offset.x-offset.y)*15.)*exp(-.73*length(offset))*step(0.,offset.y);
	float wave = abs(sector(angle-PI*.75,1.));
	float ignition = smoothstep(-.15,.02,age-wave*.23);
	float ink = max(edge,ruler*(.19+.81*ignition));
	glow += arrival*comet+exp(-abs(rim)*1.8-abs(age-wave*.23)*11.)*.45;
	float opacity = max(face,clamp(ink+glow,0.,1.));
	ALBEDO = (vec3(.001,.001,.004)*face+gold*ink+vec3(.93,.37,.073)*glow)/max(opacity,.001);
	ALPHA = opacity;
}

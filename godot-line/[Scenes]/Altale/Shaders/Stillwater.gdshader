shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float song;
uniform vec2 float_pos;
uniform float track_distance;
varying vec2 local;
varying vec3 eye;
void vertex() {
	local = VERTEX.xz;
	eye = (CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz)*mat3(MODEL_MATRIX);
}

float outline(vec2 point, vec2 extent) {
	vec2 delta = abs(point)-extent;
	return length(max(delta,vec2(0.)))+min(max(delta.x,delta.y),0.);
}

void fragment() {
	vec2 pos = local;
	float wave = sin(pos.y*6.+song*1.65+sin(pos.x*2.+song))*cos(pos.y*8.-song+pos.x*.8);
	vec2 offset = pos-float_pos;
	float radius = length(offset)+wave*.027;
	float phase = fract(radius*.65-song*.78);
	float ring = exp(-abs(phase-.5)*25.)*exp(-radius*.78)*(1.-smoothstep(78.6,80.35,song));
	vec3 water = mix(vec3(.004,.014,.045),vec3(.013,.23,.27),.54+.4*sin(pos.x*.39+pos.y*.12));
	water += vec3(.024,.091,.14)*pow(max(wave,0.),5.);
	vec2 edge = abs(pos)-vec2(2.78,1.79);
	float pile = length(edge);
	vec2 along = vec2(pos.x-pos.y,pos.x+pos.y)*.7071;
	float bridge = outline(along+vec2(-.45,4.5),vec2(1.18,2.66));
	float shade = min(outline(pos,vec2(3.,2.13)),bridge);
	shade = min(shade,abs(along.y+track_distance)-1.53);
	water *= mix(.13,1.,smoothstep(-.28,1.36,shade+wave*.075));
	vec2 slope = (pos-eye.xz)/max(eye.y,.1)+vec2(wave,sin(pos.y*19.+song*2.))*.052;
	vec2 reflected = pos+slope*.51;
	float underside = outline(reflected,vec2(3.,2.13));
	water = mix(water,vec3(.023,.041,.058),.72*(1.-smoothstep(-.07,.09,underside)));
	vec2 visor = pos+slope*3.83-vec2(.27,.68);
	float mask = 1.-smoothstep(.67,1.2,length(visor*vec2(.64,.39)));
	water = mix(water,vec3(.005,.048,.07),mask*.58);
	water += vec3(.045,.42,.37)*mask*exp(-abs(visor.y-.18*sin(visor.x*5.+song*4.))*3.6)*.48;
	float contact = pile+.022*wave;
	water += vec3(.11,.47,.45)*exp(-abs(contact-.26)*33.);
	water += vec3(.06,.18,.21)*exp(-pile*2.7)*(.5+.5*cos(contact*21.-song*2.3));
	water += vec3(.44,.85,.72)*ring;
	float lift = smoothstep(77.45,78.74,song)*(1.-smoothstep(79.35,81.2,song));
	float wake = max(0.,song-78.64);
	float crest = exp(-abs(radius-wake*2.24)*9.)*exp(-wake*1.75);
	water += vec3(.85,.49,.085)*lift*(exp(-radius*1.42)+crest);
	ALBEDO = water;
	ALPHA = 1.-smoothstep(12.,33.,length(pos)+.38*wave);
}

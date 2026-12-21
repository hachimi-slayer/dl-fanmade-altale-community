shader_type spatial;
render_mode unshaded;

uniform float song;
uniform float struck = -10.;
varying vec3 point;
varying vec2 cell;
varying vec2 size;
varying float top;

void vertex() {
	point = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	cell = VERTEX.xz;
	size = vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[2].xyz));
	top = NORMAL.y;
}

float dust(vec2 p) {
	vec2 id = floor(p);
	float n = fract(sin(dot(id,vec2(43.2,17.16)))*7812.3);
	vec2 v = fract(p)-.5+.28*vec2(sin(n*132.),cos(n*67.));
	float r = length(v);
	return exp(-r*22.)*(.6+.4*cos(4.*song+178.*n))*step(.3,n);
}

void fragment() {
	vec2 p = (point.xz-vec2(500.,588.))*.8;
	float x = p.x+p.y;
	float y = p.x-p.y;
	float pulse = sin(x*.69-song*.79)+sin(.84*y+.65*x+song*.9)+sin(.47*y+.23*x);
	float dusting = dust(p*.72)+dust(p*1.77)*.78;
	float cloud = exp(-abs(sin(.75*y+.9*sin(.58*x)+.88*sin(song*.79))+.41*pulse)*2.04);
	float morning = smoothstep(90.,95.1,song);
	vec3 bright = mix(vec3(.094,.79,1.),vec3(1.,.51,.23),morning);
	vec3 violet = mix(vec3(.139,.051,.46),vec3(.48,.096,.215),morning);
	vec3 sky = mix(vec3(.021,.075,.224),violet,.52+.36*sin(.8*pulse));
	sky += bright*(cloud*.31+.077*abs(pulse)) + vec3(.89,.95,1.)*dusting;
	float eta = (point.x+point.z)/12.;
	float sweep = song-struck;
	float ember = exp(-abs(eta-struck-sweep*2.25)*9.-3.7*sweep);
	sky += bright*ember*.46;
	vec2 pos = (.5-abs(cell))*size;
	float edge = min(pos.x,pos.y);
	float rim = 1.-smoothstep(.008,.074,edge);
	sky = mix(sky,vec3(.49,.71,.91),rim*.43);
	ALBEDO = mix(bright*.47,sky,step(.7,top));
}

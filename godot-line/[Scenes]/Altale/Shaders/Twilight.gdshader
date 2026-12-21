shader_type spatial;
render_mode unshaded;

uniform float song;
varying vec3 building;
varying vec3 paint;
varying float seed;

void vertex() {
	building = MODEL_MATRIX[3].xyz;
	paint = COLOR.rgb;
	seed = fract((building.x+building.z)*.037+paint.g*1.23);
}

void fragment() {
	float depth = length(VERTEX);
	float h = smoothstep(35.,96.,depth);
	float floorLight = clamp(.58+.36*NORMAL.y+.18*NORMAL.z,.23,1.);
	vec3 pigment = paint*floorLight*vec3(.86,.97,1.21);
	float track = (building.x+building.z)/12.;
	float wave = smoothstep(-.24,.38,song-track+2.25+seed*.49);
	float glow = (.4+.59*wave)*(.68+.29*seed);
	if (paint.r>.78 && paint.g>.42) {
		pigment = mix(vec3(.115,.089,.124),vec3(.76,.426,.179),glow);
	}
	vec3 fog = mix(vec3(.089,.062,.126),vec3(.41,.237,.217),h);
	ALBEDO = mix(pigment,fog,.21+h*.52);
}

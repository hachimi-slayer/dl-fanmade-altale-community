shader_type spatial;
uniform vec3 head;
uniform float song;
uniform vec3 strike;
varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec2 along = vec2(.70710678);
	vec2 delta = pos.xz-head.xz;
	float beat = dot(delta,along);
	float width = dot(delta,vec2(-along.x,along.y));
	float pulse = exp(-abs(beat)*.67-abs(width)*.08);
	float shine = pow(1.-max(0.,dot(VIEW,NORMAL)),3.);
	vec3 metal = COLOR.rgb;
	ROUGHNESS = .54;
	METALLIC = .14;
	vec3 tint = vec3(.95,.47,.12);
	if(song>60. && song<95.){
		tint = vec3(.07,.54,.82);
	}
	ALBEDO = metal;
	EMISSION = metal*(.18+shine*.19)+tint*pulse*(song>94. ? .075 : .23);
	if (song>108.8 && song<122.1 && strike.z>108.) {
		float age = song-strike.z;
		vec2 struck = pos.xz-strike.xy;
		float reach = abs(dot(struck,vec2(-along.x,along.y)));
		float line = abs(dot(struck,along));
		float hit = exp(-line*1.23-abs(reach-24.*age)*.63);
		EMISSION += vec3(.84,.32,.09)*hit;
	}
}

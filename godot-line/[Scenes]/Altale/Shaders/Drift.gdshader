shader_type spatial;
render_mode unshaded;

uniform float song;
uniform vec3 rings[2];
varying vec3 tint;

void vertex() {
	vec2 point = MODEL_MATRIX[3].xz;
	float phase = point.x*2.14 + point.y*.78;
	vec2 drift = .53*vec2(sin(song+phase),cos(.67*song+phase));
	float lift = 0.;
	for (int index=0; index<2; index++) {
		vec2 delta = point+drift-rings[index].xy;
		float age = song-rings[index].z;
		float front = .42+age*(4.38-2.12*age);
		float distance_to_wave = length(delta)-front;
		float wave = smoothstep(.0,.09,age)*(1.-smoothstep(.26,.75,age));
		float wake = wave*(1.-smoothstep(.08,.67,abs(distance_to_wave)));
		drift += delta*wake*.32;
		lift += wake*.19;
	}
	float angle = sin(song*1.27+phase)+lift*3.;
	float cosine = cos(angle);
	float sine = sin(angle);
	VERTEX.xz = mat2(vec2(cosine,sine),vec2(-sine,cosine))*VERTEX.xz;
	vec3 offset = vec3(drift.x,lift+.012*sin(phase+song*3.),drift.y);
	VERTEX += inverse(mat3(MODEL_MATRIX))*offset;
	tint = COLOR.rgb*(.63+.24*sin(phase+song)+lift);
}

void fragment() {
	ALBEDO = tint;
}

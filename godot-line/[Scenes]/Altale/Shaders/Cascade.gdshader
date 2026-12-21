shader_type spatial;
render_mode unshaded;
varying vec2 sheet;
varying float phase;
varying float basin;

void vertex() {
	sheet = vec2(VERTEX.z, .5 - VERTEX.y);
	phase = MODEL_MATRIX[3].y * 1.7;
	basin = abs(MODEL_MATRIX[1].y)<.2 ? VERTEX.x+.5 : -1.;
}

void fragment() {
	float across = sheet.x * 5.46;
	float flow = sheet.y * 5. - TIME * 4.3;
	float stream = sin(across * 4.3 + .6 * sin(across * 2. + phase) + .32 * sin(flow + phase)) + .55 * sin(across * 12.3 + phase);
	float streak = smoothstep(.42, 1.6, stream) * (.5 + .5 * sin(flow * 1.6 + across * 2. + phase));
	float foam = smoothstep(.83, .99, sheet.y + .042 * sin(across * 8. + TIME * 2. + phase));
	float rim = 1. - smoothstep(.0, .12, sheet.y);
	vec3 water = mix(vec3(.016,.069,.108), vec3(.046,.166,.19), .46 + .23 * stream + .21 * sheet.y);
	ALBEDO = water + vec3(.048,.085,.084) * (streak + rim * .55 + foam * 1.6);
	if (basin>=0.) {
		float ripple = sin(basin*14. - TIME*2.5 + sin(across*3. + phase));
		float mist = 1. - smoothstep(.12,.76,basin + .11*sin(across*6. + TIME*1.7) + .08*ripple);
		ALBEDO = mix(vec3(.022,.105,.132),vec3(.109,.242,.261),mist) + vec3(.008,.016,.016)*ripple;
	}
}

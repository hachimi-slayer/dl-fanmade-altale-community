shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform float clock;

void fragment() {
	float ahead = UV2.x - clock;
	float lead = abs(UV2.y);
	float fade = (1.0 - smoothstep(lead - .29, lead, ahead));
	fade *= 1.0 - smoothstep(76.05, 76.3, clock) + smoothstep(84.9, 85.28, clock);
	bool turn = UV2.y < 0.0;
	fade *= turn ? smoothstep(-.05, .015, ahead) : smoothstep(.015, .07, ahead);
	if (fade < .001) {
		discard;
	}
	float edge = abs(UV.x) - .48;
	float feather = clamp(fwidth(UV.x)*.5, .015, .3);
	if (turn) {
		vec2 pos = abs(UV);
		float rim = abs(max(pos.x, pos.y) - .73) - .145;
		edge = max(rim, .32 - min(pos.x, pos.y));
		feather = clamp(length(fwidth(UV))*.37, .012, .15);
	}
	float core = 1.0 - smoothstep(-feather, feather, edge);
	float outline = 1.0 - smoothstep(-feather, feather, edge - (turn ? .10 : .31));
	float accent = turn ? 1.0 - smoothstep(.06, .45, ahead) : 0.0;
	vec3 pearl = mix(vec3(.92, .99, 1.), vec3(1., .81, .31), accent);
	vec3 ink = vec3(.012, .063, .115);
	float daylight = smoothstep(99., 100.5, UV2.x) * (1.0 - smoothstep(121., 123., UV2.x));
	vec3 center = mix(pearl, mix(ink, vec3(.02, .24, .29), accent), daylight);
	ALBEDO = mix(mix(ink, pearl, daylight), center, core);
	ALPHA = fade * outline * mix(.52, turn ? .97 : .82, core);
}

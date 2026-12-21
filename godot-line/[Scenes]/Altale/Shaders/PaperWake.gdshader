shader_type spatial;
render_mode unshaded, depth_draw_never;

uniform float song;
varying vec2 local;
varying vec2 water;
varying float contact;
varying float phase;
varying float style;

void vertex() {
	vec3 center = MODEL_MATRIX[3].xyz;
	contact = smoothstep(1.47,2.48,-center.y-12.);
	VERTEX.y = -14.075-center.y;
	local = VERTEX.xz;
	water = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	phase = song*2.28+COLOR.r*6.283;
	style = COLOR.b;
}

void fragment() {
	vec2 pos = local*2.;
	float ripple = sin((water.x-water.y)*2.3+phase+sin(water.x*3.));
	float glint = sin((water.x+water.y)*5.4-phase+2.2*ripple);
	float along = abs(pos.y);
	float across = abs(pos.x+.052*ripple);
	float contour = across+.13*along+max(0.,along-.33)*.74;
	float shadow = 1.-smoothstep(.23,.59,contour);
	float crest = 1.-smoothstep(.005,.053,abs(contour-.57-.035*ripple));
	float shimmer = smoothstep(.0,.98,glint)*(.59+.41*ripple);
	float reflected = (1.-smoothstep(.32,.72,contour))*(.12+shimmer);
	vec3 light = mix(vec3(1.,.43,.11),vec3(.44,.89,1.),style);
	float shine = crest*(.012+.16*shimmer)+reflected*.17;
	float alpha = shadow*.48+shine;
	ALBEDO = light*shine/max(.001,alpha);
	ALPHA = alpha*contact*(1.-smoothstep(.56,.82,along));
}

float seed2(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
	a += dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}

float starField(vec2 uv, float freq, float t, float pixel) {
	vec2 grid = uv*freq;
	vec2 id = floor(grid);
	float rank = seed2(id);
	vec2 center = .21+.58*vec2(seed2(id+11.1),seed2(id+29.));
	vec2 q = fract(grid)-center;
	float dist = length(q);
	float r = .006+.027*rank*rank;
	float w = max(r,pixel*freq*.53);
	float light = exp(-dist*dist/(w*w))*r/w;
	light += smoothstep(.9,1.,rank)*.18*exp(-dist*9.);
	float pulse = .76+.24*sin(t*1.74+rank*97.);
	return light*pulse*smoothstep(.73,1.,rank);
}

vec3 firmament(vec3 ray, float t, float pixel) {
	vec2 uv = ray.xz/(1.+abs(ray.y));
	float band = abs(dot(ray,vec3(.53,.82,-.25))-.16+.031*sin(17.*uv.x));
	float cloud = exp(-band*6.)*(.73+.17*cos(37.*uv.x+2.*sin(27.*uv.y))+.1*sin(53.*uv.y));
	float horizon = exp(-abs(ray.y)*7.);
	vec3 sky = mix(vec3(.003,.011,.042),vec3(.062,.035,.121),horizon);
	sky += vec3(.055,.048,.137)*cloud;
	sky += vec3(.19,.058,.035)*exp(-abs(ray.y)*17.)*smoothstep(140.,147.,t);
	float stars = starField(uv,29.,t,pixel)+.53*starField(uv,61.,t*.73,pixel);
	stars += (.12+cloud)*starField(uv,113.,t,pixel);
	return sky+vec3(.66,.83,1.)*stars*(1.-.63*horizon);
}

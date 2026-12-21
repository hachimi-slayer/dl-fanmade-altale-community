shader_type spatial;
render_mode unshaded;
#include "Constellations.gdshaderinc"
varying vec3 world;
uniform float song;
uniform vec3 sills;
uniform vec3 sun_center;
uniform float sun_radius;
uniform vec3 rings[2];
uniform float outward;
uniform vec3 lanterns[10];

vec2 wake(vec2 offset, float age, float side, float pixel_width) {
	float radius = length(offset);
	float facing = side*(offset.x-offset.y)*.7071/max(.01,radius);
	float push = smoothstep(-.82,.83,facing);
	float front = .42+age*(4.38-2.12*age);
	float noise = sin(world.x*4.1+world.z*2.3+song*3.)*sin(world.z*5.3-song);
	float dist = radius-front-.15*facing-.046*noise;
	float width = .045+.05*age+.34*pixel_width;
	float crest = exp(-pow(abs(dist)/width,2.));
	float trough = exp(-pow(abs(dist+.12)/(width*1.85),2.));
	float wash = exp(-pow(abs(dist+.23+.42*age)/(width*1.45),2.));
	float fade = smoothstep(.0,.065,age)*(1.-smoothstep(.17,.75,age));
	float shimmer = .68+.32*noise;
	float light = crest*(.23+.77*push)+wash*.38*push;
	return vec2(light*shimmer,trough*push)*fade;
}
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (world.y > -.65) {
		float harbor = smoothstep(sills.x,sills.x+4.,world.z)*(1.-smoothstep(sills.y-4.,sills.y,world.z));
		float drop = max(harbor,smoothstep(sills.z,sills.z+4.,world.z));
		float target = -.075-.545*drop;
		VERTEX.y += (target-world.y)/length(MODEL_MATRIX[1].xyz);
		world.y = target;
	}
}
void fragment() {
	vec2 plane = vec2(world.x - world.z, world.x + world.z) * 0.70710678;
	float shore = plane.y + sin(plane.x * 0.21) * 3.6 + sin(plane.x * 0.69);
	float river_width = 17. + 9.*smoothstep(9.,29.,plane.y)*(1.-smoothstep(70.,92.,plane.y));
	if (world.y > -1.0 && (shore > 343.5 || (plane.y < 110.0 && abs(plane.x - 5.0) > river_width))) discard;
	if (world.y < -1.0 && shore < 1046.0) discard;
	float depth = smoothstep(.15,.6,-world.y);
	float wave = sin(plane.y * 4.1 + sin(plane.x * 0.83 + song) + song * 1.3);
	float swell = sin(plane.y * 1.6 + 0.7 * sin(plane.x * 0.55) - song);
	float chop = .5+.5*sin(plane.x*1.39+sin(plane.y*1.72-song)+song*.7);
	float gloss = pow(max(0.0, wave * swell), 6.0);
	float glow = 1.0 / (1.0 + 0.015 * pow(abs(plane.x - (world.y < -1.0 ? 55.0 : 15.0) + 7.0 * sin(plane.y * 0.035)), 2.0));
	vec3 color = mix(vec3(0.003,0.017,0.043),vec3(0.011,0.083,0.127),glow);
	color += vec3(0.105,0.31,0.36) * gloss * (0.16 + glow) * (.19+.81*chop);
	color += vec3(.002,.012,.014)*chop;
	if (world.y > -1.) color *= mix(vec3(1.),vec3(.45,.56,.72),depth);
	if (plane.y<89. && world.y>-.65) {
		float pool = smoothstep(7.,25.,plane.y)*(1.-smoothstep(67.,86.,plane.y));
		float flow = plane.x + 2.9*sin(.17*plane.y + .56*sin(.57*plane.x)) + 1.7*sin(.25*plane.y);
		float caustic = .5+.5*cos(.45*flow-.35*song+.29*swell);
		color = mix(color,vec3(.014,.124,.155)+vec3(.034,.143,.11)*caustic+.024*chop+.051*gloss,pool);
	}
	if (song>1.45 && song<41.5) {
		vec2 ripple = vec2(0.);
		float pixel_width = length(fwidth(world.xz));
		for (int index=0; index<2; index++) {
			vec3 event = rings[index];
			float age = song-event.z;
			vec2 offset = world.xz-event.xy;
			if (age>=0. && age<.75 && dot(offset,offset)<8.) {
				float side = index==0 ? outward : -outward;
				ripple = max(ripple,wake(offset,age,side,pixel_width)*(index==0 ? 1. : .44));
			}
		}
		color *= 1.-.47*ripple.y;
		color += vec3(.48,.84,.76)*ripple.x;
	}
	if (world.y < -1. && song>120.) {
		vec3 ray = normalize(world-CAMERA_POSITION_WORLD);
		float mirror = smoothstep(121.,126.,song);
		ray.y = abs(ray.y)+(.0018*wave+.002*swell)*(1.-.66*smoothstep(140.,148.,song));
		vec3 sky = firmament(ray,song,1.34/VIEWPORT_SIZE.y);
		color = mix(color,color*.59+sky*(.32+.17*chop),mirror);
	}
	if (world.y < -1. && song>141.) {
		vec2 towards = normalize(sun_center.xz-CAMERA_POSITION_WORLD.xz);
		vec2 pos = world.xz-CAMERA_POSITION_WORLD.xz;
		float spread = 1.8+length(pos)*.14;
		float offset = dot(pos,vec2(-towards.y,towards.x))/spread;
		float shimmer = sin(dot(pos,towards)*7.8+2.6*wave+chop*3.+song*1.4);
		float light = exp(-offset*offset*1.65)*smoothstep(141.,149.,song);
		float broken = smoothstep(.4,.97,shimmer)*chop;
		color += vec3(.76,.32,.105)*light*(.031+broken*.16+gloss*.16);
		float reach = length(sun_center.xz-CAMERA_POSITION_WORLD.xz);
		float travel = reach/max(.1,dot(pos,towards));
		float lateral = offset*spread*travel+wave*.15+swell*.11;
		float altitude = (CAMERA_POSITION_WORLD.y-world.y)*(travel-1.);
		float height = altitude-(sun_center.y-world.y);
		float arc = length(vec2(lateral,height+shimmer*.24))/max(.01,sun_radius);
		float present = smoothstep(143.,145.4,song)*(1.-smoothstep(148.,151.,song)*.87)*step(0.,altitude);
		color *= 1.-.97*present*(1.-smoothstep(.95,1.,arc));
		float echo = exp(-abs(arc-1.)*56.)+.29*exp(-abs(arc-1.)*12.);
		color += vec3(1.,.53,.21)*echo*(.51+.36*broken+.12*gloss)*present;
		float warmth = 0.;
		for(int i=0; i<10; i++) {
			vec3 lamp = lanterns[i];
			vec2 dist = world.xz-lamp.xy;
			if (lamp.z>.0 && dot(dist,dist)<30.) {
				float x = dot(dist,vec2(-towards.y,towards.x))+.13*chop;
				float y = dot(dist,towards)+.86;
				warmth += lamp.z*exp(-x*x*.79-y*y*.216)*(.085+.35*gloss+.37*broken);
			}
		}
		color += warmth*vec3(.94,.39,.112);
	}
	ALBEDO = color;
}

shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, blend_add, depth_draw_never;
uniform float song;
varying vec2 p;
varying float age;
varying float form;
varying float strength;
varying float seed;

void vertex() {
	age = song-INSTANCE_CUSTOM.x;
	form = INSTANCE_CUSTOM.z;
	seed = INSTANCE_CUSTOM.w;
	strength = INSTANCE_CUSTOM.y;
	vec3 hit = MODEL_MATRIX[3].xyz;
	vec3 pos = hit;
	p = VERTEX.xz;
	if (form>1.5) {
		if (age>=0. && age<2.2) {
			p *= 13.;
			pos.xz += p;
			pos.y += .012;
		}
	} else if (age> -1.58 && age<.26) {
		float rate = 1.+.18*seed;
		float along = (p.y+.84)*.46;
		p.y = along;
		float h = max(0.,along-age);
		vec3 dir = MODEL_MATRIX[0].xyz*(10.8+2.9*seed)+vec3(0.,16.8,0.)-MODEL_MATRIX[2].xyz*3.;
		vec3 right = normalize(cross(CAMERA_POSITION_WORLD-hit,dir));
		pos = hit+dir*h*rate+right*p.x*1.3;
		if (form>.5) {
			pos.y = 2.*hit.y-pos.y;
			float dy = CAMERA_POSITION_WORLD.y-hit.y;
			pos = mix(CAMERA_POSITION_WORLD,pos,dy/max(.01,CAMERA_POSITION_WORLD.y-pos.y));
			pos.y = hit.y;
		}
	}
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(pos,1.);
}

void fragment() {
	vec3 tint = mix(vec3(.33,.68,1.),vec3(1.,.62,.29),smoothstep(139.,149.,song)*.76+.14*seed);
	vec3 light = vec3(0.);
	if (form>1.5) {
		float r = length(p);
		float front = (10.4-4.6*smoothstep(141.,143.,song-age))*(1.-exp(-age*1.45));
		float width = max(.043,.7*fwidth(r));
		float edge = exp(-abs(r-front)/(width+.049*age));
		float echo = exp(-abs(r-front*.74)/(width+.1*age));
		float hue = (.73+.27*sin(p.x*2.2+p.y*.9+age*3.));
		float burst = exp(-r*r*.32-3.9*age);
		float sparks = pow(max(0.,cos(atan(p.y,p.x+.001)*11.+2.*r)),8.)*exp(-abs(r-2.8*age)*4.-age*4.);
		float rain = smoothstep(141.,143.,song-age);
		light = tint*((edge+.24*echo)*hue*(.48-.17*rain)*(1.-smoothstep(.05,1.94-.8*rain,age))+burst*.49+sparks);
	} else {
		float x = p.x;
		float y = p.y;
		if (form>.5) {
			x += .032*sin(y*154.+seed+age*103.);
		}
		float body = length(vec2(x,y*14.));
		float head = exp(-body*9.)*3.+exp(-body*3.)*.49;
		float tail = exp(-abs(x)*43.)+.21*exp(-abs(x)*9.);
		tail *= smoothstep(-.01,.012,y)*pow(1.-smoothstep(0.,.84,y),2.);
		float fade = smoothstep(-1.55,-.79,age)*(1.-smoothstep(-.08,.24,age));
		if (song<124.) {
			fade *= form<.5 ? smoothstep(-.66,-.25,age) : 2.;
		}
		light = (tint*(tail+head)+vec3(.7,.79,1.)*exp(-abs(x)*91.)*tail)*fade;
		if (form>.5) {
			light *= (.43+.21*cos(y*214.+age*134.));
		}
	}
	ALBEDO = light*strength;
	ALPHA = 1.;
}

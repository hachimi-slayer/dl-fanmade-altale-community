shader_type canvas_item;
render_mode unshaded;
uniform sampler2D view : hint_screen_texture, repeat_disable, filter_linear;
uniform float song;
uniform vec3 corona;
uniform vec2 dial;
uniform float clockStop;

float bokeh(vec2 p, float seed) {
	vec2 id = floor(p);
	float x = fract(sin(dot(id,vec2(41.3,75.8))+seed)*4534.1);
	vec2 delta = fract(p)-0.5+0.21*vec2(sin(52.*x),cos(38.*x));
	float d = length(delta);
	float r = 0.06+0.16*x;
	return (1.-smoothstep(r*0.61,r+0.04,d))*smoothstep(0.43,0.94,x);
}

void fragment(){
	vec2 uv = SCREEN_UV;
	vec3 base = texture(view,uv).rgb;
	if (song<75.) {
		float submerge = smoothstep(39.,42.3,song)*(1.-smoothstep(64.,74.,song));
		float slope = uv.x+.28*uv.y+.035*sin(song*.54+uv.y);
		float bands = sin(17.*slope+song*.35)+.54*sin(42.*slope-song*.52)+.26*cos(69.*slope+song*.44);
		float shafts = pow(max(0.,.52+.23*bands),3.)*pow(1.-uv.y,1.3);
		vec2 drift = uv*vec2(44.,26.)+vec2(.74*sin(song*.49),song*1.68);
		float dust = bokeh(drift,3.1)*.068+bokeh(drift*1.9,4.7)*.032;
		float shade = smoothstep(.35,.82,length((uv-.5)*vec2(1.22,1.)));
		vec3 light = vec3(.25,.84,.97)*(.38*shafts+dust);
		base += submerge*(light*(1.-base)-base*shade*.38);
		float trench = smoothstep(52.6,55.1,song)*(1.-smoothstep(64.6,67.,song));
		float caustic = slope*31.+.47*sin(uv.y*7.+song*.79)+song*.62;
		float lightwell = pow(.5+.5*cos(caustic+.78*sin(caustic*1.79-song)),5.);
		vec3 haze = vec3(.032,.29,.37)*pow(1.-uv.y,2.)*(.25+.58*lightwell);
		base = mix(base,base*vec3(.81,.99,1.07)+haze+vec3(.08,.46,.52)*dust,trench);
	}
	if (song>144.) {
		vec2 delta = (uv-corona.xy)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.)/max(.001,corona.z);
		float dist = length(delta);
		float phase = smoothstep(144.,148.6,song);
		float coronaLight = exp(-abs(dist-1.)*24.);
		float haze = exp(-abs(dist-1.)*2.8)*smoothstep(.98,1.17,dist);
		vec3 halo = vec3(1.,.48,.19)*(.22*coronaLight+.17*haze);
		base += phase*halo*(1.-smoothstep(.55,.83,uv.y));
	}
	vec2 p = (uv-0.5)*vec2(1.78,1.);
	float sunrise = smoothstep(93.83,94.63,song)*(1.-smoothstep(114.8,121.5,song));
	float flash = smoothstep(93.24,94.07,song)*(1.-smoothstep(94.07,95.23,song));
	float radius = length((uv-dial)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.));
	float age = song-clockStop;
	float wave = age+.065-radius*.10;
	float cut = smoothstep(-.043,.018,wave)*(1.-smoothstep(.54,1.,age));
	float ray = length(p-vec2(0.67+0.16*sin(song),-0.45));
	float sun = exp(-ray*ray*2.6);
	float edge = smoothstep(0.22,0.95,length(p+vec2(0.,-0.12)));
	float b = bokeh(p*3.3+vec2(song*0.15,song*0.45),1.1)+0.72*bokeh(p*6.+vec2(-song*0.23,song*0.74),6.4)+0.43*bokeh(p*11.+vec2(song*0.14,song*0.38),9.4);
	float luma = dot(base,vec3(.24,.64,.12));
	vec3 sepia = mix(vec3(0.108,0.085,0.21),vec3(1.0,0.66,0.39),smoothstep(0.09,0.84,luma));
	vec3 color = mix(base,sepia,0.18*sunrise);
	float rim = smoothstep(.18,.76,luma);
	vec3 headroom = 1.-clamp(color,vec3(0.),vec3(1.));
	color += headroom*sunrise*(sun*(.13+.58*rim)*vec3(.84,.58,.24)+vec3(.18,.085,.14)*edge+vec3(.95,.85,.54)*b*(.022+.31*edge));
	color += headroom*flash*(.063+sun*.43+.31*edge)*vec3(.61,.88,1.);
	vec3 exposure = mix(vec3(.018,.033,.088),vec3(.88,.904,.98),smoothstep(.21,.84,luma));
	float gold = smoothstep(.22,.38,base.g-base.b)*smoothstep(.68,.91,base.r);
	color = mix(color,exposure,cut*.96*(1.-gold));
	if (age>-.12 && age<1.) {
		float ring = exp(-abs(wave)*175.)*(1.-smoothstep(.15,1.2,radius));
		color += vec3(.96,.71,.39)*ring*.41;
		color += vec3(.46,.67,1.)*bokeh(p*33.,6.)*cut*.59*(1.-smoothstep(.12,.37,luma));
	}
	float portrait = smoothstep(76.32,77.59,song)*(1.-smoothstep(82.53,84.66,song));
	float lamp = exp(-dot(p-vec2(.38,-.19),p-vec2(.38,-.19))*3.1);
	vec3 mist = vec3(.012,.039,.078)+vec3(.02,.25,.32)*lamp;
	color += portrait*(mist*(1.-rim)+vec3(.87,.67,.24)*b*(.11+.31*edge));
	color *= 1.-.52*edge*portrait;
	color = max(color,vec3(0.));
	COLOR = vec4(color,1.);
}

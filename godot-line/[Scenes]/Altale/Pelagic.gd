extends RefCounted

const up := Vector3.UP
const quad := [Vector2(0,0),Vector2(0,1),Vector2(1,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]
var surface := SurfaceTool.new()
var random := RandomNumberGenerator.new()

func wing(x: float, d: float, under := false) -> Vector3:
	var u := absf(x)
	var cut := pow(sin(PI*u*9.),2.)*.61*smoothstep(.19,.55,u)
	var front := 6.15-7.8*pow(u,1.53)+.35*exp(-pow((u-.16)*13.,2.))
	var rear := -6.76+4.94*sin(u*2.185)+cut-1.44*pow(u,8.)
	var thickness := pow(maxf(.0,sin(PI*d)),.78)*(.49+1.39*exp(-u*u*17.))*(1.-.67*u)
	var h := u*u*1.04+.35*cos(PI*d)-thickness*.52 if under else u*u*1.04+.35*cos(PI*d)+thickness
	return Vector3(13.4*x,h,lerpf(front,rear,d))

func emit(p: Vector3, u: float, d: float, material: float):
	surface.set_color(Color(u,d,material))
	surface.add_vertex(p)

func mantle():
	for face in 2:
		for i in range(-54,54):
			for j in 19:
				for corner: Vector2 in quad:
					var x := (i+corner.x)/54.
					var d := (j+corner.y)/19.
					emit(wing(x,d,face==1),absf(x),d,.18*face)
	for edge: int in [-1,1]:
		for i in 19:
			for corner: Vector2 in quad:
				var d := (i+corner.y)/19.
				emit(wing(edge,d,corner.x==1.),1.,d,.41)
		for i in 17:
			for corner: Vector2 in quad:
				var t := (i+corner.y)/17.
				var curl := t*PI*.76
				var p := wing(edge*(.115+.086*corner.x),.052)
				p += Vector3(edge*(.62*sin(curl*2.)+.41*t),.58*sin(curl)-t*t,3.56*sin(curl*.7)-.17*t)
				p.x -= (corner.x-.5)*edge*t*.72
				emit(p,t,corner.x,.38)
		for layer in 3:
			var radius: float = [.55,.35,.17][layer]
			var base := wing(edge*.192,.079)+up*(.1+layer*.055)
			for i in 12:
				for n in [i,i+1,-1]:
					var a: float = n*TAU/12.
					var p: Vector3 = base if n<0 else base+Vector3(cos(a),0,sin(a)*.72)*radius
					emit(p,0.,0.,.73+layer*.1)

func streamers():
	for i in range(-3,4):
		var index := absi(i)
		var attach: float = [0.,.086,.36,.76][index]*signi(i)
		var root := wing(attach,.972)-up*.08
		var span: float = [21.,17.,12.,7.][index]
		for j in 54:
			for corner: Vector2 in quad:
				var f := (j+corner.y)/54.
				var w := (.012+.58*pow(1.-f,.64)+.31*pow(sin(f*PI),2.))*(1.-index*.1)
				var center: float = signi(i)*(.6+index*.7)*sin(2.71*f)+sin(f*6.+i*.74)*f*1.29
				var p := root+Vector3(center+(corner.x-.5)*w,-.83*f+sin(PI*f)*.56,-span*f)
				emit(p,f,corner.x,.54+index*.04)

func pearls():
	for j in 310:
		var x := random.randf_range(-.97,.97)
		var d := random.randf_range(.12,.92)
		var size := random.randf_range(.025,.12)
		if j<40:
			x = (-1. if j%2 else 1.)*(.18+.038*floori(j/2.))
			d = .5+.16*cos(x*9.)
			size = .19
		for corner: Vector2 in quad:
			var rel: Vector2 = corner*2.-Vector2.ONE
			var p := wing(x+rel.x*size/13.4,d+rel.y*size/12.)+up*.067
			emit(p,corner.x,corner.y,.97)
	for j in 218:
		var x := random.randf_range(-1.,1.)
		var d := random.randf_range(.0,1.)
		var size := random.randf_range(.034,.108)
		var drift := wing(x,.97)+Vector3(1.21*sin(6.*d+x*5.),-.7-2.43*d,-1.-d*11.7)
		for corner: Vector2 in quad:
			var rel: Vector2 = corner*2.-Vector2.ONE
			emit(drift+Vector3(rel.x,.36*rel.y,rel.y)*size,corner.x,corner.y,.31)

func build() -> ArrayMesh:
	random.seed = 173
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	mantle()
	streamers()
	pearls()
	return surface.commit()

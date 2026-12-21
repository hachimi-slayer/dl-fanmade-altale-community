extends RefCounted

const up := Vector3.UP
const ink := Color("162b43")
const brass := Color("b67645")
const sun := Color("ffd996")
const foam := Color("85f4ec")
const Rail = preload("res://[Scenes]/Altale/CameraRail.gd")
var art: RefCounted
var level: Node3D
var axis: Vector3
var side: Vector3
var speed: float
var halves: Array[Node3D] = []
var wheels: Array[Node3D] = []
var drums: Array[Node3D] = []
var rings: Array[Node3D] = []
var jellies: Array[Node3D] = []
var depths: Array[Vector3] = []
var needles: Array[Node3D] = []
var hinge: Vector3
var gate: Vector3

func at(t: float, x: float, y: float) -> Vector3:
	return Rail.anchor(t,speed)+side*x+up*y

func beam(a: Vector3, b: Vector3, w: float, tint: Color, lit := false):
	var d := b-a
	var basis := Basis(Quaternion(up,d.normalized())).scaled_local(Vector3(w,d.length()+.02,w))
	var key := Vector2i(art.chunk,4 if lit else 0)
	if not art.batches.has(key):
		art.batches[key] = []
	art.batches[key].append([Transform3D(basis,(a+b)*.5),tint])

func part(where := Vector3.ZERO) -> Node3D:
	var node := Node3D.new()
	level.add_child(node)
	art.flush(node)
	node.position = where
	return node

func build(scene: RefCounted):
	art = scene
	level = art.root
	axis = art.ahead
	side = art.side
	speed = level.player.levelData.speed
	sluice()
	musicBox()
	shoal()
	astrolabe()
	art = null

func sluice():
	art.chunk = 9
	gate = level.point(40.38)+axis*4.56
	for edge: int in [-1,1]:
		var outward := side*edge
		var foot := gate+outward*14.7
		art.put(foot-up*6.,Vector3(8.3,24.,6.4),ink,0,PI*.25)
		for pier in 5:
			var p := foot+outward*(pier*3.74+2.)+axis*(pier*pier*.27)
			var h := 3.1+6.7*sin(pier*.78)
			art.put(p-up*(9.-h*.5),Vector3(4.3,h+18.,4.6),Color("2b5057"),0,PI*.25)
			art.put(p+up*h,Vector3(4.4,.49,4.85),brass,0,PI*.25)
		for rail in [-1,1]:
			var top: Vector3 = foot+axis*rail*2.89
			beam(top-up*9,top+up*7.3,.87,brass)
			art.put(top+up*7.4,Vector3(.96,.68,.96),sun,4,PI*.25)
		for n in 6:
			var f := foot-outward*(n*.6+1.54)
			art.put(f-up*7.5,Vector3(.95,19.-n,3.04),Color.WHITE,10,PI*.25)
		var pivot := gate+outward*9.1
		beam(foot+up*6.3-axis*3.81,foot+up*6.3,.82,brass)
		beam(foot+up*6.3,pivot+up*6.3,1.15,ink)
		beam(pivot+up*6.3,foot+up*1.8,.58,brass)
		art.put(pivot-up*6.43,Vector3(1.85,12.7,1.85),ink,11)
		art.put(pivot+up*6.5,Vector3(1.82,.43,1.82),brass,11)
		part()
		var inward := -outward
		art.put(up*2.2,Vector3(1.18,10.4,1.18),ink,11)
		art.put(up*7.6,Vector3(1.49,.53,1.49),brass,11)
		for plank in 12:
			var pos := inward*(plank+.5)*.75+up*2.44
			art.put(pos,Vector3(.73,7.1,.72),Color("854e35") if plank%3 else Color("713e2d"),0,PI*.25)
		for height: float in [.18,5.74]:
			var joint := up*height
			art.put(joint,Vector3(1.51,.91,1.51),brass,11)
			for face: int in [-1,1]:
				var rail := joint+axis*face*.45
				beam(rail,rail+inward*8.94,.49,ink)
				for stud in 5:
					art.put(rail+inward*(.96+stud*1.82)+axis*face*.27,Vector3.ONE*.21,brass,3)
		var latch := inward*8.75
		beam(latch-up,latch+up*6.32,.5,ink)
		beam(latch+up*.48-axis*.47,latch+up*5.45-axis*.47,.11,sun,true)
		for height: float in [.34,5.52]:
			beam(inward*.49+up*height-axis*.52,latch+up*3.-axis*.52,.38,brass)
		art.put(latch+up*3.-axis*.64,Vector3(.55,1.45,.42),brass,0,PI/4)
		var door := part(pivot)
		art.gatePanel(door,inward*4.5+up*2.44,Vector3(9.,7.1,.72))
		halves.append(door)
		for n in 36:
			var a := n*TAU/36.
			var p := (side*cos(a)+up*sin(a))*3.47
			var q := (side*cos(a+TAU/36)+up*sin(a+TAU/36))*3.47
			beam(p,q,.41,brass)
			if n%3==0:
				beam(Vector3.ZERO,p,.18,brass)
				beam(p*.81,p*1.16,.49,ink)
		art.put(Vector3.ZERO,Vector3.ONE*1.21,sun,5)
		wheels.append(part(foot+up*6.3-axis*3.8))

func musicBox():
	art.chunk = 12
	for edge: int in [-1,1]:
		var base := at(51.5,edge*17.8,-7.45)
		for end: int in [-1,1]:
			var rack := base+axis*end*17.4
			beam(rack-up*18.,rack+up*.8,2.63,ink)
			art.put(rack,Vector3(4.,2.,4.),brass,11)
		part()
		for stripe in 32:
			var a := TAU*stripe/32.
			var spoke := (side*cos(a)+up*sin(a))
			beam(spoke*3.2-axis*16.2,spoke*3.2+axis*16.2,.68,Color("6d483c") if stripe%4 else brass)
			for n in 5:
				var p := spoke*3.61+axis*(fmod(n*8.72+stripe*5.32,30.)-15.)
				beam(p-spoke*.17,p+spoke*.5,.29,brass)
			for band: float in [-15.8,-7.9,0.,7.9,15.8]:
				var p := spoke*3.48+axis*band
				var q := (side*cos(a+PI/16.)+up*sin(a+PI/16.))*3.48+axis*band
				beam(p,q,.28,sun if stripe%4==0 else brass,stripe%4==0)
				if absf(band)>15.:
					beam(p-spoke*.32,p+spoke*.63,.55,brass)
		drums.append(part(base))
		for n in 11:
			var stem := base+side*edge*6.+axis*(n-5)*2.76
			var height := 5.8+6.4*(.5+.5*sin(n*.74+edge))
			art.put(stem+up*(height*.5-6.),Vector3(2.15,height+12.,2.15),brass,11)
			art.put(stem+up*height,Vector3(2.47,.31,2.47),sun,11)
			art.put(stem+up*(height+.16),Vector3(1.87,.12,1.87),ink,11)
			art.put(stem+up*(height-1.7),Vector3(2.23,.33,2.23),ink,11)
		part()
	hinge = level.point(46.)-up*5.6
	for i in 2:
		for n in 36:
			var a := TAU*n/36.
			var r := Vector3(sin(a),0,cos(a))
			art.put(r*5.7,Vector3(.59,.49,1.32),brass,0,a)
			if n%6==0:
				beam(Vector3.ZERO,r*5.43,.35,brass)
		art.put(Vector3.ZERO,Vector3(10.9,.29,10.9),ink,8)
		art.put(Vector3.ZERO,Vector3(2.5,.48,2.5),brass,11)
		needles.append(part(hinge+(Vector3.RIGHT if i==0 else Vector3.BACK)*20.7))

func shoal():
	art.chunk = 15
	for i in 11:
		var t := 54.92+i*.93
		var offset := (11.2+2.12*sin(i*2.33))*(-1. if i%3 else 1.)
		if offset<0. and t>55.8 and t<63.5:
			offset -= 19.6
		if offset>0.:
			offset += 3.4
		var place := at(t,offset,-3.3+2.5*cos(i*2.81))
		depths.append(place)
		var color := Color("69588f").lerp(Color("296982"),float(i)/10.)
		var light := Color("ff9fbb").lerp(foam,float(i)/10.)
		art.put(up*.33,Vector3(3.49,2.31,3.49),color.lightened(.22),13)
		art.put(up*.12,Vector3(1.36,.81,1.36),light,5)
		for n in 12:
			var angle := n*PI/6.
			var ray := Vector3(sin(angle),0,cos(angle))
			var p := ray*1.36
			art.put(p+up*.21,Vector3(.19,.16,.19),light,5)
			for j in 9:
				var step := float(j+1)/9.
				var q := ray*(1.36-.76*step+.21*sin(7.*step+n*.45))-up*step*(3.76+1.29*sin(i+n*2.1))+axis*.52*sin(n*1.47+step*5.6)-side*step
				beam(p,q,(.109 if n%2 else .071)*(1.-step*.66),light if n%3==0 else color.lightened(.32),n%3==0)
				p = q
			if n%3==0:
				art.put(p,Vector3(.14,.21,.14),light,5)
		jellies.append(part(place))

func astrolabe():
	art.chunk = 22
	for index in 3:
		var center := at(87.6+index*2.75,[-12.4,13.5,-12.8][index],-10.6)
		var radius: float = [7.6,8.6,5.6][index]
		var paint: Color = [Color("569dbc"),Color("e18456"),Color("9281ca")][index]
		art.put(center,Vector3.ONE*radius*.96,paint,17,0.,.43-index*.65)
		part()
		for band in 3:
			var r := radius*(1.-.18*band)
			for n in 56:
				var a := n*TAU/56.
				var radial := Vector3(sin(a),0,cos(a))
				var p := radial*r
				var q := Vector3(sin(a+TAU/56.),0,cos(a+TAU/56.))*r
				beam(p,q,.23 if band==0 else .14,brass if band!=1 else foam,band==1)
				if band==0:
					beam(p,p+radial*(.88 if n%7==0 else .35),.084,sun,true)
				if n==0 or n==28:
					art.put(p,Vector3.ONE*(1.15-band*.31),sun if n==0 else foam,5)
			rings.append(part(center))


func animate(time: float):
	for i in jellies.size():
		var body := jellies[i]
		body.visible = time>42. and time<76.
		if not body.visible:
			continue
		var phase := time*2.81+i*1.3
		var pulse := .5+.5*sin(phase)
		var age := time-54.92-i*.93
		var ascend := smoothstep(-2.48,1.76,age)
		var approach := 1.-smoothstep(42.5+i*.16,51.4+i*.29,time)
		var lift := 14.8 if i in [0,3,7,9] else (9.6 if i%2 else 5.7)
		var drift := -3.6 if i%3==0 else 4.8
		body.position = depths[i]+up*(ascend*lift-.64*cos(phase)-approach*58.)+side*(sin(phase*.64)+drift*ascend)
		body.rotation = Vector3(.29*cos(phase*.41),.18*time,.18*sin(phase))
		var scale := .97+.42*cos(i*3.23)
		body.scale = Vector3(1.19-.29*pulse,.91+.25*pulse,1.19-.29*pulse)*scale
	var progress := smoothstep(37.62,39.96,time)
	for i in 2:
		var signValue := -1. if i==0 else 1.
		halves[i].rotation.y = -signValue*progress*1.65
		wheels[i].basis = Basis(axis,-signValue*(progress*PI*1.34+.44*smoothstep(37.1,37.82,time)))
		drums[i].basis = Basis(axis,signValue*(time-49.)*1.41)
		needles[i].rotation.y = -.46*(time-41.72)*15.5/5.7
	for i in rings.size():
		var tilt := .56+(i%3)*.87
		rings[i].basis = Basis(up,.26*time+i*1.9)*Basis(Vector3.BACK,tilt)*Basis(up,(.52-.17*(i%3))*time)

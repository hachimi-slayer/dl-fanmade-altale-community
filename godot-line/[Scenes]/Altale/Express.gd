extends RefCounted

const rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const up := Vector3.UP
const ink := Color("1c293e")
const steel := Color("3b5267")
const brass := Color("db9655")
const warm := Color("ffde98")
const claret := Color("963838")
const pitch := 6.36
var path: Array[Vector3] = []
var lengths: Array[float] = []
var crossing := 0.
var train: Node3D
var viaduct := Node3D.new()
var coaches: Array[Node3D] = []
var wheels: Array[Node3D] = []
var rods: Array[Node3D] = []
var smoke: Array[Node3D] = []

func sample(distance: float) -> Vector3:
	var i := clampi(lengths.bsearch(distance),1,path.size()-1)
	return path[i-1].lerp(path[i],(distance-lengths[i-1])/(lengths[i]-lengths[i-1]))

func pose(distance: float, half: float) -> Transform3D:
	var a := sample(distance-half)
	var b := sample(distance+half)
	var z := (a-b).normalized()
	var x := up.cross(z).normalized()
	return Transform3D(Basis(x,z.cross(x),z),(a+b)*.5)

func build(art, parent: Node3D):
	train = parent
	art.root.add_child(viaduct)
	var origin := rail.anchor(100.,art.root.player.levelData.speed)
	var knots := [
		Vector3(-170,-119,-49),Vector3(-120,-78,-27),
		Vector3(-79,-35,-12),Vector3(-50,-14,-8),
		Vector3(-26,-10,-8),Vector3(-10,-11,-12),Vector3(3,-8,-17),
		Vector3(13,4,-19),Vector3(24,16,-17),Vector3(40,21,-11),
		Vector3(55,27,-9),Vector3(72,29,-10),Vector3(95,23,-14),
		Vector3(134,48,-23),Vector3(196,65,-47)]
	for i in range(1,knots.size()-2):
		if knots[i].x==13.:
			crossing = lengths.back()
		for j in 40:
			var u := j/40.
			var a: Vector3 = knots[i]
			var b: Vector3 = knots[i+1]
			var tangents: Vector3 = ((b-knots[i-1])*(1.-u)-(knots[i+2]-a)*u)*(.5*u*(1.-u))
			var p := a.lerp(b,u*u*(3.-2.*u))+tangents
			var pos: Vector3 = origin+art.ahead*p.x+art.side*p.y+up*p.z
			lengths.append(0. if path.is_empty() else lengths.back()+path.back().distance_to(pos))
			path.append(pos)
	buildBridge(art)
	for i in 8:
		var car := Node3D.new()
		train.add_child(car)
		coaches.append(car)
		if i==0:
			engine(art,car)
		else:
			coach(art,i)
		art.flush(car)
	for i in 11:
		var cloud := Node3D.new()
		train.add_child(cloud)
		for j in 3:
			art.put(Vector3(.45*sin(i+j*3.),.25*j,.38*cos(i*4.+j)),Vector3(1.43,1.46,1.51),Color("ffe7cd"),3)
		art.flush(cloud)
		smoke.append(cloud)

func block(art, frame: Transform3D, local: Vector3, size: Vector3, tint: Color, lit := false):
	var key := Vector2i(25,4 if lit else 0)
	if not art.batches.has(key):
		art.batches[key] = []
	art.batches[key].append([Transform3D(frame.basis.scaled_local(size),frame*local),tint])

func buildBridge(art):
	var count := ceili(lengths.back()/1.2)
	var step: float = lengths.back()/count
	for i in count:
		var frame := pose(step*(i+.5),step*.5)
		block(art,frame,Vector3(0,-.52,0),Vector3(3.34,.41,step+.13),ink)
		block(art,frame,Vector3(0,-.24,0),Vector3(3.15,.17,.4),Color("835345"))
		for edge: int in [-1,1]:
			block(art,frame,Vector3(edge*1.02,-.08,0),Vector3(.124,.17,step+.12),brass)
			block(art,frame,Vector3(edge*1.64,-.4,0),Vector3(.11,.09,step+.17),warm,true)
		if i%9==0:
			var post := frame.origin
			art.put(post-up*6.1,Vector3(1.95,11.2,1.95),steel,11)
			art.put(post-up*11.1,Vector3(2.4,.4,2.4),brass,11)
			art.put(post-up*12.,Vector3(2.,1.66,2.),ink,3)
			block(art,frame,Vector3(0,-.98,0),Vector3(4.4,.73,1.5),steel)
			for edge: int in [-1,1]:
				block(art,frame,Vector3(edge*2.,-.42,0),Vector3(.45,1.3,.45),brass)
				block(art,frame,Vector3(edge*2.,.4,0),Vector3(.3,.38,.3),warm,true)
		var x := (i%9+.5)/9.
		var y := 1.12+3.67*pow(2.*x-1.,2.)
		for edge: int in [-1,1]:
			block(art,frame,Vector3(edge*.68,-y*.5-.21,0),Vector3(.27,y-.43,.29),steel)
			var rib := frame*Transform3D(Basis(Vector3.RIGHT,atan((x-.5)*29.36/(step*9.))),Vector3(edge*.68,-y,0))
			block(art,rib,Vector3.ZERO,Vector3(.41,.39,step*1.12/rib.basis.y.dot(frame.basis.y)),brass)
	art.flush(viaduct)

func coach(art, index: int):
	var tone := Color("293f5a") if index in [3,6] else claret
	art.put(Vector3(0,1.98,0),Vector3(2.65,2.35,5.93),tone)
	art.put(Vector3(0,3.18,0),Vector3(2.91,.25,6.08),ink)
	art.put(Vector3(0,3.36,0),Vector3(1.68,.18,5.39),steel)
	art.put(Vector3(0,1.8,-3.14),Vector3(1.41,2.,.72),ink)
	for end: int in [-1,1]:
		art.put(Vector3(0,.53,end*2.05),Vector3(1.08,2.58,1.08),ink,11,0.,PI/2)
		art.put(Vector3(end*1.33,1.38,0),Vector3(.08,.13,5.94),brass)
		art.put(Vector3(end*.82,3.46,0),Vector3(.045,.045,5.43),brass)
		for j in 5:
			var pane := Vector3(1.336*end,2.26,(j-2)*1.1)
			art.put(pane,Vector3(.06,1.03,.81),warm,4)
			art.put(pane+up*.22,Vector3(.093,.07,.85),ink)
			if (j+index)%3==0:
				art.put(pane+Vector3(.04*end,-.28,.11),Vector3(.06,.52,.38),ink,3)
		if index==7:
			art.put(Vector3(end*.92,1.32,3.04),Vector3.ONE*.37,Color("ff6c39"),5)

func engine(art,car: Node3D):
	for j in 3:
		var hub := Node3D.new()
		car.add_child(hub)
		hub.position = Vector3(0,.88,(j-1)*1.83)
		wheels.append(hub)
		art.put(Vector3.ZERO,Vector3(1.76,2.64,1.76),ink,11,0.,PI/2)
		for edge: int in [-1,1]:
			var pivot := Vector3.RIGHT*edge*1.339
			art.put(pivot,Vector3(1.45,.09,1.45),claret,11,0.,PI/2)
			for k in 5:
				block(art,Transform3D(Basis(Vector3.RIGHT,k*PI/5.),pivot+Vector3.RIGHT*edge*.055),Vector3.ZERO,Vector3(.07,1.4,.095),brass)
		art.flush(hub)
	for edge: int in [-1,1]:
		var rod := Node3D.new()
		car.add_child(rod)
		rods.append(rod)
		art.put(Vector3(edge*1.49,.88,0),Vector3(.14,.18,4.04),warm)
		art.flush(rod)
	art.put(up*1.61,Vector3(2.54,.53,6.6),claret)
	art.put(Vector3(0,2.65,1.98),Vector3(2.64,2.53,2.07),claret)
	art.put(Vector3(0,3.94,1.98),Vector3(2.97,.26,2.47),ink)
	for edge: int in [-1,1]:
		art.put(Vector3(edge*1.33,3.04,1.92),Vector3(.08,.94,1.25),warm,4)
	art.put(Vector3(0,2.58,-1.06),Vector3(2.13,4.36,2.13),ink,11,PI/2,PI/2)
	for j in 4:
		art.put(Vector3(0,2.58,.49-j*1.18),Vector3(2.21,.136,2.21),brass,11,PI/2,PI/2)
	art.put(Vector3(0,3.94,-2.2),Vector3(.81,1.43,.81),ink,11)
	art.put(Vector3(0,4.54,-2.2),Vector3(1.17,.36,1.17),brass,11)
	art.put(Vector3(0,2.62,-3.33),Vector3.ONE*.94,warm,5)

func animate(time: float):
	viaduct.visible = time>80. and time<119.
	viaduct.position.y = -164.*pow(1.-smoothstep(84.6,91.8,time),2.)
	train.visible = time>81. and time<115.
	if not train.visible:
		return
	train.position.y = viaduct.position.y
	var distance := crossing+10.85*(time-100.63)+6.*maxf(time-100.,0.)
	for i in coaches.size():
		coaches[i].transform = pose(distance-i*pitch,2.05)
	var angle := -distance/.88
	for hub in wheels:
		hub.rotation.x = angle
	for rod in rods:
		rod.position = Vector3(0,.43*cos(angle),.43*sin(angle))
	for i in smoke.size():
		var f := fposmod(time*.62+i/11.,1.)
		var birth := pose(distance-f*10.7,2.)
		var scale := smoothstep(-17.,-10.,birth.origin.y)
		smoke[i].position = birth*Vector3(.45*sin(i+f*4.),4.65,-2.2)+up*5.7*f*scale
		var rise := smoothstep(0.,.13,f)*(1.-smoothstep(.48,1.,f))
		smoke[i].scale = Vector3.ONE*(.002+rise*(.43+f*.88)*scale)

extends RefCounted

const up := Vector3.UP
const iron := Color("253852")
const wood := Color("874634")
const copper := Color("bb7147")
const ember := Color("ffbc65")
const spray := Color("7ee2ee")
const bone := Color("98b7ac")
const rail = preload("res://[Scenes]/Altale/CameraRail.gd")
var art: RefCounted
var level: Node3D
var side: Vector3
var axis: Vector3
var speed: float
var rng := RandomNumberGenerator.new()
var light := ShaderMaterial.new()
var exposure := ColorRect.new()
var ship: Node3D
const berths := [Vector2(22.5,-9.6),Vector2(25.35,-9.4),Vector2(26.3,7.1)]
var boats: Array[Node3D] = []
var moorings: Array[Vector3] = []
var flock: Array[Node3D] = []
var wings: Array[Node3D] = []
var legs: Array[Node3D] = []
var weights: Array[Node3D] = []
var bells: Array[Node3D] = []
var strikes: Array[float] = []
var hits: Array[float] = []
var winches: Node3D
var reels: Array[Node3D] = []
const reelTilt := -.24
var tracers: Array[Node3D] = []
var cables: Array[PackedVector3Array] = []
var islands: Array[Node3D] = []
var baseLight: DirectionalLight3D

func at(t: float, x: float, h: float) -> Vector3:
	return rail.anchor(t,speed)+side*x+up*h

func beam(a: Vector3,b: Vector3,w: float,tint: Color,lit := false):
	var delta := b-a
	var basis := Basis(Quaternion(up,delta.normalized()))
	var key := Vector2i(art.chunk,4 if lit else 0)
	if not art.batches.has(key):
		art.batches[key] = []
	art.batches[key].append([Transform3D(basis.scaled_local(Vector3(w,delta.length()+w*0.18,w)),(a+b)*0.5),tint])

func part() -> Node3D:
	var node := Node3D.new()
	level.add_child(node)
	art.flush(node)
	return node

func build(scene: RefCounted):
	art = scene
	level = art.root
	axis = art.ahead
	side = art.side
	speed = level.player.levelData.speed
	baseLight = level.get_node("BasicOBJ_Group/Key")
	rng.seed = 791
	light.shader = preload("res://[Scenes]/Altale/Shaders/Dawn.gdshader")
	light.set_shader_parameter("clockStop",art.motion.clockStop)
	exposure.material = light
	exposure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level.add_child(exposure)
	exposure.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	terraces()
	fossil()
	descent()
	makeShip()
	flotilla()
	belfry()
	egrets()
	art = null

func feathers(tip: bool) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var front := Vector3(0,0,.32)
	var rear := Vector3(0,0,-.36)
	for i in 7:
		var t := (i+1)/7.
		var next := Vector3(t*.94,.14*sin(PI*t),.32+.19*t)
		var tail := Vector3(t*.94,-.066*sin(PI*t),-.36+.04*t)
		if tip:
			next = Vector3(t*1.14,-.14*t,.51-.72*t*t)
			tail = Vector3(t*1.14,-.2*t,-.32-.37*sin(t*PI)+.11*t)
		var point := tail.lerp(rear,.5)-Vector3.BACK*.104
		for vertex: Vector3 in [front,rear,next,next,rear,tail,rear,point,tail]:
			surface.set_color(Color("fff9e7") if vertex.z>.05 else Color("c3dbe8").lightened(.045*(i%3)))
			surface.add_vertex(vertex)
		front = next
		rear = tail
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(material)
	return surface.commit()

func egrets():
	var inner := feathers(false)
	var outer := feathers(true)
	var white := Color("fff4db")
	for index in 3:
		art.put(Vector3.ZERO,Vector3(.53,.5,1.27),white,5)
		art.put(Vector3(0,.02,-.52),Vector3(.39,.19,.75),Color("cadbe3"),5)
		beam(Vector3(0,0,.34),Vector3(0,.31,.62),.18,white,true)
		beam(Vector3(0,.31,.62),Vector3(0,.53,.49),.138,white,true)
		beam(Vector3(0,.53,.49),Vector3(0,.68,.8),.13,white,true)
		art.put(Vector3(0,.68,.84),Vector3(.27,.26,.38),white,5)
		art.put(Vector3(0,.66,1.21),Vector3(.076,.081,.57),ember,4)
		var bird := part()
		flock.append(bird)
		var feet := Node3D.new()
		bird.add_child(feet)
		legs.append(feet)
		for signValue in [-1.,1.]:
			var leg := Vector3(.087*signValue,0,-.14)
			beam(leg,leg-up*1.04,.049,iron)
			var shoulder := MeshInstance3D.new()
			shoulder.mesh = inner
			bird.add_child(shoulder)
			var wrist := MeshInstance3D.new()
			wrist.mesh = outer
			wrist.position.x = .94
			shoulder.add_child(wrist)
			wings.append(shoulder)
		art.flush(feet)

func flight(time: float):
	var home := time>115.
	for i in flock.size():
		var bird := flock[i]
		bird.visible = time<29. or time>121.
		if not bird.visible:
			continue
		var age := time-6.55-i*.37
		var lift := 1. if home else smoothstep(-.23,.55,age)
		var phase := time*8.1+i*1.46
		var beat := (.62+.38*cos(time*2.16+i*.48))*lift
		var altitude := .84+smoothstep(0.,2.16,age)*(3.64+i*.31)+.22*cos(phase)*beat
		var yaw := PI*.25
		if home:
			var end := smoothstep(139.,145.,time)
			var t := time+2.12-absf(i-1.)*.39
			var line: Vector3 = level.point(t)
			var arrival := smoothstep(125.,131.8,time)
			var across := -9.4+17.*smoothstep(133.,139.5,time)+3.5*(i-1.)-84.*(1.-smoothstep(121.,129.,time))
			var departure := maxf(0.,time-143.3)
			across += .96*departure*departure
			var vector := axis.lerp(level.finishDirection,end).normalized()
			var normal := vector.cross(up)
			var route := rail.anchor(t,speed).lerp(line,end)
			altitude += (1.-arrival)*35.+smoothstep(144.,151.,time)*(10.+i*.9)
			bird.position = route+normal*across+up*(altitude-12.)+vector*maxf(0.,time-143.)*3.
			yaw = atan2(vector.x,vector.z)-.34*sin(PI*smoothstep(133.,139.5,time))-.76*smoothstep(0.,6.,departure)
		else:
			var nest := 8.15+i*.49
			var start := at(nest,11.8+sin(nest*1.2)*2.7+.55*cos(i*3.),0.)
			var elapsed := maxf(0.,age)
			var lead := elapsed*(1.-exp(-elapsed*1.25))
			var offset := 11.4-2.65*i-6.2*smoothstep(1.,5.,age)
			var goal := at(nest+lead*(1.06+.044*i),offset,0.)
			var exitAge := maxf(0.,time-14.5)
			bird.position = start.lerp(goal,smoothstep(0.,1.5,age))+up*(altitude+2.3*smoothstep(3.8,5.8,age)+16.*smoothstep(6.,10.,age))+side*.7*exitAge*exitAge
			yaw += .48*sin(PI*smoothstep(.18,4.1,age))
		bird.rotation = Vector3(-.12*beat*cos(phase),yaw,.13*sin(time*1.6+i)*lift)
		bird.scale = Vector3.ONE*(.83+.04*(i%3))
		legs[i].rotation.x = lift*1.41
		for j in 2:
			var s := -1. if j==0 else 1.
			var wing := wings[i*2+j]
			var stroke := .14+.93*sin(phase)*beat
			wing.basis = Basis(Vector3.BACK,s*lerpf(.16,stroke,lift)).scaled_local(Vector3(s*(.17+.83*lift),1.,1.))
			wing.get_child(0).rotation.z = lerpf(-2.42,-.23-.42*cos(phase)*beat,lift)

func belfry():
	art.chunk = 28
	var frame := Node3D.new()
	level.add_child(frame)
	var previous := [Vector3.ZERO,Vector3.ZERO]
	for stamp: float in level.stamps:
		if stamp<108. or stamp>121.99 or (not strikes.is_empty() and stamp-strikes.back()<.64):
			continue
		var lane := bells.size()%2
		var edge := 1 if lane else -1
		var height := 2.6+3.2*sin((stamp-108.)*1.12+lane*PI)-smoothstep(112.,115.,stamp)*2.5
		var clearance := 6.6*smoothstep(111.3,113.8,stamp)*(1.-smoothstep(116.,118.4,stamp)) if lane else 0.
		var pivot := at(stamp,edge*(11.6+clearance+1.1*cos(stamp)),height)
		if previous[lane]!=Vector3.ZERO:
			beam(previous[lane],pivot,.37,iron)
			beam(previous[lane]+up*.28,pivot+up*.28,.075,ember,true)
			beam(previous[lane]+up*1.4,pivot+up*1.4,.065,copper)
		previous[lane] = pivot
		beam(pivot-up*.45,pivot+up*1.56,.22,copper)
		art.put(pivot+up*1.59,Vector3.ONE*.38,ember,5)
		if bells.size()%8<2 and stamp>109.:
			var mast := pivot+side*edge*2.3
			beam(mast-up*14.,mast+up*2.,1.14,iron)
			beam(mast,pivot,.57,copper)
			beam(mast-up*3.1,pivot,.34,copper)
			art.put(mast+up*2.2,Vector3(2.2,2.25,2.2),copper,3)
			art.put(mast-up*14.,Vector3(1.99,1.32,1.99),copper,11)
			art.put(mast-up*14.81,Vector3(1.16,1.39,1.16),ember,5)
		art.flush(frame)
		var length := 3.1+1.7*sin(stamp*2.4)
		var radius := .78+.44*(1.-sin(stamp*1.52))
		var lip := -up*(length+radius*1.8)
		beam(Vector3.ZERO,-up*length,.09,ember,true)
		art.put(-up*length,Vector3.ONE*.47,copper,3)
		art.put(lip+up*radius,Vector3(1.52,1.86,1.52)*radius,iron,2)
		art.put(lip+up*radius*1.74,Vector3(1.6,.78,1.6)*radius,copper,3)
		art.put(lip+up*.26,Vector3(1.97,.54,1.97)*radius,copper,2)
		art.put(lip,Vector3(2.08,.13,2.08)*radius,ember,2)
		art.put(lip-up*.32,Vector3.ONE*.65,ember,5)
		for groove in 8:
			var angle := groove*PI*.25
			var radial := Vector3(sin(angle),0,cos(angle))
			beam(lip+radial*.71*radius+up*.4,lip+radial*.71*radius+up*radius*1.45,.064,copper)
		var bell := part()
		bell.position = pivot
		bells.append(bell)
		strikes.append(stamp)
		hits.append(-100.)

func strike(time: float):
	var nearest := -1
	var gap := .38
	for i in strikes.size():
		var delta := absf(time-strikes[i])
		if delta<gap and time-hits[i]>.42:
			nearest = i
			gap = delta
	if nearest>=0:
		hits[nearest] = time

func terraces():
	for index in [0,1,2]:
		var t: float = [7.8,18.1,31.4][index]
		var signValue := -1 if index in [0,1,4] else 1
		var pos := at(t,signValue*14.7,0)
		art.chunk = int(t/4)
		for ledge in 3:
			var summit := pos+side*signValue*ledge*3.8+up*(4.7+ledge*4.9)
			for stone in range(-4,5):
				var height := rng.randf_range(-1.3,0.0) if absi(stone)>1 else -0.2
				var tip := summit+axis*stone*2.61+side*signValue*absi(stone)*0.81+up*height
				art.put(tip-up*11,Vector3(5.6,22,4.8),Color("204355").lightened(rng.randf_range(0,.08)),2)
				art.put(tip,Vector3(5.7,.59,4.85),Color("336352"),2)
				if abs(stone)>=2:
					art.pine(tip,rng.randf_range(3,7.5))
			var basinWidth := 3.3 if ledge==2 else 2.3
			var basin := summit-side*signValue*(2.75-basinWidth*.5)+up*.27
			art.put(basin,Vector3(basinWidth,.14,5.46),Color.WHITE,10,PI/4+(PI if signValue<0 else 0.))
			var lip := summit-side*signValue*2.65+up*.33
			var drop := 4.97 if ledge>0 else 5.16
			var run := 1.65
			var foot := lip-up*drop-side*signValue*run
			art.put((lip+foot)*.5,Vector3(.32,Vector2(drop,run).length(),5.46),Color.WHITE,10,PI/4,-signValue*atan(run/drop))
			if ledge==2 and index==2:
				art.house(summit+axis*5.8+side*signValue*2)
		art.flush(level)

func fossil():
	art.chunk = 15
	var spine := Vector3.ZERO
	for rib in 24:
		var f := rib/23.0
		var pos := at(54.4+f*12.9,17.7+2.8*sin(f*TAU),-6.8+6.1*cos(f*TAU))
		var r := 1.9+5.8*sin(f*PI)
		art.put(pos,Vector3(2,1.7,2.7),bone,2,PI/4)
		if rib>0:
			beam(spine,pos,.83,bone)
		spine = pos
		for signValue: int in [-1,1]:
			var prev := pos
			for step in range(1,9):
				var angle := step*0.31
				var next := pos+side*signValue*sin(angle)*r*.79+up*(1-cos(angle))*r*.81+axis*step*.18
				beam(prev,next,.53-step*.038,bone)
				prev = next
			art.put(prev,Vector3.ONE*.23,spray,5)
	art.flush(level)
	art.chunk = 12
	for index in 2:
		var pivot := at(42.8+index*.62,(-1 if index%2==0 else 1)*16.6,12)
		beam(pivot,pivot-up*26,1.26,iron)
		beam(pivot-axis*4,pivot+axis*4,.64,copper)
		art.flush(level)
		beam(Vector3.ZERO,-up*10,.18,copper)
		for step in 32:
			var angle := step*TAU/32
			var tip := -up*10+(axis*cos(angle)+up*sin(angle))*2.36
			art.put(tip,Vector3.ONE*.52,ember if step%4==0 else copper,5 if step%4==0 else 3)
		var pendulum := part()
		pendulum.position = pivot-side*signf((pivot-rail.anchor(43.4+index*3.8,speed)).dot(side))*1.3
		pendulum.position.y -= 4
		weights.append(pendulum)

func reel(radius: float) -> Node3D:
	var rim := Color("508e95")
	var depth := -axis
	for face: int in [-1,1]:
		var center := depth*face*1.24
		for segment in 32:
			var angle := segment*TAU/32.
			var radial := side*cos(angle)+up*sin(angle)
			var next := side*cos(angle+TAU/32.)+up*sin(angle+TAU/32.)
			beam(center+radial*radius,center+next*radius,.44,rim)
			beam(center+radial*(radius-.38),center+next*(radius-.38),.14,copper)
			if segment%4==0:
				beam(center,center+radial*(radius-.45),.41,iron)
				art.put(center+radial*(radius-.68)+depth*face*.23,Vector3.ONE*.26,ember,5)
	for band in 11:
		var diameter := radius*1.34
		art.put(depth*(band-5)*.21,Vector3(diameter,.206,diameter),copper if band%3 else ember,11,-PI/4,PI/2)
	art.put(Vector3.ZERO,Vector3(2.54,3.1,2.54),iron,11,-PI/4,PI/2)
	art.put(depth*1.66,Vector3(1.95,.25,1.95),copper,2,-PI/4,PI/2)
	art.put(depth*1.85,Vector3(.78,.19,.78),spray,14,-PI/4,PI/2)
	var wheel := part()
	wheel.reparent(winches)
	return wheel

func descent():
	art.chunk = 18
	winches = Node3D.new()
	level.add_child(winches)
	for index in 2:
		var outward := side*(-1 if index==0 else 1)
		var center := at(68.85,-15.8,-8.) if index==0 else at(71.17,14.4,-8.9)
		var radius := 5.7 if index==0 else 4.35
		var wheel := reel(radius)
		wheel.position = center
		reels.append(wheel)
		var tilt := Basis(side,reelTilt)
		var mount := center+tilt*axis*2.48
		beam(center,mount,1.25,copper)
		for edge: int in [-1,1]:
			var foot := mount+side*edge*radius*.74-up*(radius+1.)
			beam(mount,foot,.92,iron)
			beam(foot,foot-up*25.,1.32,iron)
			art.put(foot,Vector3(1.68,.75,1.68),copper,11)
		art.put(mount-up*(radius+1.),Vector3(radius*1.9,1.1,2.7),iron,0,PI/4)
		var thread := center+tilt*up*radius*.67
		var pulley := thread-outward*(radius+1.78)
		var catch: Vector3 = level.sceneArt.motion.doorCenter+outward*8.4+up*5.6-axis*1.98
		beam(pulley,mount-up*radius,.46,iron)
		art.put(pulley,Vector3(1.4,1.16,1.4),copper,11,-PI/4,PI/2)
		art.put(pulley,Vector3(.59,1.26,.59),spray,14,-PI/4,PI/2)
		beam(thread,pulley,.095,ember,true)
		beam(pulley,catch,.095,ember,true)
		var frame := part()
		frame.reparent(winches)
		cables.append(PackedVector3Array([thread,pulley,catch]))
		art.put(Vector3.ZERO,Vector3.ONE*.46,ember,5)
		var tracer := part()
		tracer.reparent(winches)
		tracers.append(tracer)
	for index in 2:
		var radius := 5.4+index%3*1.6
		for step in 18:
			var angle := TAU*step/18
			var pos := Vector3(sin(angle),0,cos(angle))*radius*.75
			var h := rng.randf_range(3,10)
			art.put(pos-up*h*.5,Vector3(3.6,h,3.8),iron,2)
			art.put(pos-up*h,Vector3(.13,2.6,.13),ember,4)
		art.put(-up*.45,Vector3(radius*2,.93,radius*2),Color("386856"),2)
		for tree in 7:
			var angle := tree*.52
			art.pine(Vector3(cos(angle),0,sin(angle))*radius*.71,rng.randf_range(3.8,8))
		if index%2:
			art.house(Vector3.ZERO)
		else:
			art.put(up*4,Vector3(4.6,8,4.6),iron,2)
			art.put(up*8.6,Vector3(4.2,1.3,4.2),ember,4)
			art.put(up*11,Vector3(6.1,4.2,6.1),copper,1)
			for rib in 8:
				var angle := rib*TAU/8
				var foot := Vector3(sin(angle),0,cos(angle))*3.14
				beam(foot,up*7.9+foot*.82,.33,copper)
		islands.append(part())

func makeShip():
	art.chunk = 22
	for step in range(-14,15):
		var f := step/14.0
		var pos := Vector3(0,1.9*f*f,step*.99)
		var w := 6.8*(1-f*f)+.51
		art.put(pos-up,Vector3(w,2.2,1.06),wood,0)
		art.put(pos,Vector3(w+.22,.4,1.08),copper)
		for edge: int in [-1,1]:
			art.put(pos+Vector3(edge*w*.5,-.64,0),Vector3(.16,.31,.66),ember,4)
			art.put(pos+Vector3(edge*w*.48,.38,0),Vector3(.12,.89,.14),iron)
	for mast in range(-1,2):
		var top := 15-absf(mast)*4.5
		var foot := Vector3(0,0,mast*8)
		beam(foot,foot+up*top,.27,iron)
		for end: int in [-1,1]:
			beam(foot+up*top,foot+Vector3(end*2.9,0,0),.053,iron)
		for tier in 3:
			var height := (top-2.4)/3
			var yard := foot+up*(top-1.35-height*tier)
			var width := 5.7+tier*1.63
			beam(yard-Vector3.RIGHT*width*.56,yard+Vector3.RIGHT*width*.56,.14,copper)
			for strip in 10:
				var f := strip*.1
				var bow := sin(f*PI)*1.16
				var pos := yard-up*height*f+Vector3.BACK*bow
				art.put(pos,Vector3(width+f*.7,height*.127,.33),Color("ffca83") if strip in [1,8] else Color("fff5cd"),0)
		art.put(foot+up*top+Vector3.FORWARD*1.32,Vector3(.15,.83,2.7),Color("ef7944"),4)
	for index in 38:
		var p := Vector3(rng.randf_range(-3,3),rng.randf_range(-6,-2.4),rng.randf_range(-13,10))
		beam(p,p-Vector3.BACK*rng.randf_range(1,8),.055,ember,true)
	ship = part()

func flotilla():
	art.chunk = 6
	var sills: Vector3 = art.lake.get_shader_parameter("sills")
	for index in berths.size():
		var berth: Vector2 = berths[index]
		var anchor := at(berth.x,berth.y,0.)
		anchor.y = .015-.545*smoothstep(sills.x,sills.x+4.,anchor.z)*(1.-smoothstep(sills.y-4.,sills.y,anchor.z))
		moorings.append(anchor)
		for segment in range(-5,6):
			var pos := Vector3(0,segment*segment*.014,segment*.47)
			var width := 1.67-segment*segment*.048
			art.put(pos,Vector3(width,.41,.49),wood)
			for edge: int in [-1,1]:
				art.put(pos+Vector3(edge*width*.45,.24,0),Vector3(.14,.24,.5),copper)
		for bench in [-1.,1.]:
			art.put(Vector3(0,.31,bench*1.08),Vector3(1.43,.095,.27),copper)
		if index!=0:
			beam(Vector3.ZERO,up*3.72,.087,iron)
			beam(up*3.5-Vector3.RIGHT*.96,up*3.5+Vector3.RIGHT*.96,.066,wood)
			for panel in 6:
				var fraction := panel/6.
				art.put(Vector3(0,3.28-fraction*2.24,.1+.22*sin(fraction*PI)),Vector3(1.61+.17*fraction,.39,.13),Color("ebd0a2") if index==1 else Color("b57851"))
		art.put(Vector3(0,.71,2.05),Vector3(.24,.43,.24),ember,5)
		boats.append(part())

func animate(time: float):
	flight(time)
	for index in bells.size():
		var age := time-strikes[index]
		var bell := bells[index]
		bell.visible = time>93. and time<139.
		if bell.visible:
			var contact := maxf(0.,time-hits[index]-.08)
			var swing := sin(contact*7.)*exp(-contact*1.4)
			var lift := smoothstep(-3.7,-1.45,age)
			bell.basis = Basis(axis,(-1 if index%2 else 1)*(.52*swing+1.32*(1.-lift)))
			bell.scale = Vector3.ONE*maxf(.001,lift)
	var portrait := smoothstep(76.32,77.59,time)*(1.-smoothstep(82.53,84.66,time))
	exposure.visible = portrait>0 or time>39. and time<74. or time>93.2 and time<121.6 or time>144.
	if exposure.visible:
		light.set_shader_parameter("song",time)
	var day := smoothstep(93.6,94.5,time)*(1-smoothstep(115,122,time))
	baseLight.light_color = Color(.72,.87,1).lerp(Color("ffddac"),day)
	baseLight.light_energy = .66+day*.62
	level.sceneArt.env.fog_density = .0055-.0029*day+.016*portrait
	level.sceneArt.env.fog_light_energy = .8+.08*day
	winches.visible = time>36. and time<85.
	if winches.visible:
		for index in reels.size():
			var pull := smoothstep(67.4+index*1.19,72.5,time)
			var unlock: float = level.sceneArt.motion.unlockedAt
			var age := time-unlock if unlock>=0. else 0.
			var turn := pull*TAU*.62+smoothstep(.03,1.62,age)*2.23
			turn += .076*sin(10.*(age-1.54))*exp(-4.*(age-1.54)) if age>1.54 else 0.
			reels[index].basis = Basis(side,reelTilt)*Basis(axis,turn*(1. if index==0 else -1.))
			var strand := cables[index]
			var cursor := smoothstep(69.1+index*1.27,72.47,time)
			var elbow := strand[0].distance_to(strand[1])/(strand[0].distance_to(strand[1])+strand[1].distance_to(strand[2]))
			tracers[index].position = strand[0].lerp(strand[1],cursor/elbow) if cursor<elbow else strand[1].lerp(strand[2],(cursor-elbow)/(1.-elbow))
			tracers[index].scale = Vector3.ONE*(.01+sin(cursor*PI))
	for index in islands.size():
		var island := islands[index]
		var altitude := smoothstep(81+index*.72,92.6+index*.61,time)
		island.position = at(84+index*1.84,(18+index%3*3.3)*(-1 if index%2 else 1),6-index%3*6-25*altitude)
		if index==0:
			island.position += side*7+axis*4
		island.position.y -= 7
		island.rotation.y = index*2.47
		island.visible = time>52. and time<113.
	for index in weights.size():
		weights[index].basis = Basis(side,.69*sin(time*PI+index*1.4))
	ship.visible = time>66. and time<110.
	if ship.visible:
		var p := smoothstep(79,96,time)
		var homeward := maxf(0.,time-91.2)
		ship.position = at(87.2+6.4*p,lerpf(-29,35,p)+.83*homeward*homeward,-33.4+3*sin(time*.69))
		ship.scale = Vector3.ONE*maxf(.001,smoothstep(77.7,84.,time))
		ship.rotation = Vector3(.04*sin(time),-PI*.21,.13*sin(time*.86))
	for index in boats.size():
		var vessel := boats[index]
		var phase := time*.32+index*2.48
		vessel.position = moorings[index]+axis*.24*sin(phase)+side*.09*cos(phase)+up*.055*sin(time*2.+index)
		vessel.visible = time>7. and time<49.
		vessel.scale = Vector3.ONE*(.79 if index==0 else .94)
		vessel.rotation = Vector3(.034*sin(time*2+index),PI*.25+.094*sin(phase),.053*cos(phase*3))

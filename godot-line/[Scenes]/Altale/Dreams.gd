extends RefCounted

const Rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const up := Vector3.UP
const ink := Color("121635")
const night := Color("302244")
const brass := Color("c97942")
const warm := Color("ffb858")
const ivory := Color("fff3c9")
const cold := Color("4de6e0")
const eclipseRadius := 11.25
var level: Node3D
var art: RefCounted
var axis: Vector3
var side: Vector3
var dials: Array[Node3D] = []
var city := preload("res://[Scenes]/Altale/Arcades.gd").new()
var swimmer := MeshInstance3D.new()
var skin := ShaderMaterial.new()
var stars := preload("res://[Scenes]/Altale/Starfall.gd").new()
var wishes := preload("res://[Scenes]/Altale/Wishes.gd").new()
var eclipse: Array[Node3D] = []
var astrolabe := ShaderMaterial.new()
var rng := RandomNumberGenerator.new()
var speed: float
const inlets := [
	Vector4(17.01,-1.54,17.56,1.05),
	Vector4(18.54,2.1,19.12,-1.31),
	Vector4(20.13,-1.51,20.79,1.53)
]
var carp: Array[Node3D] = []
var splashes: Array[Node3D] = []

func part() -> Node3D:
	var node := Node3D.new()
	level.add_child(node)
	art.flush(node)
	return node

func build(scene: RefCounted):
	art = scene
	level = scene.root
	speed = level.player.levelData.speed
	axis = scene.ahead
	side = scene.side
	rng.seed = 52
	makeCarp()
	makeDials()
	makeRay()
	makeFold()
	makeEclipse()
	stars.build(scene)
	wishes.build(scene)
	art = null

func makeCarp():
	for fish in inlets.size()*2:
		var pigment := Color("fa6931") if fish%3 else Color("ffb142")
		for slice in 20:
			var t := slice/19.0
			var width := 0.39+1.5*pow(sin(t*PI),0.79)*(1.35-t)
			var pos := Vector3(0,0,3.7-t*7.4)
			var patch := sin(slice*0.88+fish*1.3)+0.28*cos(slice*0.41)
			var tint := pigment if patch>0.1 else Color("ffebd3")
			art.put(pos,Vector3(width,width*0.86,1.23),tint,5)
			if slice>4 and slice<15:
				art.put(pos+up*width*0.46,Vector3(0.1,0.53,0.72),warm,5)
		for signValue: int in [-1,1]:
			art.put(Vector3(0.69*signValue,0.28,2.56),Vector3.ONE*0.32,ink,3)
			art.put(Vector3(0.71*signValue,0.39,2.62),Vector3.ONE*0.134,ivory,5)
			art.put(Vector3(signValue*1.24,0,0.23),Vector3(0.86,0.14,2.45),pigment,5,-signValue*0.74)
			art.put(Vector3(signValue*0.69,0,-4.45),Vector3(0.79,0.12,2.84),ivory,5,-signValue*0.63)
			for plume in 5:
				var tip := Vector3(signValue*(1.41+0.27*plume),0,-5.3-plume*0.31)
				art.put(tip,Vector3(0.11,0.09,0.58),pigment,5,-signValue*0.68)
		carp.append(part())
		for spark in 54:
			var angle := rng.randf_range(0,TAU)
			var radius := rng.randf_range(1.4,3.6)
			var pos := Vector3(sin(angle)*radius,rng.randf_range(0,3),cos(angle)*radius)
			var height := rng.randf_range(.16,.56)
			if spark%4==0:
				art.put(pos,Vector3(.11,height,.11),ivory if spark%5==0 else cold,5,angle,.32)
		splashes.append(part())

func flight(index: int) -> Vector4:
	var lane: Vector4 = inlets[index/2]
	if index%2==1:
		lane += Vector4(-.08,.3,.078,-.25)
	return lane

func leap(time: float, _center: Vector3):
	for index in carp.size():
		var lane := flight(index)
		var start := lane.x-1.21+.22*(index%2)
		var duration := .68+.06*sin(index*2.71)
		var phase := (time-start)/duration
		var body := carp[index]
		var spray := splashes[index]
		body.visible = phase>-.28 and phase<1.32
		spray.visible = false
		if phase<-.28 or phase>1.85:
			continue
		var launch := Rail.anchor(lane.x,speed)+side*lane.y
		var travel := Rail.anchor(lane.z,speed)+side*lane.w-launch
		launch += travel*.19
		travel *= .62
		var height := .72+.17*sin(index*1.72)
		if body.visible:
			body.position = launch+travel*phase+up*(4*height*phase*(1-phase)-.085)
			body.rotation = Vector3(-atan2(4*height*(1-2*phase),travel.length()),atan2(travel.x,travel.z)+.1*sin(phase*TAU),.15*sin(phase*PI))
			var surface := smoothstep(-.26,-.09,phase)*(1.-smoothstep(1.09,1.29,phase))
			body.scale = Vector3.ONE*maxf(.001,(.083-.017*(index%2))*surface)
		var impact := 1 if phase>.55 else 0
		var stamp := start+duration*impact
		var progress := (time-stamp)/.44
		if progress>=0 and progress<1:
			spray.visible = true
			spray.position = launch+travel*impact-up*.08
			spray.scale = Vector3(.03+.09*progress,.11*sin(progress*PI)+.001,.03+.09*progress)

func ring(radius: float, width: float, height: float, color: Color, count := 96):
	for index in count:
		var angle := index*TAU/count
		var pos := Vector3(sin(angle)*radius,height,cos(angle)*radius)
		art.put(pos,Vector3(TAU*radius/count*1.02,0.11,width),color,4,angle)

func makeDials():
	var origin: Vector3 = level.point(46.)
	for offset in [Vector3(0,0,0),Vector3(-16,-0.6,-15),Vector3(18,-0.35,8)]:
		var radius := 15.5 if offset.x==0 else 6.8
		art.put(-up*0.42,Vector3(radius*1.94,0.57,radius*1.94),ink,8)
		ring(radius*0.90,0.24,0,warm)
		ring(radius*0.83,0.06,0,cold)
		ring(radius*0.56,0.12,0,brass)
		ring(radius*0.29,0.24,0,warm)
		ring(radius*0.25,0.04,0,ivory)
		for index in 60:
			var angle := index*TAU/60
			var ray := Vector3(sin(angle),0,cos(angle))
			art.put(ray*radius*0.95-up*0.26,Vector3(radius*0.074,0.49,radius*0.105),brass,0,angle)
			art.put(ray*radius*0.75,Vector3(0.16,0.1,radius*(0.12 if index%5==0 else 0.04)),ivory if index%5==0 else warm,4,angle)
			if index%5==0:
				art.put(ray*radius*0.42,Vector3(0.38,0.2,radius*0.25),brass,0,angle)
				art.put(ray*radius*0.625,Vector3.ONE*0.48,cold,4,angle+PI/4)
		if offset.x==0:
			art.put(up*.39,Vector3(3.7,.88,3.7),brass,8)
		var dial := part()
		dial.position = origin+side*offset.x+axis*offset.z+up*(offset.y-5.42)
		dials.append(dial)

func makeRay():
	skin.shader = preload("res://[Scenes]/Altale/Shaders/Ray.gdshader")
	swimmer.mesh = preload("res://[Scenes]/Altale/Pelagic.gd").new().build()
	swimmer.extra_cull_margin = 7.
	swimmer.material_override = skin
	swimmer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(swimmer)

func makeFold():
	city.build(art)

func makeEclipse():
	var sun := MeshInstance3D.new()
	var face := PlaneMesh.new()
	face.size = Vector2.ONE*40.
	sun.mesh = face
	astrolabe.shader = preload("res://[Scenes]/Altale/Shaders/Astrolabe.gdshader")
	astrolabe.set_shader_parameter("rim_radius",eclipseRadius)
	sun.material_override = astrolabe
	sun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(sun)
	eclipse.append(sun)

func animate(time: float, center: Vector3, stageTime: float):
	leap(time,center)
	for index in dials.size():
		dials[index].rotation.y = maxf(0,time-41.72)*smoothstep(41.72,42.44,time)*(.46 if index==0 else -.82)
	swimmer.visible = time>49. and time<71.
	if swimmer.visible:
		var arrival := 1.-smoothstep(50.6,56.72,time)
		var depart := maxf(0.,time-62.24)
		var bank := smoothstep(55.4,59.5,time)-smoothstep(60.1,63.72,time)
		var ahead := -2.4+9.8*bank+10.6*smoothstep(60.,64.,time)-66.*arrival-1.72*depart*depart
		var across := -1.4-17.42*bank-4.11*depart*depart-4.53*smoothstep(60.6,62.4,time)
		var rise := smoothstep(62.,64.45,time)
		swimmer.position = center+axis*ahead+side*across-up*(11.54-3.14*bank+7.4*arrival-3.7*rise)
		var yaw := .63*smoothstep(54.,57.4,time)-1.55*smoothstep(57.4,61.5,time)+2.42*smoothstep(61.53,64.54,time)
		swimmer.rotation = Vector3(.11*sin(time*1.2),PI/4+yaw,.27*sin((time-55.)*1.19)-.36*sin(PI*rise))
		skin.set_shader_parameter("depth",smoothstep(64.7,67.1,time))
		skin.set_shader_parameter("clock",time)
	city.animate(stageTime)
	wishes.animate(time,level.treasure.bag)
	stars.animate(time)
	var sun := eclipse[0]
	sun.visible = time>119.
	if sun.visible:
		var finish: Vector3 = level.finishDirection
		var altitude := lerpf(-14.1,-1.8,smoothstep(147.32,150.96,time))
		sun.position = level.point(level.finishTime)+finish*27.+up*altitude
		sun.basis = Basis(finish.cross(up),PI/2)*Basis(up,(time-152.)*-.038)
		sun.scale = Vector3.ONE*(.65+.46*smoothstep(142.,152.,time))
		astrolabe.set_shader_parameter("clock",time-152.)

extends RefCounted

const shell := Color("6ebbb9")
const enamel := Color("b5e2cf")
const joint := Color("162737")
const copper := Color("bf8145")
const gold := Color("ffe5a0")
const up := Vector3.UP
const mooringTime := 78.65
const mooringOffset := Vector2(14,2)
var level: Node3D
var rig := Node3D.new()
var jetty := Node3D.new()
var head := Node3D.new()
var torso := Node3D.new()
var helmet := ShaderMaterial.new()
var pool := ShaderMaterial.new()
var symbol := ShaderMaterial.new()
var key := MeshInstance3D.new()
var water := MeshInstance3D.new()
var glow := OmniLight3D.new()
var starlight := OmniLight3D.new()
var star := MeshInstance3D.new()
var tackle := Node3D.new()
var beacon: MeshInstance3D
var aerial: MeshInstance3D
var arms: Array[MeshInstance3D] = []
var wrists: Array[Node3D] = []
var pole: Array[MeshInstance3D] = []
var line: Array[MeshInstance3D] = []
var dust := MultiMeshInstance3D.new()
var seeds := PackedVector3Array()
var materials := {}
var hook: Vector3
var closeup := false
var flight := 0.0

func metal(tint: Color) -> StandardMaterial3D:
	if not materials.has(tint):
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.metallic = .38
		material.roughness = .36
		material.emission_enabled = true
		material.emission = tint
		material.emission_energy_multiplier = 1.5 if tint==gold else .13
		materials[tint] = material
	return materials[tint]

func piece(parent: Node3D, pos: Vector3, size: Vector3, tint: Color, form := 0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if form==1:
		var sphere := SphereMesh.new()
		sphere.radial_segments = 32
		sphere.rings = 16
		node.mesh = sphere
	elif form==2:
		var barrel := CylinderMesh.new()
		barrel.height = 1
		barrel.radial_segments = 24
		node.mesh = barrel
	else:
		node.mesh = BoxMesh.new()
	node.material_override = metal(tint)
	node.position = pos
	node.scale = size
	parent.add_child(node)
	return node

func link(node: MeshInstance3D, start: Vector3, end: Vector3, width: float):
	var span := end-start
	node.position = (start+end)*.5
	node.basis = Basis(Quaternion(up,span.normalized())).scaled_local(Vector3(width,span.length()+width*.23,width))

func buildJetty():
	rig.add_child(jetty)
	var timber := Color("59392f")
	var heading := Vector3(-1,0,-1).normalized()
	var across := Vector3(1,0,-1).normalized()
	var start := Vector3(-1.,-.05,-1.64)
	var shore := (mooringOffset.x-mooringOffset.y)/sqrt(2.)
	var span := shore-start.dot(heading)-1.45
	var count := ceili(span/.4)
	for index in count:
		var middle := start+heading*span*((index+.5)/count)
		var plank := piece(jetty,middle-up*.11,Vector3(2.36,.22,span/count-.014),timber.lightened(.036*(index%3)))
		plank.rotation.y = PI/4
	for edge: int in [-1,1]:
		var rim := start+across*edge*1.02
		var brace := piece(jetty,rim+heading*span*.5-up*.32,Vector3(.21,.32,span+.24),timber)
		brace.rotation.y = PI/4
		var previous := Vector3.ZERO
		for index in 3:
			var anchor := rim+heading*lerpf(1.46,span-.31,index*.5)
			piece(jetty,anchor-up*.24,Vector3(.23,2.42,.23),joint,2)
			piece(jetty,anchor+up*.92,Vector3(.29,.12,.29),copper,2)
			if index>0:
				var end := anchor+up*.76
				var begin := previous
				for segment in 5:
					var rate := (segment+1)/5.
					var point := begin.lerp(end,rate)-up*.19*sin(rate*PI)
					link(piece(jetty,Vector3.ZERO,Vector3.ONE,Color("b49065"),2),previous,point,.054)
					previous = point
			previous = anchor+up*.76

func buildStar():
	var stone := SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim: Array[Vector3] = []
	for index in 10:
		var angle := index*TAU/10.
		rim.append(Vector3(sin(angle),cos(angle),0.)*(.71 if index%2==0 else .337))
	for side in [1.,-1.]:
		for index in 10:
			var tint := Color("ffd04b") if index%2 else Color("ff9e25")
			stone.set_color(Color("fffee1"))
			stone.add_vertex(Vector3.BACK*side*.39)
			stone.set_color(tint)
			stone.add_vertex(rim[index])
			stone.add_vertex(rim[(index+1)%10])
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.vertex_color_use_as_albedo = true
	shine.cull_mode = BaseMaterial3D.CULL_DISABLED
	star.mesh = stone.commit()
	star.material_override = shine
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star.position = Vector3(0.,1.25,2.09)
	star.rotation = Vector3(-.57,-.14,.13)
	rig.add_child(star)
	starlight.light_color = Color("ffb537")
	rig.add_child(starlight)

func visorShell():
	var hood := MeshInstance3D.new()
	var casing := SurfaceTool.new()
	casing.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 28:
		var left := -1.36+2.72*index/28.
		var right := -1.36+2.72*(index+1)/28.
		var first := Vector3(left,1.676,1.49-.14*left*left)
		var second := Vector3(right,1.676,1.49-.14*right*right)
		var rearLeft := Vector3(left*.98,1.631,.87)
		var rearRight := Vector3(right*.98,1.631,.87)
		for corner in [first,second,rearLeft,second,rearRight,rearLeft]:
			casing.add_vertex(corner)
	casing.generate_normals()
	hood.mesh = casing.commit()
	var finish := metal(joint).duplicate() as StandardMaterial3D
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	hood.material_override = finish
	head.add_child(hood)

func build(root: Node3D):
	level = root
	level.add_child(rig)
	buildJetty()
	buildStar()
	rig.add_child(tackle)
	rig.add_child(torso)
	torso.add_child(head)
	torso.position = up*.72
	head.position = up*1.63
	for board in 11:
		piece(rig,Vector3(0,-.1,(board-5)*.388),Vector3(6,.23,.37),Color("764d3f").lightened(.03*(board%4)))
	piece(rig,up*.36,Vector3(1.6,.69,1.32),joint,2)
	piece(rig,up*.12,Vector3(1.72,.18,1.43),Color("354553"),2)
	piece(rig,up*.65,Vector3(1.67,.15,1.41),copper,2)
	for edge in [-1,1]:
		piece(rig,Vector3(0,-.35,edge*1.79),Vector3(6.11,.31,.32),Color("513027"))
		piece(rig,Vector3(edge*2.66,-.34,0),Vector3(.3,.32,4.21),Color("513027"))
		for row in [-1,1]:
			var post := Vector3(edge*2.78,-.57,row*1.79)
			piece(rig,post,Vector3(.43,2.43,.43),joint,2)
			piece(rig,post+up*1.11,Vector3(.46,.13,.46),copper,2)
			piece(rig,post-up*.04,Vector3(.48,.1,.48),copper,2)
		var foot := Vector3(edge*.64,.39,1.24)
		piece(rig,Vector3(foot.x,.016,foot.z-.08),Vector3(.97,.012,1.46),Color("382d2d"),1)
		piece(rig,foot+Vector3(0,.18,-.72),Vector3(.63,.69,1.28),shell,1)
		piece(rig,foot,Vector3(.79,.78,1.23),joint,1)
		piece(rig,foot+Vector3(0,-.23,.13),Vector3(.81,.3,1.2),Color("294655"),1)
		piece(rig,foot+Vector3(0,-.075,.37),Vector3(.73,.49,.59),Color("396066"),1)
		for rib in 3:
			piece(rig,foot+Vector3(0,.28,rib*.18-.25),Vector3(.67,.16,.14),copper if rib==0 else shell)
	piece(rig,Vector3(-2,.43,-.27),Vector3(.87,.86,.87),joint,2)
	for band in [.11,.72,.88]:
		piece(rig,Vector3(-2,band,-.27),Vector3(.92,.066,.92),copper,2)
	for tool in 5:
		piece(rig,Vector3(-2+.11*(tool-2),1,-.24),Vector3(.1,.85+.29*sin(tool),.1),enamel,2).rotation.z = .25*(2-tool)
	piece(torso,up*.54,Vector3(1.63,1.48,1.3),shell,1)
	piece(torso,up*.17,Vector3(1.51,.24,1.32),joint,2)
	piece(torso,up*1.19,Vector3(.78,.72,.78),copper,2)
	beacon = piece(torso,Vector3(0,.61,.65),Vector3(.2,.2,.12),gold,1)
	piece(head,Vector3(0,.8,0),Vector3(3.08,2.74,2.68),shell,1)
	piece(head,Vector3(0,.03,.5),Vector3(2.41,1.19,1.61),enamel,1)
	piece(head,Vector3(0,.8,.73),Vector3(3.06,1.82,1.12),joint,1)
	piece(head,Vector3(0,.85,1.01),Vector3(2.69,1.52,.41),joint)
	var face := MeshInstance3D.new()
	var panel := QuadMesh.new()
	panel.size = Vector2(2.88,1.68)
	panel.subdivide_width = 28
	helmet.shader = preload("res://[Scenes]/Altale/Shaders/Visor.gdshader")
	face.mesh = panel
	face.material_override = helmet
	face.position = Vector3(0,.85,1.49)
	head.add_child(face)
	visorShell()
	for tooth in 5:
		piece(head,Vector3((tooth-2)*.41,-.004,1.28),Vector3(.29,.29,.08),joint).rotation.z = PI/4
	for edge in [-1,1]:
		for layer in 4:
			var radius := 1.46-layer*.24
			var ear := piece(head,Vector3(edge*(1.39+layer*.103),.83,0),Vector3(radius,.19,radius),joint if layer%2==0 else copper,2)
			ear.rotation.z = PI/2
		for bolt in 8:
			var angle := bolt*PI*.25
			piece(head,Vector3(edge*1.62,.83+.56*cos(angle),.56*sin(angle)),Vector3.ONE*.076,enamel,1)
		piece(torso,Vector3(edge*.8,.83,.14),Vector3.ONE*.67,enamel,1)
		arms.append(piece(rig,Vector3.ZERO,Vector3.ONE,joint,2))
		arms.append(piece(rig,Vector3.ZERO,Vector3.ONE,shell,2))
		var hand := Node3D.new()
		rig.add_child(hand)
		wrists.append(hand)
		piece(hand,Vector3.ZERO,Vector3(.49,.53,.47),enamel,1)
		for finger in 3:
			piece(hand,Vector3(.03,(finger-1)*.132,.185),Vector3(.38,.15,.2),shell,1)
	piece(head,Vector3(-.69,2.12,0),Vector3(.35,.23,.35),copper,2)
	aerial = piece(head,Vector3(-.65,2.55,0),Vector3(.34,.94,.18),enamel,1)
	for index in 24:
		pole.append(piece(tackle,Vector3.ZERO,Vector3.ONE,joint if index<4 else (copper if index%5 else enamel),2))
		line.append(piece(tackle,Vector3.ZERO,Vector3.ONE,Color("9ab9b0"),2))
	var lake := PlaneMesh.new()
	lake.size = Vector2(68,68)
	pool.shader = preload("res://[Scenes]/Altale/Shaders/Stillwater.gdshader")
	pool.set_shader_parameter("track_distance",(mooringOffset.x-mooringOffset.y)/sqrt(2.))
	water.mesh = lake
	water.position = -up*.74
	water.material_override = pool
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(water)
	rig.add_child(glow)
	glow.light_color = Color("a6fdec")
	glow.position = Vector3(-2,5,4)
	glow.omni_range = 11
	var plate := QuadMesh.new()
	plate.size = Vector2(6,6)
	key.mesh = plate
	key.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	symbol.shader = preload("res://[Scenes]/Altale/Shaders/Sign.gdshader")
	symbol.render_priority = 1
	key.material_override = symbol
	level.add_child(key)
	var sparks := MultiMesh.new()
	sparks.transform_format = MultiMesh.TRANSFORM_3D
	sparks.use_colors = true
	sparks.mesh = QuadMesh.new()
	sparks.instance_count = 680
	var random := RandomNumberGenerator.new()
	random.seed = 674
	for index in sparks.instance_count:
		seeds.append(Vector3(random.randf_range(0,TAU),random.randf(),random.randf()))
		sparks.set_instance_color(index,Color("fa8a20").lerp(Color("fff4ac"),seeds[index].z))
	dust.multimesh = sparks
	var glitter := ShaderMaterial.new()
	glitter.shader = preload("res://[Scenes]/Altale/Shaders/Stardust.gdshader")
	dust.material_override = glitter
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(dust)

func reach(index: int, hand: Vector3, bend: Vector3, turn: Vector3):
	var shoulder := torso.transform*Vector3((2*index-1)*.8,.83,.14)
	var elbow := (shoulder+hand)*.5+bend
	link(arms[index*2],shoulder,elbow,.21)
	link(arms[index*2+1],elbow,hand,.41)
	wrists[index].position = hand
	wrists[index].rotation = turn

func rest():
	torso.rotation = Vector3(.17,0.,.035)
	head.rotation = Vector3(.41,.13,-.09)
	aerial.rotation.z = .29
	for index in 2:
		var edge := index*2-1
		var palm := star.position+Vector3(edge*.46,-.22,-.11)
		reach(index,palm,Vector3(edge*.31,-.45,.09),Vector3(-.52,-edge*.92,edge*.36))

func pose(time: float, pull: float, tug: float):
	var swell := sin(time*2.7)
	var nibble := smoothstep(77.17,77.38,time)*(1.-smoothstep(77.38,77.72,time))
	var strain := smoothstep(77.75,78.11,time)*(1.-smoothstep(78.11,78.44,time))
	var recoil := smoothstep(78.28,78.56,time)*(1.-smoothstep(78.56,79.12,time))
	var inspect := smoothstep(79.26,80.28,time)*(1.-smoothstep(81.3,82.24,time))
	var release := smoothstep(82.26,82.82,time)
	var bounce := sin((time-78.37)*14.)*exp(-maxf(0.,time-78.37)*3.)*smoothstep(78.31,78.44,time)
	torso.rotation = Vector3(.045*swell+.21*tug-.16*pull-.15*recoil+.1*inspect,.09*strain-.22*release,-.07*strain+.044*inspect)
	head.rotation = Vector3(.13+.17*tug-.31*pull+.16*nibble-.16*recoil+.15*inspect,.28+.09*swell+.19*nibble+.29*inspect-.34*release,.075*sin(time*2)+.13*strain-.17*inspect)
	aerial.rotation.z = -.16+.23*nibble-.16*strain+.25*bounce+.08*inspect
	helmet.set_shader_parameter("song",time)
	helmet.set_shader_parameter("signal_power",tug+.42*pull+.7*nibble+.39*inspect)
	var grip := Vector3(.43-.13*recoil,1.26+.64*pull+.19*recoil-.07*nibble,1.53+.39*tug-.14*recoil)
	var aim := Vector3(.57,.76+1.2*pull-.23*tug+.05*swell+.17*recoil,1.0).normalized()
	var base := grip-aim*.68
	for index in 2:
		var edge := 2*index-1
		var hand := grip+aim*(index*.69-.13)
		reach(index,hand,Vector3((.5+.13*strain)*edge,-.46+.15*recoil,0),Vector3(-.22*pull,-.16*edge,.09*strain))
	var tip := base
	for index in pole.size():
		var fraction := float(index+1)/pole.size()
		var next := base+aim*6.65*fraction-up*(1.28+.74*tug-.53*pull+.27*nibble+.21*strain-.18*bounce)*fraction*fraction
		link(pole[index],tip,next,.164-.119*fraction)
		tip = next
	hook = Vector3(tip.x+.25*swell,water.position.y-.56,tip.z+.19)
	hook.y = lerpf(hook.y,tip.y-1.06+.14*swell,pull)
	pool.set_shader_parameter("float_pos",Vector2(hook.x,hook.z-water.position.z))
	var previous := tip
	for index in line.size():
		var fraction := float(index+1)/line.size()
		var next := tip.lerp(hook,fraction)+Vector3(.13,0,.03)*sin(fraction*PI)*(1.-pull)
		link(line[index],previous,next,.024)
		previous = next

func animate(time: float):
	closeup = time>=68. and time<85.35
	var village := time>=19 and time<40
	var home := time>=119 and time<142
	rig.visible = village or home or closeup
	jetty.visible = closeup
	key.visible = closeup and time<83.8
	dust.visible = closeup and time>82.16
	if not rig.visible:
		return
	flight = smoothstep(82.42,84.54,time) if closeup else 0.
	var pull := smoothstep(78.21,80.85,time) if closeup else 0.
	var tug := smoothstep(77.32,78.18,time)*(1.-smoothstep(78.18,79.42,time))
	var size := 1.0 if closeup else (.73 if home else .54)
	rig.scale = Vector3.ONE*size
	rig.rotation.y = -PI*.75 if closeup else (-PI if home else -2.45)
	if closeup:
		rig.position = level.point(mooringTime)+level.lateral*mooringOffset.x+level.diagonal*mooringOffset.y+up*level.Relief.height(mooringTime)
	elif home:
		rig.position = level.point(134)+level.lateral*10.+Vector3(-3.18,-11.71,-6.04)
	else:
		rig.position = level.point(30)+level.lateral*8.55-level.diagonal*4.9
	glow.light_energy = 4.3 if closeup else (.42 if home else 1.6)
	water.visible = closeup
	star.visible = home
	tackle.visible = not home
	beacon.visible = not home
	helmet.set_shader_parameter("asleep",home)
	starlight.visible = home or closeup
	starlight.omni_range = 3.8 if home else 7.
	if home:
		rest()
		starlight.position = star.position+Vector3.BACK*.46
		starlight.light_energy = 2.75
		return
	pool.set_shader_parameter("song",time)
	pose(time,pull,tug)
	if not closeup:
		return
	var scatter := smoothstep(82.17,83.76,time)
	var rise := smoothstep(77.18,78.55,time)
	symbol.set_shader_parameter("song",time)
	symbol.set_shader_parameter("reveal",rise)
	symbol.set_shader_parameter("surface",water.global_position.y)
	symbol.set_shader_parameter("scatter",scatter)
	var scaleFactor := .89
	var swing := .084*sin(time*4.)
	key.basis = rig.basis.orthonormalized()*Basis(up,-.95+.22*sin(time*3.)*(1.-flight))*Basis(Vector3.BACK,swing)
	var hanging := rig.to_global(hook)-key.basis.y*scaleFactor*1.82
	var runner: Vector3 = level.player.position
	key.position = hanging.lerp(runner,flight)+(rig.basis.x*7.+up*6.)*sin(PI*flight)
	key.scale = Vector3.ONE*scaleFactor
	starlight.position = rig.to_local(hanging)
	starlight.light_energy = 3.1*smoothstep(78.9,80.64,time)*(1.-scatter)
	if dust.visible:
		dust.position = key.position
		var bloom := smoothstep(84.46,85.28,time)
		var fade := smoothstep(0.,.31,scatter)*(1.-bloom)
		for index in seeds.size():
			var seed := seeds[index]
			var angle := seed.x+scatter*4.+seed.z*flight*4.
			var radius := (.3+1.28*scatter)*seed.y*(1.-flight)+(.44+4.6*bloom)*seed.y
			var offset := Vector3(cos(angle)*radius,(seed.z-.5)*(3.1+scatter)*(1.-flight)+seed.z*(flight+3.*bloom),sin(angle)*radius)
			offset += (hanging-runner).normalized()*pow(seed.z,3.)*6.*sin(flight*PI)
			var sizePulse := .77+.23*sin(time*12+seed.x)
			var width := maxf(.0001,(.055+.11*seed.y+(.29 if index%17==0 else 0.))*fade*sizePulse*(1.+flight))
			dust.multimesh.set_instance_transform(index,Transform3D(Basis.from_scale(Vector3.ONE*width),offset))

func shot(time: float, eye: Vector3, focus: Vector3) -> Array[Vector3]:
	var enter := smoothstep(76.28,77.69,time)
	var zoom := smoothstep(78.66,81.29,time)
	var leave := smoothstep(83.66,85.18,time)
	var frame := rig.to_global(Vector3(1.14,2.17,2.32))
	var waterline := rig.to_global(Vector3(hook.x,water.position.y,hook.z))
	var glance := smoothstep(77.1,78.58,time)*(1.-smoothstep(79.1,80.6,time))
	var subject := frame.lerp(waterline,.42*glance).lerp(key.position,zoom)
	var offset := Vector3(-5.1,2.55,8.24).lerp(Vector3(-4.58,.15,3.27),zoom)
	var release := smoothstep(81.84,83.61,time)
	offset = offset.lerp(Vector3(1.25,7.8,11.4),release)
	var cameraPos := subject+rig.basis*offset
	var target := subject.lerp(focus,leave)
	return [eye.lerp(cameraPos.lerp(eye,leave),enter),focus.lerp(target,enter)]

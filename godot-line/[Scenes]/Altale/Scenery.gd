extends RefCounted

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
var buildingDeck := false
class Span:
	var parts: Array[Node3D] = []
	var poses: Array[Transform3D] = []
	var cue: float
	var origin: Vector3
	var hinge: Vector3
	var lift: float
	var angle: float
	var crest := 0.
	var offset := Vector3.ZERO
	var release := INF
	var sail := Vector3.ZERO
	var prism := false
	var previous := -1.

	func register(part: Node3D):
		parts.append(part)
		poses.append(part.transform)

	func pose(progress: float) -> Transform3D:
		var remaining := 1.-progress
		var fold := sin(remaining*PI*.5) if crest>0. else remaining
		var turn := Basis(hinge,angle*fold)
		if prism:
			turn = turn.scaled_local(Vector3.ONE*maxf(.002,smoothstep(.0,.69,progress)))
		var height := crest*sin(progress*PI)-lift*remaining
		return Transform3D(turn,origin-turn*origin+Vector3.UP*height+offset*remaining)

	func progressAt(time: float) -> float:
		if time>release:
			return 1.-smoothstep(release,release+1.2,time)
		return smoothstep(cue-2.32,cue-.98,time)

	func animate(time: float):
		var progress := progressAt(time)
		if progress==previous and (sail==Vector3.ZERO or time<release or time>release+9.1):
			return
		previous = progress
		var motion := pose(progress)
		if time>release and sail!=Vector3.ZERO:
			var age := time-release
			var leave := smoothstep(.0,1.2,age)
			var wind := minf(age,9.)*leave
			var spin := Basis(Vector3.UP,signf(sail.x)*leave*(.49+.14*sin(2.*wind)))
			motion = Transform3D(spin,origin-spin*origin+sail*wind-Vector3.UP*lift*leave)
		for index in parts.size():
			parts[index].transform = poses[index] if progress==1. else motion*poses[index]

var sections: Array[Span] = []
var staging: Span

func beginSpan(road: StaticBody3D, stamp: float, pivot: Vector3, forward: Vector3):
	flush(road)
	staging = Span.new()
	staging.cue = stamp
	staging.origin = pivot+up*deckY
	staging.hinge = forward.cross(up)
	staging.lift = 2.5 if stamp<40 else 14.
	staging.angle = -.77 if stamp<40 else 0.
	sections.append(staging)

func endSpan(road: StaticBody3D):
	flush(road)
	staging = null
var deckY := 0.0

const up := Vector3.UP
const gold := Color("ffdb81")
const mint := Color("82e5ce")
const dark := Color("142d3b")
const oak := Color("775048")
var root: Node3D
var batches := {}
var baseMaterial := StandardMaterial3D.new()
var glowMaterial := StandardMaterial3D.new()
var env := Environment.new()
var crownSites: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var progressKey := Vector3.ZERO
var side := Vector3.ZERO
var ahead := Vector3.ZERO
var rng := RandomNumberGenerator.new()
var chunk := 0
var train: Node3D
var express := preload("res://[Scenes]/Altale/Express.gd").new()
var moving: Node3D
var millWheel: Node3D
var silverRun := preload("res://[Scenes]/Altale/SilverRun.gd").new()
var trackMaterial := StandardMaterial3D.new()
var resonant := ShaderMaterial.new()
var medusa := ShaderMaterial.new()
var letters := ShaderMaterial.new()
var paperWake := ShaderMaterial.new()
var galaxy := ShaderMaterial.new()
var atmosphere := ShaderMaterial.new()
var leaves := ShaderMaterial.new()
var lake := ShaderMaterial.new()
var shoal := ShaderMaterial.new()
var rings := PackedVector3Array([Vector3(0,0,-1),Vector3(0,0,-1)])
var boarding: float
var departure: float
var obstacleGroups := {}
var meshes := {}
var hullVertices := {}
var solidProps := false
var motion: RefCounted
var dreams: RefCounted
var skyline: RefCounted
var mechanisms: RefCounted

func gatePanel(door: Node3D, center: Vector3, size: Vector3):
	var area := Area3D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	area.monitoring = false
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = center
	shape.rotation.y = PI/4
	area.add_child(shape)
	door.add_child(area)

func obstacle(pos: Vector3, size: Vector3, basis: Basis, kind: int):
	var id := floori(pos.dot(ahead)/36.0)
	if not obstacleGroups.has(id):
		var area := Area3D.new()
		area.name = "Obstacles_%d"%id
		area.collision_layer = 4
		area.collision_mask = 0
		area.monitoring = false
		root.add_child(area)
		obstacleGroups[id] = area
	var node := CollisionShape3D.new()
	if kind in [2,3,8,11]:
		node.shape = convex(kind,size)
	else:
		var box := BoxShape3D.new()
		box.size = size
		node.shape = box
	pos.y += deckY if buildingDeck else Relief.sceneryHeight((pos.x+pos.z)/root.player.levelData.speed)
	node.transform = Transform3D(basis,pos)
	obstacleGroups[id].add_child(node)
	if staging:
		staging.register(node)

func convex(kind: int, size: Vector3) -> ConvexPolygonShape3D:
	if not hullVertices.has(kind):
		var unique := {}
		for vertex in model(kind).get_faces():
			unique[vertex] = true
		hullVertices[kind] = PackedVector3Array(unique.keys())
	var hull := ConvexPolygonShape3D.new()
	hull.points = Transform3D(Basis.from_scale(size),Vector3.ZERO)*hullVertices[kind]
	return hull

func solid(pos: Vector3, size: Vector3, tint: Color, kind := 0):
	put(pos,size,tint,kind,0.0,0.0,true)

func put(pos: Vector3, size: Vector3, tint: Color, kind := 0, angle := 0.0, roll := 0.0, blocking := false):
	var key := Vector2i(chunk,kind)
	if not batches.has(key):
		batches[key] = []
	var basis := Basis(up,angle)*Basis(Vector3.FORWARD,roll)
	var extent := (absf(basis.y.y)*size.y+absf(basis.x.y)*size.x)*.5
	if blocking or (solidProps and kind not in [1,4,5,7] and pos.y+extent>.005 and pos.y-extent<1.01):
		obstacle(pos,size,basis,kind)
	var placement := Transform3D(basis.scaled_local(size),pos)
	if buildingDeck:
		placement.origin += up*deckY
	batches[key].append([placement,tint])

func model(kind: int) -> PrimitiveMesh:
	if not meshes.has(kind):
		var mesh: PrimitiveMesh
		match kind:
			1,2,8,11,14:
				var cone := CylinderMesh.new()
				cone.radial_segments = 96 if kind==8 else (16 if kind in [11,14] else 7)
				cone.height = 1
				cone.bottom_radius = 0.5
				cone.top_radius = 0.04 if kind==1 else 0.5
				mesh = cone
			3,5,13,17,18:
				var rock := SphereMesh.new()
				rock.radial_segments = 36 if kind in [13,17] else 7
				rock.rings = 16 if kind in [13,17] else 3
				mesh = rock
			19:
				var surface := PlaneMesh.new()
				surface.size = Vector2.ONE
				mesh = surface
			_:
				mesh = BoxMesh.new()
		mesh.material = glowMaterial if kind in [4,5,14] else (trackMaterial if kind==6 else baseMaterial)
		if kind==7 or kind==9:
			mesh.material = lake if kind==7 else shoal
		if kind==10:
			var cascade := ShaderMaterial.new()
			cascade.shader = preload("res://[Scenes]/Altale/Shaders/Cascade.gdshader")
			mesh.material = cascade
		if kind==12:
			mesh.material = resonant
		if kind==13:
			mesh.material = medusa
		if kind==15:
			mesh.subdivide_width = 15
			mesh.subdivide_depth = 15
			mesh.material = letters
		if kind==19:
			mesh.material = paperWake
		if kind==16:
			mesh.material = galaxy
		if kind==17:
			mesh.material = atmosphere
		if kind==18:
			mesh.material = leaves
		meshes[kind] = mesh
	return meshes[kind]

func flush(parent: Node3D):
	for key in batches:
		var objects: Array = batches[key]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = model(key.y)
		multi.instance_count = objects.size()
		for index in objects.size():
			var tr: Transform3D = objects[index][0]
			if parent==root:
				tr.origin.y += Relief.sceneryHeight((tr.origin.x+tr.origin.z)/root.player.levelData.speed)
			multi.set_instance_transform(index,tr)
			multi.set_instance_color(index,objects[index][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		if key.y in [15,18,19]:
			node.extra_cull_margin = 3.
		if key.y in [4,5,7,9,10,13,14,18,19]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
		if staging:
			staging.register(node)
	batches.clear()

func deck(road: StaticBody3D, top: Vector3, size: Vector3, angle: float, tint: Color, kind := 0):
	var center := top-up*size.y*.5
	var collider := CollisionShape3D.new()
	if kind==11:
		collider.shape = convex(kind,size)
	else:
		var box := BoxShape3D.new()
		box.size = size
		collider.shape = box
	collider.position = center+up*deckY
	collider.rotation.y = angle
	road.add_child(collider)
	if staging:
		staging.register(collider)
	if kind==7:
		collider.add_to_group("LakeSurface")
	put(center,size,tint,kind,angle)

func planks(center: Vector3, forward: Vector3, breadth: float, span: float, wood: Color, top: float, kind := 0):
	var heading := atan2(forward.x,forward.z)
	var count := ceili(span/(.6 if kind==6 else .52))
	var step := span/count
	for plank in count:
		var pos := center+forward*((plank+.5)*step-span*.5)
		var shade := wood.lightened(.045*((plank*7+count)%3))
		put(pos+up*(top-.05),Vector3(breadth,.1,step-.024),shade,kind,heading)

func slipway(road: StaticBody3D, first: Vector3, last: Vector3, width: float, leaving: bool, spillway: bool):
	var center := (first+last)*.5
	var span := first.distance_to(last)+width
	var count := ceili(span/.52)
	var step := span/count
	var direction := -1. if leaving else 1.
	var lip := last if leaving else first
	var dry := Color("806154") if not spillway else Color("5b5351")
	var wet := Color("204753")
	deck(road,center,Vector3(width,.48,span),0.,wet.darkened(.4))
	for index in count:
		var distance := (index+.5)*step-width*.5
		var board := lip+Vector3.BACK*direction*distance
		var blend := smoothstep(-width*.45,2.15,distance)
		var color := wet.lerp(dry,blend).lightened(.032*(index%3))
		put(board-up*(.046-.012*blend),Vector3(width,.1,step-.022),color)
		if distance<.95:
			var extension := 1.54-.48*absf(distance)+.17*sin(index*3.7)
			var apron := board-Vector3.RIGHT*direction*(width+extension)*.5
			put(apron-up*.055,Vector3(extension,.1,step-.028),wet.lerp(color,.45))
	if spillway:
		for edge: int in [-1,1]:
			put(center+Vector3.RIGHT*edge*(width*.5-.12)+up*.024,Vector3(.14,.045,span-2.82),dark)
	var material := Color("435962") if spillway else Color("625049")
	var mooring := lip-Vector3.RIGHT*direction*(width*.5+.67)+Vector3.BACK*direction*2.07
	solid(mooring+up*.19,Vector3(1.12,1.3,1.24),material)
	solid(mooring+up*.92,Vector3(.63,.51,.63),dark,2)
	solid(mooring+up*1.19,Vector3(.74,.13,.74),material.lightened(.23),2)

func build(level,road: StaticBody3D):
	root = level
	rng.seed = 303
	side = level.lateral
	ahead = level.diagonal
	for material in [baseMaterial,glowMaterial,trackMaterial]:
		material.vertex_color_use_as_albedo = true
		material.roughness = 1
	glowMaterial.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shoal.shader = preload("res://[Scenes]/Altale/Shaders/Shoal.gdshader")
	resonant.shader = preload("res://[Scenes]/Altale/Shaders/Resonance.gdshader")
	medusa.shader = preload("res://[Scenes]/Altale/Shaders/Medusa.gdshader")
	letters.shader = preload("res://[Scenes]/Altale/Shaders/Letters.gdshader")
	paperWake.shader = preload("res://[Scenes]/Altale/Shaders/PaperWake.gdshader")
	galaxy.shader = preload("res://[Scenes]/Altale/Shaders/Galaxy.gdshader")
	atmosphere.shader = preload("res://[Scenes]/Altale/Shaders/Atmosphere.gdshader")
	leaves.shader = preload("res://[Scenes]/Altale/Shaders/Drift.gdshader")
	lake.shader = preload("res://[Scenes]/Altale/Shaders/Lake.gdshader")
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("abc9e0")
	env.ambient_light_energy = 0.2
	env.fog_enabled = true
	env.fog_density = 0.0055
	env.fog_light_energy = 0.8
	var world := WorldEnvironment.new()
	world.environment = env
	root.add_child(world)
	var habitat := preload("res://[Scenes]/Altale/Habitat.gd").new()
	var crossings := preload("res://[Scenes]/Altale/Crossings.gd").new(self,road)
	habitat.build(self)
	var firstDock: int = level.stamps.bsearch(22.0)+1
	var lastDock: int = level.stamps.bsearch(32.0)+1
	boarding = level.stamps[firstDock-2]
	departure = level.stamps[lastDock-1]
	var pairedEnd := -1
	buildingDeck = true
	preload("res://[Scenes]/Altale/Basin.gd").new().surfaces(self,road)
	for index in range(level.waypoints.size()-1):
		var start: Vector3 = level.waypoints[index]
		var end: Vector3 = level.waypoints[index+1]
		var stamp: float = level.stamps[index-1] if index else 0
		chunk = int(stamp/4)
		var angle := PI/2 if index%2==0 else 0.0
		var gap := Relief.isEdge(stamp)
		deckY = Relief.height(stamp+.24)
		var forward := (end-start).normalized()
		if index==pairedEnd:
			continue
		var pontoon := index>=firstDock and index<lastDock
		if pontoon and stamp<27.98 and index-firstDock not in [6,13]:
			pairedEnd = index+1
			var slot := index-firstDock
			if slot in [4,7,9,14,16]:
				crossings.moor(stamp,start,end,level.waypoints[index+2],slot)
			habitat.wharf(self,road,start,end,level.waypoints[index+2],index-firstDock)
			if staging:
				endSpan(road)
			continue
		if gap:
			deckY = Relief.height(stamp)
			if stamp==114.:
				crossings.upperManual(start,forward)
			var transfer := stamp==97. or stamp==100.
			deck(road,start+forward*.21,Vector3(3,.8,3.42),angle,oak if stamp<=41 else dark)
			for rib in 6:
				var plate := Color("a6764f") if stamp<=41 else Color("537788")
				if transfer:
					plate = Color("316177") if stamp==97. else Color("994738")
				put(start+forward*(rib*.56-1.19)-up*.019,Vector3(3,.05,.513),plate,0,angle)
			put(start+forward*1.82+up*.006,Vector3(3,.025,.19),gold,4,angle)
			start += forward*6.0
			deckY = Relief.height(stamp+.24)
			for edge: int in [-1,1]:
				var shoulder := forward.cross(up)*edge*1.28
				put(start-forward*1.38+shoulder+up*.06,Vector3(.19,.14,.82),mint,4,angle)
				if transfer:
					put(start-forward*1.56+shoulder-up*.73,Vector3(.32,.42,.22),gold,4,angle)
					put(start-forward*1.53+shoulder-up*2.38,Vector3(.44,.43,.26),dark,11,angle,PI/2)
		var length := start.distance_to(end)
		var middle := (start+end)/2
		if index==level.stamps.size():
			unfold(road,start,forward,angle,length,stamp)
			continue
		if stamp==45. or stamp==46.:
			clockHand(road,stamp,end if stamp==45. else start,-forward if stamp==45. else forward,angle,length)
			if stamp==46.:
				crossings.bypass(start,end,level.waypoints[index+2])
			continue
		if stamp>=41. and stamp<44.:
			crossings.chain(stamp,start,end,forward,angle)
			continue
		if stamp>=49. and stamp<54.:
			if stamp==49.:
				crossings.musicRoll()
			continue
		if stamp>=86. and stamp<95.:
			crossings.orbit(stamp,start,end,forward,angle)
			continue
		if stamp>=124. and stamp<141.35:
			crossings.lagoon(stamp,start,end,forward,angle)
			continue
		if (stamp>=109. and stamp<114.) or (stamp>=115. and stamp<122.):
			if stamp==109. or stamp==115.:
				carillon(road,stamp,114. if stamp==109. else 122.)
			continue
		var water := stamp>=14.4 and stamp<40.9
		var width := 2.62 if water else 3.0
		if pontoon:
			width = 2.22 if stamp<29 else 2.46
		var size := Vector3(width,0.46,length+width)
		if index==firstDock-1 or index==lastDock-1 or water and stamp>=39.96:
			slipway(road,start,end,width,index==lastDock-1,stamp>=39.96)
			continue
		if pontoon:
			var wood := Color("91624c")
			if stamp>=27.98:
				beginSpan(road,stamp,start,forward)
			deck(road,middle,size,angle,wood.darkened(.34))
			planks(middle,forward,width,size.z,wood,.012 if index%2 else .006)
			if staging:
				endSpan(road)
			continue
		if stamp<39.96 or stamp>=53.9 and stamp<65.4:
			continue
		var rail := stamp>=75.8 and stamp<123.8
		var bridge := stamp>=123.8
		var hoist := stamp>=65.4 and stamp<75.8
		if hoist and not gap and stamp>=67.9 and stamp<74.:
			beginSpan(road,stamp,start,forward)
			staging.release = level.stamps[index]+.62
			staging.offset = side*(6.8 if index%2 else -6.8)
			staging.hinge = forward
			staging.angle = (-1. if index%2 else 1.)*1.34
		var coach := stamp>=95 and stamp<107.6
		var teeth := stamp>=43.9 and stamp<49.1
		if hoist or teeth or bridge or (rail and not coach):
			var tint := mint if hoist else gold
			edging(index,stamp,forward,angle,gap,tint,6 if rail else 4)
		if hoist or coach or teeth:
			machine(road,middle,forward,forward.cross(up),angle,length,hoist,coach)
		else:
			var color := Color("423343") if rail else (oak if bridge else Color("378988"))
			deck(road,middle,size,angle,color,6 if rail else 0)
		var across := forward.cross(up)
		if index<level.stamps.size() and not rail and not bridge:
			var rockPos := end+forward*2.92+up*0.42
			if hoist:
				crossings.liftStop(rockPos,angle,index)
			elif stamp>40.9 and stamp<56:
				solid(rockPos,Vector3(1.41,1.56,1.41),dark,2)
				put(rockPos+up*0.67,Vector3(1.48,0.12,1.48),gold,2)
			else:
				solid(rockPos,Vector3(1.41,1.56,1.41),Color("33434b"),3)
				put(rockPos+up*0.78,Vector3(0.35,0.092,0.35),mint,4)
		if not gap and not rail and not bridge and not hoist and not teeth:
			borders(start,forward,across,length,stamp)
		if (rail or bridge) and not coach:
			if stamp>86 and index<level.stamps.size() and length>5.1:
				var edge := across*(-1 if index%2==0 else 1)
				var pier := end-forward*1.05+edge*1.58
				var high := 2.24 if stamp>94 and stamp<106 else 0.86
				var post := Vector3(0.25,high+0.4,0.25)
				var pivot := pier+up*(high-0.4)*0.5
				solid(pivot,post,oak if bridge else dark,2)
				solid(pier+up*high,Vector3(0.46,0.15,0.46),oak,2)
				put(pier+up*(high+0.28),Vector3(0.34,0.51,0.34),gold if bridge or high>2 else mint,4,PI/4)
				if high>2:
					put(pier+up*1.67+edge*0.38,Vector3(0.26,0.93,0.75),Color("bd4f43"),0,angle+PI/2)
				if bridge:
					put(pier-up*2.3,Vector3(0.44,4,0.44),oak,2)
					put(pier-up*0.22-edge*1.57,Vector3(3.9,0.31,0.31),oak,0,angle)
					put(pier-up*2.3-edge*3.12,Vector3(0.44,4,0.44),oak,2)
			planks(middle,forward,width,size.z,Color("946151") if bridge else Color("644057"),.012 if index%2 else .006,6 if rail else 0)
		if staging:
			endSpan(road)
	for i in [1,2]:
		var stamp: float = level.treasure.crowns[i]
		chunk = int(stamp/4)
		deckY = Relief.height(stamp)
		var along: Vector3 = level.directionFor(level.stamps.bsearch(stamp))
		var out := Vector3(along.z,0,along.x)
		var cap: Vector3 = level.point(stamp)+out*3.15
		crownSites[i] = cap+up*deckY
		var metal := Color("224855") if i==1 else Color("593b4e")
		var yaw := 0. if along.z>.5 else PI/2
		deck(road,cap,Vector3(3.3,.54,3.52),yaw,metal)
		for signValue in [-1,1]:
			put(cap+along*signValue*1.58-up*.69-out*1.57,Vector3(6.58,.36,.29),dark,0,yaw)
			put(cap+along*signValue*1.62,Vector3(3.28,.045,.07),mint if i==1 else gold,4,yaw)
	buildingDeck = false
	flush(road)
	solidProps = true
	decorate()
	motion = preload("res://[Scenes]/Altale/Choreography.gd").new()
	motion.build(self)
	dreams = preload("res://[Scenes]/Altale/Dreams.gd").new()
	dreams.build(self)
	skyline = preload("res://[Scenes]/Altale/Skyline.gd").new()
	skyline.build(self)
	mechanisms = preload("res://[Scenes]/Altale/Mechanisms.gd").new()
	mechanisms.build(self)
	root.camera.add_child(silverRun)
	silverRun.build()

func unfold(road: StaticBody3D, start: Vector3, forward: Vector3, yaw: float, length: float, stamp: float):
	var count := ceili((length+3.)/3.6)
	var span := (length+3.)/count
	var across := up.cross(forward)
	for index in count:
		var distance := index*span-1.5
		var base := start+forward*distance
		var cue: float = stamp+distance/root.player.levelData.speed
		for edge: float in [-1.,1.]:
			beginSpan(road,cue,base,forward)
			staging.lift = 5.1
			staging.crest = 2.08
			staging.angle = edge*1.54
			staging.hinge = forward
			var center := base+forward*(span*.5)+across*edge*.75
			var warmth := smoothstep(0.,float(count),float(index))
			var shade := Color("825949").lerp(Color("ffe3a3"),warmth)
			deck(road,center,Vector3(1.5,.28,span+.001),yaw,shade)
			put(center-up*.06,Vector3(1.47,.13,span-.04),shade.lightened(.06),0,yaw)
			trim(base+across*edge*1.32,base+across*edge*1.32+forward*span,yaw,gold,4)
			endSpan(road)

func clockHand(road: StaticBody3D, stamp: float, hub: Vector3, ray: Vector3, yaw: float, length: float):
	beginSpan(road,stamp,hub,ray)
	staging.hinge = up
	staging.lift = 0.
	staging.angle = 1.22*signf(ray.z-ray.x)*signf(ray.x+ray.z)
	var tint := gold if stamp==45. else mint
	var middle := hub+ray*length*.5
	deck(road,middle,Vector3(3.,.48,length+3.),yaw,Color("a76637"))
	put(middle,Vector3(2.64,.044,length),dark,0,yaw)
	put(middle,Vector3(.19,.064,length),tint,4,yaw)
	for i in 3:
		put(hub+ray*(length-1.8-i*.4),Vector3(1.5-i*.25,.082,.13),tint,4,yaw)
	endSpan(road)
	if stamp==45.:
		put(hub+up*.028,Vector3(3.,.048,3.),gold,8)
		put(hub+up*.055,Vector3(2.66,.026,2.66),dark,8)
		put(hub+up*.077,Vector3(1.78,.024,1.78),gold,2)

func carillon(road: StaticBody3D, first: float, last: float):
	var rate: float = root.player.levelData.speed*sqrt(.5)
	var count := ceili((last-first)*rate/1.48)
	var beat := (last-first)/count
	var pitch := beat*rate
	var yaw := PI*.25
	var ivory := Color("f1d2ac")
	var brass := Color("bf7745")
	var ebony := Color("362239")
	for key in count:
		var stamp := first+beat*key
		var center: Vector3 = root.point(stamp+beat*.5)
		var left := 0.
		var right := 0.
		var accent := false
		for moment: float in [stamp,stamp+beat]:
			var offset: float = (root.point(moment)-center).dot(side)
			left = minf(left,offset)
			right = maxf(right,offset)
		var next: int = root.stamps.bsearch(stamp)
		if root.stamps[next]<stamp+beat:
			var offset: float = (root.point(root.stamps[next])-center).dot(side)
			left = minf(left,offset)
			right = maxf(right,offset)
			accent = true
		var width := 13.5+2.3*cos((stamp-first)*1.6)
		var body := Vector3(width,.46,pitch+.002)
		deck(road,center,body,yaw,ebony,6)
		var shade := ivory if accent else ivory.darkened(.12+.03*(key%3))
		put(center-up*.021,Vector3(width-.08,.1,pitch-.043),shade,6,yaw)
		for signValue: int in [-1,1]:
			var outward := side*signValue
			var limit := (right if signValue==1 else -left)+2.04
			if signValue>0 and stamp+beat>115.41 and stamp<116.24:
				for string in 3:
					put(center+outward*(width*.5-.4-string*.42)+up*.04,Vector3(.095,.025,pitch-.055),brass,12,yaw)
				continue
			var span := width*.5-limit
			var raised := accent or (key+signValue)%4==0
			var h := 1.24 if raised else .54
			var base := center+outward*(limit+span*.5)
			if raised and signValue>0 and last==122.:
				progressKey = base-outward*.13+up*(deckY+h+.035)
			put(base+up*h*.5,Vector3(span,h,pitch-.055),ebony if raised else brass,12,yaw,0.,true)
			var peg := center+outward*(width*.5-.49)
			put(peg+up*(h+.055),Vector3(.46,.13,.46),gold,2)
			if raised:
				put(center+outward*(limit+.2)+up*(h+.012),Vector3(.12,.03,pitch-.09),gold,4,yaw)
				var pipe := 2.6+3.6*(1.+sin(stamp*2.+signValue))
				put(peg-up*(.22+pipe*.5),Vector3(.87,pipe,.87),brass,2)
				put(peg-up*pipe,Vector3(1.04,.34,1.04),ebony,2)

func edging(index: int, stamp: float, forward: Vector3, angle: float, gap: bool, tint: Color, kind: int):
	var start: Vector3 = root.waypoints[index]
	var end: Vector3 = root.waypoints[index+1]
	var previous: Vector3 = (start-root.waypoints[index-1]).normalized()
	var following := Vector3.ZERO
	if index+2<root.waypoints.size():
		following = (root.waypoints[index+2]-end).normalized()
	var landingY := deckY
	for edge: int in [-1,1]:
		var offset := forward.cross(up)*(edge*1.32)
		var first := start+offset+previous.cross(up)*(edge*1.32)
		var last := end+offset+following.cross(up)*(edge*1.32)
		if gap:
			deckY = Relief.height(stamp)
			trim(first,start+offset+forward*1.78,angle,tint,kind)
			deckY = landingY
			first = start+offset+forward*4.56
		trim(first,last,angle,tint,kind)

func trim(first: Vector3, last: Vector3, angle: float, tint: Color, kind: int):
	var center := (first+last)*.5+up*.036
	put(center,Vector3(.078,.046,first.distance_to(last)+.078),tint,kind,angle)

func machine(road: StaticBody3D, mid: Vector3, forward: Vector3, across: Vector3, angle: float, span: float, hoist: bool, coach: bool):
	var paint := Color("864637") if coach else (Color("244455") if hoist else Color("a97749"))
	var tall := 3.3 if coach else 1.26
	deck(road,mid,Vector3(3,tall,span+3),angle,paint)
	if coach:
		var roof := Color("206280") if forward.x>.5 else Color("286b86")
		if deckY< -9.:
			roof = Color("347678")
		elif deckY< -8.:
			roof = Color("a74e39")
		put(mid-up*(.08 if forward.x>.5 else .073),Vector3(3,.18,span+3),roof,12,angle)
	elif hoist:
		put(mid-up*.047,Vector3(2.56,.11,span+2.56),Color("235467"),12,angle)
	for signValue: int in [-1,1]:
		var edge := mid+across*1.42*signValue
		put(edge-up*tall,Vector3(.29,.26,span+3),dark,0,angle)
		var count := ceili(span/1.37)
		for n in count:
			var pos := edge+forward*((n+.5)/count-.5)*span
			if coach:
				var pane: Vector3 = pos+across*signValue*.105
				put(pane-up*1.41,Vector3(.055,1.13,.85),Color("ffd698"),4,angle)
				put(pane-up*1.19,Vector3(.081,.067,.88),oak,0,angle)
				put(pane-up*2.24,Vector3(.08,.092,span/count+.01),Color("ed9256"),0,angle)
				put(pane-up*.48,Vector3(.13,.32,span/count+.01),dark,0,angle)
			elif hoist:
				put(pos+across*signValue*.12-up*.62,Vector3(.095,.89,.32),mint if n%3==0 else dark,4 if n%3==0 else 0,angle)
			else:
				put(pos+across*signValue*.32-up*.75,Vector3(.65,.86,.6),oak,0,angle)
	var clearSpan := maxf(0.,span-3.)
	var seams := ceili(clearSpan/1.25)
	for index in seams:
		var rib := mid+forward*((index+.5)/seams-.5)*clearSpan
		put(rib+up*.018,Vector3(2.86 if coach else 2.56,.029,.051 if coach else .075),dark,0,angle)
		if coach:
			for edge: int in [-1,1]:
				put(rib+across*edge*1.24+up*.036,Vector3(.13,.042,.13),Color("ceb486"),2)
	if coach:
		for edge: int in [-1,1]:
			put(mid+across*.92*edge-up*3.97,Vector3(.13,.16,span+2.),Color("a47856"),0,angle)
			for end: int in [-1,1]:
				var pivot: Vector3 = mid+forward*end*(span*.5+.92)+across*edge*.92
				put(pivot-up*3.57,Vector3(.72,.34,.72),dark,11,angle,PI/2)
			if clearSpan>.22:
				put(mid+across*edge*1.46-up*.027,Vector3(.081,.11,clearSpan),Color("92a2a4"),0,angle)
	if hoist and span>6:
		for signValue: int in [-1,1]:
			var axle := mid+across*signValue*1.7
			put(axle-up*.9,Vector3(.9,1.64,.9),oak,2)
			put(axle-up*3.13,Vector3(.11,3.16,.11),oak,2)
			put(axle-up*5.17,Vector3(.71,1.27,.71),dark,11)
			put(axle-up*5.62,Vector3(.73,.17,.73),gold,11)

func borders(start: Vector3, forward: Vector3, across: Vector3, length: float, stamp: float):
	for signValue: int in [-1,1]:
		for index in ceili(length/1.28):
			var along := (index+0.5)*length/ceili(length/1.28)
			var aim := start+forward*along
			var drift := 0.48+0.43*sin(aim.dot(ahead)*.39+signValue*1.92)
			var base := aim+across*signValue*(2.26+drift*drift)
			var projected: float = base.dot(ahead)*sqrt(2.0)/root.player.levelData.speed
			var nearest: int = root.stamps.bsearch(projected)
			var clear := true
			for segment in range(maxi(0,nearest-4),mini(root.waypoints.size()-1,nearest+5)):
				var foot := Geometry3D.get_closest_point_to_segment(base,root.waypoints[segment],root.waypoints[segment+1])
				if base.distance_to(foot)<2.14:
					clear = false
					break
			if not clear:
				continue
			var rhythm := sin(projected*2.6+signValue*1.7)
			if rhythm < -0.42 and along>1.0 and length-along>1.0:
				continue
			var height := 0.4+0.24*sin(base.x+base.z)
			var kind := 3
			var tint := Color("315340")
			var width := 1.25
			var marker := false
			if stamp<50.5:
				kind = 2
				height += 0.34
				tint = Color("966449")
			elif stamp<56.9 or stamp>=70:
				kind = 0
				width = 0.82
				height = 1.05+0.47*rhythm
				tint = Color("284257")
				marker = rhythm>0.55
			else:
				height += 0.15
				tint = Color("84405a") if stamp<64 else Color("458590")
				width = 1.12
			var size := Vector3(width,height,width)
			var pos := base+up*(height*0.5-0.04)
			solid(pos,size,tint,kind)
			if marker:
				put(base+up*height,Vector3(width*0.94,0.11,width*0.94),gold if stamp<41 else mint,4)
			elif kind==3 and rhythm>0.52:
				for petal in 3:
					put(pos+up*height*0.56+side*(petal-1)*0.13,Vector3(0.09,0.23,0.1),mint if stamp>41 else Color("ffe9ac"),5,PI/4,(petal-1)*0.6)

func pine(pos: Vector3, height: float):
	var shade := Color("0b3639").lerp(Color("236348"),rng.randf())
	put(pos+up*height*0.25,Vector3(0.37,height*0.5,0.37),oak,2)
	for layer in 3:
		var width := height*(0.54-layer*0.105)
		put(pos+up*height*(0.4+layer*0.24),Vector3(width*1.15,height*0.53,width*1.15),shade.lightened(layer*0.027),1,layer)

func lantern(pos: Vector3):
	put(pos+up*1.03,Vector3(0.13,2.1,0.13),oak)
	put(pos+up*2.1,Vector3(0.93,0.12,0.13),oak)
	put(pos+up*1.78+Vector3.RIGHT*0.33,Vector3(0.32,0.51,0.32),gold,4)
	put(pos+up*2.05+Vector3.RIGHT*0.33,Vector3(0.47,0.17,0.47),dark,1)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("ffc257")
	lamp.light_energy = 3.5
	lamp.omni_range = 5.6
	lamp.position = pos+up*(1.6+Relief.sceneryHeight((pos.x+pos.z)/root.player.levelData.speed))+Vector3.RIGHT*0.55
	root.add_child(lamp)

func house(pos: Vector3, windowTint := gold):
	put(pos,Vector3(11,0.55,9),oak)
	for pier in [-5,0,5]:
		for row in [-4,4]:
			var foot := pos+Vector3(pier,0,row)
			put(foot-up*2,Vector3(0.37,5.6,0.37),dark,2)
			put(foot+up*0.69,Vector3(0.44,0.12,0.44),Color("cf8e5e"),2)
	for plank in 14:
		put(pos+Vector3(plank*0.78-5,0.27,0),Vector3(0.75,0.07,9.04),Color("925e49"))
	put(pos+up*2.3,Vector3(7,4,6),Color("583848"))
	for signValue in [-1,1]:
		put(pos+Vector3(signValue*2,5.2,0),Vector3(5,0.4,8),Color("263044"),0,0,signValue*0.55)
		for rib in range(-4,5):
			put(pos+Vector3(signValue*2,5.43,rib),Vector3(5.12,0.08,0.09),Color("466073"),0,0,signValue*0.55)
		put(pos+Vector3(signValue*3.4,2.24,-3.03),Vector3(0.29,4,0.32),oak)
	for board in 9:
		put(pos+up*(4.4+board*0.25),Vector3(6.8-board*0.78,0.26,6.02),Color("724443"))
	put(pos+up*6.61,Vector3(0.37,0.25,8.26),oak)
	put(pos+Vector3(2.26,1.58,-3.07),Vector3(1.36,2.6,0.18),oak)
	put(pos+Vector3(2.26,2.11,-3.17),Vector3(0.83,0.91,0.08),windowTint,4)
	put(pos+Vector3(-0.5,1.56,-3.21),Vector3(4.48,0.17,0.56),oak)
	put(pos+Vector3(-3.65,1.56,-0.5),Vector3(0.52,0.17,4.46),oak)
	put(pos+Vector3(-0.5,2.38,-3.13),Vector3(4.1,0.08,0.09),oak)
	put(pos+Vector3(-3.64,2.38,-0.5),Vector3(0.08,0.09,4.1),oak)
	for pane in 4:
		put(pos+Vector3(-2+pane,2.4,-3.04),Vector3(0.85,1.6,0.14),windowTint,4)
		put(pos+Vector3(-3.54,2.4,-2+pane),Vector3(0.14,1.6,0.85),windowTint,4)
	put(pos+Vector3(1.6,6,1),Vector3(0.75,3,0.75),oak)
	lantern(pos+Vector3(3.8,0.25,-3.45))

func gear(pos: Vector3, radius: float):
	for step in 16:
		var angle := step*TAU/16
		var offset := Vector3(cos(angle),sin(angle),0)
		put(pos+offset*radius,Vector3(radius*0.45,radius*0.41,0.75),Color("bc8752"),0,0,-angle)
		put(pos+offset*radius*0.76,Vector3(radius*0.28,radius*0.35,0.81),dark,0,0,-angle)
		if step%4==0:
			put(pos+offset*radius*0.35,Vector3(radius*0.77,0.22,0.46),oak,0,0,-angle)
	put(pos,Vector3.ONE*0.65,mint,5)

func decorate():
	solidProps = false
	preload("res://[Scenes]/Altale/Basin.gd").new().build(self)
	preload("res://[Scenes]/Altale/Districts.gd").new().build(self)
	solidProps = true
	house(root.point(30)+side*11)
	for endTime in [30.0,134.0]:
		for board in 33:
			var deck: Vector3 = root.point(endTime)+side*(15+board*0.63)
			put(deck,Vector3(0.58,0.28,2.4),oak,0,PI/4)
			if board%6==0:
				for direction: int in [-1,1]:
					put(deck+ahead*direction*1.14-up,Vector3(0.24,4.15,0.24),oak,2)
					put(deck+ahead*direction*1.14+up*1.1,Vector3.ONE*0.22,gold,4)
	house(root.point(134)+side*10,Color("cc8246"))
	solidProps = false
	var planet: Vector3 = root.point(111)-side*16-up*3
	put(planet,Vector3.ONE*12,Color("dc906d"),3)
	for step in 70:
		var angle := step*TAU/70
		put(planet+Vector3(sin(angle),0,cos(angle))*8.5,Vector3(0.84,0.09,0.31),gold,4,angle)
	flush(root)
	train = Node3D.new()
	root.add_child(train)
	express.build(self,train)
	moving = Node3D.new()
	root.add_child(moving)
	for fish in 16:
		var pos := side*rng.randf_range(-4,4)+up*rng.randf_range(0.2,4)+ahead*rng.randf_range(-5,5)
		put(pos,Vector3(0.98,0.33,0.28),gold if fish%6==0 else mint,5,-PI/4)
		put(pos-side*0.52,Vector3(0.28,0.46,0.09),mint,4,-PI/4,PI/4)
	flush(moving)

func onWater(time: float) -> bool:
	return time>=1.5 and time<boarding or time>departure and time<39.96

func splash(pos: Vector3, time: float):
	rings[1] = rings[0]
	rings[0] = Vector3(pos.x,pos.z,time)
	lake.set_shader_parameter("rings",rings)
	lake.set_shader_parameter("outward",1. if root.player._currentDirection==1 else -1.)
	if time<=14.:
		leaves.set_shader_parameter("rings",rings)

func update(time: float,center: Vector3):
	millWheel.basis = Basis(ahead,-time*.56)
	silverRun.swim(time)
	if root.running and (not root.result or root.front.victory and root.coast<root.coastTime):
		for section in sections:
			if not root.result or section.cue>root.finishTime:
				section.animate(time)
	shoal.set_shader_parameter("song",time)
	if time<15.:
		leaves.set_shader_parameter("song",time)
	if time>79. and time<102.:
		galaxy.set_shader_parameter("song",time)
		atmosphere.set_shader_parameter("song",time)
	if time>114.:
		letters.set_shader_parameter("song",time)
		paperWake.set_shader_parameter("song",time)
	if time>41. and time<77.:
		medusa.set_shader_parameter("song",time)
	resonant.set_shader_parameter("head",root.player.position)
	resonant.set_shader_parameter("song",time)
	lake.set_shader_parameter("song",time)
	var fog := Color("174858")
	if time>39:
		fog = fog.lerp(Color("094461"),smoothstep(39,43,time))
	if time>67:
		fog = fog.lerp(Color("04061a"),smoothstep(67,76,time))
	if time>93:
		fog = fog.lerp(Color("ffd8bd"),smoothstep(93.52,94.46,time))
	if time>110:
		fog = fog.lerp(Color("504178"),smoothstep(114,121,time))
	if time>120:
		fog = fog.lerp(Color("152e4d"),smoothstep(121,125,time))
	if time>140:
		fog = fog.lerp(Color("381840"),smoothstep(140,148,time))
	env.background_color = fog
	env.fog_light_color = fog
	trackMaterial.albedo_color = Color("504e78").lerp(Color.WHITE,smoothstep(93,94.5,time))
	var stageTime: float = motion.cityTime(time)
	express.animate(stageTime)
	moving.visible = time>55.5 and time<66.2
	if moving.visible:
		var shoalSize := smoothstep(55.5,56.4,time)*(1-smoothstep(64.6,66.2,time))
		var climb := smoothstep(57.,59.6,time)*(1.-smoothstep(60.,61.7,time))
		moving.position = center+ahead*(7.-5.*climb)-side*(7.8+1.8*sin(time*1.5)+climb*5.)+up*(11.*climb-6.4)
		moving.scale = Vector3.ONE*maxf(.002,(.58+.24*climb)*shoalSize)
	motion.animate(time)
	dreams.animate(time,center,stageTime)
	skyline.animate(time)
	mechanisms.animate(time)

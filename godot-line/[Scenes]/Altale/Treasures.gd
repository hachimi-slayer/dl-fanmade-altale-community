extends RefCounted

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
var models: Array[MeshInstance3D] = []
const Front = preload("res://[Scenes]/Altale/Front.gd")
const silver := Color("b5cdd5")
const gold := Color("ffbc22")
const Crossings = preload("res://[Scenes]/Altale/Crossings.gd")
const legacyGems := [6.32,15.16,26.49,46.46,58.56,69.43,89.38,102.355,127.6,142.12]
const upperGem := 114.84
const gems := [6.32,26.49,46.46,58.56,69.43,89.38,101.36,upperGem,127.6,139.7]
const crowns := [38.18,74.24,108.12]
const path := "user://altale-collection.cfg"
var recordPath := path
var bag := 0
var saved := 0
var bestPercent := 0
var duration: float
var checkpoint := 0.
var items: Array[MeshInstance3D] = []
var points: Array[Vector3] = []
var times: Array = gems+crowns
var previous: Vector3
var lastTime := 0.
var allowed := false
var markers: Array[Label3D] = []
var milestones: Array[float] = []
var carriers := {}

func score(mask: int) -> int:
	return crownCount(mask)*(gems.size()+1)+gemCount(mask)

func percentAt(time: float) -> int:
	return clampi(floori(100.*(time/duration)),0,99)

func legacyPercent(mask: int) -> int:
	if mask==8191:
		return 100
	var reached := 0.
	for index in times.size():
		if mask & (1<<index):
			reached = maxf(reached,legacyGems[index] if index<legacyGems.size() else times[index])
	return percentAt(reached)

func loadBest() -> int:
	bestPercent = 0
	var files := [recordPath]
	if recordPath==path:
		for folder in ["Lumen","GodotLine"]:
			files.append(ProjectSettings.globalize_path("user://../"+folder+"/lumen-collection.cfg"))
	var best := 0
	for file in files:
		var settings := ConfigFile.new()
		if settings.load(file)==OK:
			var itemsMask := int(settings.get_value("altale","items",0)) & 8191
			var percent := int(settings.get_value("altale","percent",legacyPercent(itemsMask)))
			bestPercent = maxi(bestPercent,clampi(percent,0,100))
			if score(itemsMask)>score(best):
				best = itemsMask
	return best

func build(level, resume: Dictionary):
	duration = level.finishTime
	saved = loadBest()
	bag = 0
	lastTime = level.elapsed
	checkpoint = resume.get("time",0.)
	previous = level.player.position
	var crystal := StandardMaterial3D.new()
	crystal.albedo_color = Color("65f6ff")
	crystal.emission_enabled = true
	crystal.emission = Color("0b8aaf")
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("ffda59")
	brass.emission_enabled = true
	brass.emission = Color("c08718")
	var seal := crownMesh()
	var diamond := jewelMesh(false)
	var crown := jewelMesh(true)
	for index in times.size():
		var stamp: float = times[index]
		var pos: Vector3 = level.brook.demoPoint(stamp) if index==0 else level.point(stamp)
		if stamp==upperGem:
			pos = Crossings.upperPoint(level,stamp)
		pos += Vector3.UP*(Relief.height(114. if stamp==upperGem else stamp)+.5)
		points.append(pos)
		var node := MeshInstance3D.new()
		if index<10:
			node.mesh = diamond
			node.material_override = crystal
			node.scale = Vector3.ONE*.76
			node.visible = stamp>level.elapsed
			node.position = pos+Vector3.UP*.55
			var segment: int = level.stamps.bsearch(stamp,true)
			var nearest := INF
			for section in level.sceneArt.sections:
				if stamp==upperGem:
					if section.cue==Crossings.upperCues[1]:
						carriers[index] = section
						break
				elif section.prism:
					var distance := pos.distance_squared_to(section.origin)
					if distance<minf(6.,nearest):
						nearest = distance
						carriers[index] = section
				elif segment>0 and section.cue==level.stamps[segment-1]:
					carriers[index] = section
					break
		else:
			var model := MeshInstance3D.new()
			model.mesh = crown
			model.material_override = brass
			model.position = pos+Vector3.UP*.35
			model.scale = Vector3.ONE*.86
			model.visible = stamp>level.elapsed
			level.add_child(model)
			models.append(model)
			node.mesh = seal
			var ink := StandardMaterial3D.new()
			ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			ink.cull_mode = BaseMaterial3D.CULL_DISABLED
			ink.albedo_color = gold if stamp<=checkpoint else silver
			node.material_override = ink
			node.position = level.sceneArt.crownSites[index-10]+Vector3.UP*.035
			node.rotation.y = -PI*.75
			node.scale = Vector3.ONE*(.93 if index==10 else 1.16)
		level.add_child(node)
		items.append(node)
	for step in range(1,5):
		var stamp: float = level.finishTime*step/5.
		milestones.append(stamp)
		var marker := Label3D.new()
		marker.text = "%d%%"%(step*20)
		marker.font_size = 96
		marker.pixel_size = .012
		marker.outline_size = 10
		marker.outline_modulate = Color("142c40")
		marker.modulate = Color("fff0c5")
		marker.position = level.point(stamp)+Vector3.UP*(Relief.height(stamp)+.085)
		marker.rotation = Vector3(-PI*.5,-PI*.75,0)
		match step:
			1:
				marker.position += Vector3(3.45,0,-1.38)
				marker.rotation.y += .42
			2:
				marker.position += Vector3(2.55,0,-4.05)
				marker.rotation.y += .41
				marker.pixel_size = .016
				marker.modulate = Color("bafaff")
			3:
				marker.position += Vector3(3.7,0,3.55)
				marker.rotation.y -= .45
				marker.pixel_size = .014
			4:
				marker.position = level.sceneArt.progressKey
				marker.pixel_size = .0105
				marker.outline_size = 4
		marker.visible = false
		level.add_child(marker)
		markers.append(marker)

func jewelMesh(isCrown: bool) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(-1)
	var rings: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(0,-.74),Vector2(.65,.12),Vector2(.65,.2),Vector2(.38,.5),Vector2(0,.5)]),
		PackedVector2Array([Vector2(.46,-.38),Vector2(.55,-.38),Vector2(.55,-.25),Vector2(.5,-.22),Vector2(.68,.54),Vector2(.57,.54),Vector2(.4,-.23),Vector2(.46,-.38)])
	]
	var profile := rings[1 if isCrown else 0]
	var sides := 12 if isCrown else 8
	var columns: Array[PackedVector3Array] = []
	for side in sides:
		var column := PackedVector3Array()
		var radial := Vector3.RIGHT.rotated(Vector3.UP,TAU*side/sides)
		for point in profile:
			var height := point.y
			if isCrown and height>0. and side%2==1:
				height = .04
			column.append(radial*point.x+Vector3.UP*height)
		columns.append(column)
	for side in sides:
		var current := columns[side]
		var adjacent := columns[(side+1)%sides]
		for row in range(1,profile.size()):
			if profile[row-1].x>0.:
				mesh.add_vertex(current[row-1])
				mesh.add_vertex(current[row])
				mesh.add_vertex(adjacent[row-1])
			if profile[row].x>0.:
				mesh.add_vertex(adjacent[row-1])
				mesh.add_vertex(current[row])
				mesh.add_vertex(adjacent[row])
	mesh.generate_normals()
	return mesh.commit()

func crownMesh() -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for poly in [PackedVector2Array(Front.CROWN),PackedVector2Array([Vector2(-.78,.68),Vector2(.78,.68),Vector2(.78,.83),Vector2(-.78,.83)])]:
		for i in Geometry2D.triangulate_polygon(poly):
			mesh.add_vertex(Vector3(poly[i].x,0,poly[i].y))
	return mesh.commit()

func animateCrown(index: int, time: float):
	var model := models[index-10]
	if not model.visible and items[index].material_override.albedo_color==gold:
		return
	var age: float = time-times[index]
	if age<0.:
		if age< -5.:
			return
		model.rotation.y = time*1.55
		model.position.y = points[index].y+.35+.09*cos(age*4.)
		return
	var mark := items[index]
	var travel := smoothstep(0.,.36,age)
	model.position = points[index].lerp(mark.position,travel)+Vector3.UP*(.44*(1.-travel)+sin(PI*travel)*1.18)
	model.scale = Vector3.ONE*maxf(.001,.86*(1.-smoothstep(.12,.36,age)))
	var glint := Color("fff3af")
	mark.material_override.albedo_color = gold if age>=.5 else silver.lerp(glint,smoothstep(.02,.24,age)).lerp(gold,smoothstep(.24,.5,age))
	if age>=.36:
		model.hide()

func gemCount(mask: int) -> int:
	var count := 0
	for index in gems.size():
		if mask & (1<<index):
			count += 1
	return count

func crownCount(mask: int) -> int:
	var count := 0
	for index in crowns.size():
		if mask & (1<<(gems.size()+index)):
			count += 1
	return count

func saveBest(completed := false, time := 0.):
	if not allowed:
		return
	var percent := 100 if completed else maxi(bestPercent,percentAt(time))
	var itemsMask := saved
	if (bag!=8191 or completed) and score(bag)>score(saved):
		itemsMask = bag
	if itemsMask==saved and percent==bestPercent:
		return
	var settings := ConfigFile.new()
	settings.set_value("altale","items",itemsMask)
	settings.set_value("altale","percent",percent)
	if settings.save(recordPath)==OK:
		saved = itemsMask
		bestPercent = percent
	else:
		push_warning("Cannot save Altale collection")

func advance(pos: Vector3, time: float):
	for index in markers.size():
		var age := time-milestones[index]
		var marker := markers[index]
		var reveal := -2.8 if index==3 else -.86
		marker.visible = age>reveal and age<1.6
		if marker.visible:
			marker.modulate.a = smoothstep(reveal,reveal+.3,age)*(1.-smoothstep(.65,1.6,age))
	for index in items.size():
		var node := items[index]
		if bag & (1<<index):
			continue
		if index<10:
			if not node.visible or absf(time-times[index])>6.:
				continue
			node.rotation.y = time*1.95+index
			var target := points[index]
			if carriers.has(index):
				var carrier = carriers[index]
				target = carrier.pose(carrier.progressAt(time))*target
				if carrier.prism:
					node.scale = Vector3.ONE*.76*maxf(.002,smoothstep(.24,.91,carrier.progressAt(time)))
			node.position = target+Vector3.UP*(.55+.095*sin(time*3.+index))
			var foot := Geometry3D.get_closest_point_to_segment(target,previous,pos)
			if foot.distance_to(target)>.9:
				continue
			node.hide()
		elif lastTime>=times[index] or time<times[index]:
			continue
		bag |= 1<<index
		if index>=10:
			checkpoint = times[index]
		saveBest(false,time)
	for index in range(10,13):
		if models[index-10].visible or (bag & (1<<index)):
			animateCrown(index,time)
	previous = pos
	lastTime = time

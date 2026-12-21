extends SceneTree

var failures := 0

func checkAngler(angler):
	angler.animate(78.1)
	var tug: float = angler.head.rotation.x
	angler.animate(80.6)
	if not angler.tackle.visible or not angler.key.visible or angler.star.visible or tug-angler.head.rotation.x<.28:
		failures += 1
	angler.animate(132.)
	var bow: Transform3D = angler.head.global_transform
	if angler.key.visible or angler.tackle.visible or angler.beacon.visible or not angler.helmet.get_shader_parameter("asleep"):
		failures += 1
	if not angler.star.visible or not angler.starlight.visible or angler.head.rotation.x<.3:
		failures += 1
	for wrist in angler.wrists:
		if wrist.position.distance_to(angler.star.position)>.6:
			failures += 1
	angler.animate(133.5)
	if not bow.is_equal_approx(angler.head.global_transform):
		failures += 1
	angler.animate(30.)
	if angler.star.visible or not angler.tackle.visible or not angler.beacon.visible or angler.helmet.get_shader_parameter("asleep"):
		failures += 1
	print("Angler pose failures=",failures)

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	checkAngler(current_scene.sceneArt.motion.angler)
	var dream = current_scene.sceneArt.dreams
	var impacts = dream.stars.impacts
	var matched := 0
	for section in current_scene.sceneArt.sections:
		if section.cue<124. or section.cue>141.:
			continue
		for hit in impacts:
			if absf(section.cue-hit.z-2.47)>.001:
				continue
			var t: float = hit.z+.47
			var boat: Vector3 = section.pose(section.progressAt(t))*section.origin
			var distance := Vector2(boat.x,boat.z).distance_to(Vector2(hit.x,hit.y))
			if absf(distance-10.4*(1.-exp(-.47*1.45)))<.01 and absf(boat.y-dream.stars.water)<.2:
				matched += 1
	if matched!=5:
		failures += 1
	print("Starfall boat crossings=",matched)
	var wishes = dream.wishes
	var checks := 0
	for mask in [0,1,512,1023,1023^8,8191,7168,341,682]:
		for index in 10:
			var time := 142.49+index*.608
			var collected: bool = mask & (1<<index)!=0
			var lamp: Node3D = wishes.lamps[index]
			wishes.animate(time-.41,mask)
			var initial := lamp.position
			var ok: bool = not wishes.lit[index].visible
			wishes.animate(time+1.1,mask)
			ok = ok and wishes.lit[index].visible==collected
			ok = ok and (wishes.reflections[index].z>.1)==collected
			ok = ok and (lamp.position.y>initial.y+.65 if collected else lamp.position.distance_to(initial)<.1)
			if not ok:
				print("Wrong lantern ",index," mask ",mask)
				failures += 1
			checks += 1
	var worst := 0.
	var city = dream.city
	for frame in range(89*60,120*60):
		var t := frame/60.
		var old: Array[Transform3D] = []
		for band in city.bands:
			old.append(band.transform)
		city.animate(t)
		for index in city.bands.size():
			var town: Node3D = city.bands[index]
			if not town.visible or town.position.y < -76.:
				continue
			if not town.scale.is_equal_approx(Vector3.ONE):
				failures += 1
			var radius := Vector3(43.2,0.,0.)
			var movement := (town.transform*radius).distance_to(old[index]*radius)
			worst = maxf(worst,movement)
	if worst>1.35:
		failures += 1
	print("Epilogue lamps=",checks," city peak step=",worst," failures=",failures)
	quit(1 if failures else 0)
	return false

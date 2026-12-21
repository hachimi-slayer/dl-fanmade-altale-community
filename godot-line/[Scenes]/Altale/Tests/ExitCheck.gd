extends SceneTree

var started := false
var failures := 0
var checks := 0

func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("ExitCheck needs a renderer")
		quit(1)
		return
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if current_scene and not started:
		started = true
		run(current_scene)
	return false

func run(level):
	await process_frame
	level.front.showPage("")
	paused = true
	var art = level.sceneArt
	var sky = art.skyline
	var dreams = art.dreams
	var props = art.mechanisms
	await sample(level,"ray control",[dreams.swimmer],59.5,true)
	await sample(level,"ray",[dreams.swimmer],49.01)
	await sample(level,"ray",[dreams.swimmer],65.98)
	await sample(level,"ray",[dreams.swimmer],70.99)
	for stamp in [28.99,121.01]:
		await sample(level,"birds",sky.flock,stamp)
	for stamp in [7.01,48.99]:
		await sample(level,"boats",sky.boats,stamp)
	for stamp in [42.01,75.99]:
		await sample(level,"jellyfish",props.jellies,stamp)
	for stamp in [36.01,84.99]:
		await sample(level,"winches",[sky.winches],stamp)
	for stamp in [68.01,85.34]:
		await sample(level,"angler",[art.motion.angler.rig],stamp)
	for stamp in [52.01,112.99]:
		await sample(level,"islands",sky.islands,stamp)
	for stamp in [66.01,109.99]:
		await sample(level,"ship",[sky.ship],stamp)
	for stamp in [81.01,114.99]:
		await sample(level,"train",[art.train],stamp)
	for stamp in [80.01,118.99]:
		await sample(level,"viaduct",[art.express.viaduct],stamp)
	for stamp in [93.01,138.99]:
		await sample(level,"bells",sky.bells,stamp)
	await sample(level,"meteors",[dreams.stars.shower],121.01)
	await sample(level,"eclipse",dreams.eclipse,119.01)
	for index in dreams.city.bands.size():
		var band = dreams.city.bands[index]
		await sample(level,"town",[band],88.7+index*.48)
		await sample(level,"town",[band],120.5+index*.4)
	for index in dreams.carp.size():
		var start: float = dreams.flight(index).x-1.21+.22*(index%2)
		var duration := .68+.06*sin(index*2.71)
		for phase in [-.27,1.31]:
			await sample(level,"carp",[dreams.carp[index]],start+duration*phase)
	print("EXITS samples=",checks," failures=",failures)
	quit(1 if failures else 0)

func sample(level, label: String, objects: Array, stamp: float, control := false):
	level.elapsed = stamp
	level.player.position = level.point(stamp)+Vector3.UP*(.5+level.Relief.height(stamp))
	level.running = true
	level.cameraPose()
	level.running = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var homes: Array[Vector3] = []
	for object in objects:
		homes.append(object.position)
		object.position = Vector3(0,-2000,0)
	await RenderingServer.frame_post_draw
	var after := root.get_texture().get_image()
	await RenderingServer.frame_post_draw
	var stable := root.get_texture().get_image()
	for index in objects.size():
		objects[index].position = homes[index]
	await RenderingServer.frame_post_draw
	var restored := root.get_texture().get_image()
	var changed := 0
	if frame.get_data()!=after.get_data():
		for row in frame.get_height():
			for column in frame.get_width():
				var pixel := frame.get_pixel(column,row)
				if pixel!=restored.get_pixel(column,row) or after.get_pixel(column,row)!=stable.get_pixel(column,row):
					continue
				var diff := pixel-after.get_pixel(column,row)
				if maxf(absf(diff.r),maxf(absf(diff.g),absf(diff.b)))>.025:
					changed += 1
	checks += 1
	if control or changed:
		print(label," at ",stamp," visible pixels=",changed)
	if (control and changed<100) or (not control and changed>3):
		failures += 1

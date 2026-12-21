extends SceneTree
var frame := 0
var finished := false
var revealPos := Vector3.ZERO
var preview := 0
var filmFrame := 0
var islandPose := Transform3D.IDENTITY
var cameraPose := Transform3D.IDENTITY
func _initialize():
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	frame += 1
	if "--results" in OS.get_cmdline_user_args():
		if frame==8:
			click("autoplay")
		if not finished and current_scene.elapsed>=120.08 and "--coda" in OS.get_cmdline_user_args():
			filmFrame += 1
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../altale-review/CodaFrames/%05d.jpg"%filmFrame),.94)
		if not current_scene.result and not finished:
			if current_scene.front.victory and revealPos==Vector3.ZERO:
				revealPos = current_scene.player.position
			var shots := [123.3,126.2,130.55,134.25,137.45,141.26,143.47,145.51,147.39,148.83,149.72,150.69,151.84]
			if preview<shots.size() and current_scene.elapsed>=shots[preview]:
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/Coda-%02d.png"%preview))
				preview += 1
			return false
		if not finished:
			var travel := revealPos.distance_to(current_scene.player.position)
			print("RESULT travel=",travel)
			if revealPos==Vector3.ZERO or travel<34. or not current_scene.front.victory or current_scene.treasure.bag!=8191:
				quit(1)
				return false
			finished = true
			frame = 9
		if frame in [14,20]:
			var file := "Altale-Finish" if frame==14 else "Altale-Partial"
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/"+file+".png"))
			current_scene.treasure.bag = 5247
			current_scene.front.queue_redraw()
		if frame==21:
			click("retry")
		if frame==28:
			quit(0 if current_scene.entryTime>=0 and not current_scene.result and current_scene.showcase and current_scene.densePlayback else 1)
		return false
	if "--film" in OS.get_cmdline_user_args():
		film()
		return false
	var level = current_scene
	if frame==18 and "--menu-cover" in OS.get_cmdline_user_args():
		var cover := ProjectSettings.globalize_path("res://../media/altale.jpg")
		quit(root.get_texture().get_image().save_jpg(cover,.96))
		return false
	if frame in [18,124,199] and "--shots" in OS.get_cmdline_user_args():
		var path := ProjectSettings.globalize_path("res://../altale-review/Altale-Menu%d.png"%frame)
		root.get_texture().get_image().save_png(path)
	match frame:
		8:
			islandPose = level.musicBox.island.global_transform
			cameraPose = level.camera.global_transform
			for key in ["autoplay","guide","settings","play"]:
				if not level.front.actions.has(key):
					quit(1)
		23:
			if islandPose!=level.musicBox.island.global_transform or cameraPose!=level.camera.global_transform:
				push_error("Menu drift")
				quit(1)
				return false
			click("autoplay")
		56:
			if level.running or level.elapsed!=0. or not level.showcase:
				quit(1)
		102:
			if not level.running or not level.autoPlay or level.treasure.allowed or level.musicBox!=null:
				quit(1)
			level.togglePause()
		111:
			click("resume")
		199:
			if not level.paused or level.front.mode!="countdown" or level.inputTurns!=0:
				quit(1)
		430:
			if level.running and not level.paused and level.inputTurns==3:
				level.togglePause()
			else:
				quit(1)
		434:
			click("home")
		448:
			if level.front.mode!="home" or level.autoPlay or level.showcase or level.densePlayback or not level.musicBox:
				quit(1)
			else:
				print("MENU PASS")
				quit(0)
	return false

func film():
	if frame>3:
		root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path("res://../altale-review/EntryFrames/%05d.jpg"%(frame-3)),.95)
	if frame==34:
		click("play")
	if frame in [112,173]:
		var event := InputEventKey.new()
		event.keycode = KEY_SPACE
		event.physical_keycode = KEY_SPACE
		event.pressed = true
		root.push_input(event,true)
		event.pressed = false
		root.push_input(event,true)
	if frame==196:
		quit(0 if current_scene.inputTurns==1 else 1)

func click(key: String):
	var front = current_scene.front
	if not front.actions.has(key):
		push_error("Missing "+key)
		quit(1)
		return
	var event := InputEventMouseButton.new()
	event.position = front.actions[key].get_center()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

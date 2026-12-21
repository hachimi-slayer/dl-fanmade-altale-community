extends SceneTree

var phase := 0
var index := 0
var stops := 3
var repeated := false
var stamp := 0.
var age := 0
var idle := 0
var hold := 0
var finishPos := Vector3.ZERO
var eclipsePose := Basis.IDENTITY

func _initialize():
	AudioServer.set_bus_mute(0,true)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--stops="):
			stops = clampi(argument.get_slice("=",1).to_int(),1,3)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func fail(reason: String):
	push_error(reason)
	quit(1)

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	var level = current_scene
	var track = level.treasure
	if "--guide" in OS.get_cmdline_user_args():
		level.preferences.guide = true
	age += 1
	if age>13500:
		fail("timeout "+str(phase))
	if phase==0 and age>8:
		if level.front.mode!="home":
			fail("home")
		var miss := Vector3(4,0,-4)
		track.previous = track.points[0]+miss
		track.advance(track.previous,track.gems[0])
		if track.bag!=0:
			fail("false pickup")
		track.previous = level.player.position
		level.front.showPage("")
		level.autoPlay = true
		phase = 1
	elif phase==1:
		if level.result:
			fail("unexpected death "+str(level.elapsed))
		elif level.elapsed>track.gems[[2,5,8][index]]+.18:
			stamp = track.crowns[index]
			if not track.bag & (1<<[2,5,8][index]):
				fail("missing post-checkpoint gem")
			if track.checkpoint!=stamp or not track.bag & (1<<(index+10)):
				fail("no checkpoint")
			hold = 0
			level.onRock()
			phase = 2
	elif phase==2:
		if level.front.mode!="result":
			fail("no result")
		hold += 1
		var opacity: float = level.front.modulate.a
		if hold==2 and opacity>0.:
			fail("instant result")
		if hold==20 and (opacity<=0. or opacity>=1.):
			fail("missing fade")
		if hold<40:
			return false
		if opacity<.99:
			fail("incomplete fade")
		if "--pictures" in OS.get_cmdline_user_args():
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/Altale-Revive%d.png"%index))
		level.action("resume")
		phase = 3
	elif phase==3:
		if level.elapsed!=stamp or track.checkpoint!=stamp or track.bag!=0 or level.currentNote!=level.stamps.bsearch(stamp):
			fail("resume state")
		if track.models[index].visible or not track.items[index+10].visible or track.items[index+10].material_override.albedo_color!=track.gold or not track.items[[2,5,8][index]].visible:
			fail("wrong respawn visibility")
		if level.player.position.distance_to(track.points[index+10])>.08:
			fail("respawn position")
		idle = 0
		phase = 7
	elif phase==7:
		if level.running or level.player.gameStarts or level.elapsed!=stamp or track.bag!=0:
			fail("unexpected automatic restart")
		idle += 1
		if idle==205:
			if level.preferences.guide and (not level.guide or not level.guide.visible):
				fail("missing guide after resume")
			var key := InputEventKey.new()
			key.keycode = KEY_SPACE
			key.physical_keycode = KEY_SPACE
			key.pressed = true
			Input.parse_input_event(key)
			var release := key.duplicate()
			release.pressed = false
			Input.parse_input_event(release)
			phase = 4
	elif phase==4 and level.running:
		if not is_equal_approx(level.get_node("BasicOBJ_Group/Player").levelData.get_audio_start_time(),stamp):
			fail("music time")
		print("CROWN ",stamp," bag=",track.bag," running=",level.running)
		level.autoPlay = true
		if not repeated:
			repeated = true
			phase = 9
			return false
		index += 1
		phase = 1 if index<stops else 5
	elif phase==9 and level.elapsed>stamp+.25:
		if track.bag!=0 or track.checkpoint!=stamp:
			fail("duplicate crown on resume")
		hold = 0
		level.onRock()
		phase = 2
	elif phase==5 and level.result:
		print("RESUMED END crowns=",track.crownCount(track.bag)," gems=",track.gemCount(track.bag))
		if not level.front.victory or track.bag!=[7036,4960,768][stops-1]:
			fail("incomplete")
		finishPos = level.player.position
		eclipsePose = level.sceneArt.dreams.eclipse[0].basis
		phase = 8
	elif phase==8 and level.outroTime>=8.:
		if level.guide and level.guide.visible:
			fail("guide on result")
		if "--pictures" in OS.get_cmdline_user_args():
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/Resume-End%d.png"%stops))
		var travel: float = (level.player.position-finishPos).dot(level.finishDirection)
		var sun: Node3D = level.sceneArt.dreams.eclipse[0]
		var beyond: float = (level.player.position-sun.position).dot(level.finishDirection)
		if beyond<1. or absf(travel-level.coastTime*level.player.levelData.speed)>.15 or not level.player.checkGrounded():
			fail("outro bridge")
		if level.elapsed!=level.finishTime or level.sceneArt.dreams.eclipse[0].basis.is_equal_approx(eclipsePose):
			fail("outro clock")
		print("OUTRO travel=",travel," time=",level.elapsed)
		level.action("home")
		phase = 6
	elif phase==6:
		if level.front.mode!="home" or track.bag!=0 or track.checkpoint!=0:
			fail("return")
		print("CROWN PASS")
		quit()
	return false

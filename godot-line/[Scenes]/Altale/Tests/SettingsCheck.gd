extends SceneTree

var frame := 0
var failures := 0

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func check(condition: bool, message: String):
	if not condition:
		push_error(message)
		failures += 1

func press(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func click(key: String, fraction := .5):
	var actions: Dictionary = current_scene.front.actions
	if not actions.has(key):
		check(false,"Missing settings control: "+key)
		return
	var bounds: Rect2 = actions[key]
	var event := InputEventMouseButton.new()
	event.position = bounds.position+bounds.size*Vector2(fraction,.5)
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func snap(page: String):
	if "--shots" in OS.get_cmdline_user_args():
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/"+page+".png"))

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	frame += 1
	var level = current_scene
	var prefs = level.preferences
	match frame:
		6:
			prefs.path = ProjectSettings.globalize_path("res://../altale-review/settings-test.cfg")
			prefs.preview.stream = level.player.levelData.levelAudioClip
			prefs.reset()
			check(not prefs.guide,"Default guide")
			level.front.queue_redraw()
		7:
			click("guide")
			check(prefs.guide and level.front.mode=="home" and not level.running,"Enable guide without starting")
			prefs.reset()
			prefs.loadValues(level.player)
			check(prefs.guide,"Guide persisted")
		8:
			click("guide")
			check(not prefs.guide,"Disable guide")
		9:
			click("guide")
		10:
			snap("Altale-Home")
			check(prefs.preview.playing,"Missing preview")
			click("settings")
		14:
			check(level.front.mode=="settings","Open settings")
			snap("Altale-Settings")
			click("volume",.35)
			click("delay",.55)
			click("earlier")
			check(prefs.volume==35 and prefs.delayMs==49,"Sliders")
			click("music")
		17:
			check(not prefs.preview.playing,"Music toggle")
			click("music")
			click("bind0")
			press(KEY_R)
			check(level.front.capture==0,"Reserved key")
			press(KEY_F)
		20:
			click("add")
			press(KEY_J)
		23:
			click("drop1")
		24:
			click("add")
			var mouse := InputEventMouseButton.new()
			mouse.button_index = MOUSE_BUTTON_RIGHT
			mouse.pressed = true
			root.push_input(mouse,true)
			check(prefs.bindings.back()==-MOUSE_BUTTON_RIGHT,"Mouse binding")
		25:
			click("drop3")
		26:
			click("add")
			press(KEY_ESCAPE)
			check(level.front.capture<0 and level.front.mode=="settings","Cancel capture")
			check(prefs.bindings==[KEY_F,KEY_ENTER,KEY_J],"Custom keys")
			snap("Altale-Remapped")
			click("done")
			prefs.reset()
			prefs.loadValues(level.player)
			check(prefs.guide,"Guide after remapping")
			check(prefs.bindings==[KEY_F,KEY_ENTER,KEY_J] and prefs.volume==35 and prefs.delayMs==49,"Persistence")
			check(is_equal_approx(level.player.musicVolume,.35) and is_equal_approx(level.player.musicDelay,.049),"Player audio")
			prefs.preview.play(prefs.previewEnd-.28)
		29:
			check(prefs.incoming.playing and prefs.preview.playing,"Preview crossfade")
			prefs.preview.play(prefs.previewEnd+.02)
		32:
			check(prefs.preview.playing and not prefs.incoming.playing and absf(prefs.preview.get_playback_position()-92.)<.6,"Preview loop")
			if "--negative" in OS.get_cmdline_user_args():
				prefs.delayMs = -100
				prefs.apply(level.player)
			press(KEY_SPACE)
			check(level.front.mode=="home","Removed binding")
			press(KEY_F)
		110:
			check(level.guide!=null and level.guide.visible,"Guide ready before first tap")
			check(not prefs.preview.playing and not prefs.incoming.playing and not level.running and level.entryTime<0,"Entry fade")
			press(KEY_J)
		112:
			if prefs.delayMs<0:
				check(level.elapsed==0. and level.player.SoundTrack.playing,"Early music")
			else:
				check(level.elapsed>0. and level.player.SoundTrack==null,"Late music")
		123:
			check(level.running and level.player.SoundTrack!=null and level.player.SoundTrack.playing,"Delayed track")
			check(level.elapsed>0.,"Delayed movement")
			if level.player.SoundTrack:
				level.player.SoundTrack.stop()
		148:
			print("SETTINGS failures=",failures)
			quit(1 if failures else 0)
	return false

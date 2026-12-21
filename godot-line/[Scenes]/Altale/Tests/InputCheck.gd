extends SceneTree

var frame := 0
var started := false
var pausedAt := 0.0
var restarted := false
var originalId := 0

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func press(code: Key):
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	Input.parse_input_event(key)
	var release := key.duplicate()
	release.pressed = false
	Input.parse_input_event(release)

func fail(message: String):
	push_error(message)
	quit(1)

func _process(_delta: float) -> bool:
	frame += 1
	if frame>740:
		fail("Input test timeout")
		return false
	if not current_scene:
		return false
	var level = current_scene
	if not started and frame>10:
		originalId = level.get_instance_id()
		started = true
		press(KEY_SPACE)
	elif restarted:
		if originalId!=level.get_instance_id() and level.player.checkGrounded():
			if level.running or level.player.gameStarts:
				fail("Restart did not reset player")
			else:
				print("INPUT OK start pause resume manual turn hit restart")
				quit(0)
	elif frame==27:
		press(KEY_SPACE)
	elif frame==145:
		if level.running or level.elapsed!=0. or level.player.gameStarts or level.entryTime>=0 or level.front.mode!="ready":
			fail("Unexpected launch")
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = true
		root.push_input(tap,true)
		tap.pressed = false
		root.push_input(tap,true)
	elif frame==155:
		if not level.running or level.front.visible:
			fail("Tap did not start or prompt still visible")
		press(KEY_P)
	elif frame==158:
		pausedAt = level.elapsed
	elif frame==170:
		if not level.paused or level.elapsed!=pausedAt:
			fail("Pause did not hold")
		press(KEY_P)
	elif frame==210:
		if not level.paused or level.front.mode!="countdown" or level.elapsed!=pausedAt:
			fail("Game advanced during countdown")
		press(KEY_SPACE)
		press(KEY_ESCAPE)
	elif frame==215:
		if level.front.mode!="pause" or level.inputTurns!=0 or level.countdown!=0.:
			fail("Cancel countdown")
		press(KEY_P)
	elif frame==390:
		if not level.paused or level.elapsed!=pausedAt or level.countdown<=0.:
			fail("Early resume")
	elif frame==401:
		if level.paused or level.elapsed<=pausedAt or level.inputTurns!=0:
			fail("Resume after three seconds")
	elif level.elapsed>=2.018 and level.inputTurns==0:
		press(KEY_SPACE)
	elif level.result:
		if level.inputTurns!=1 or level.elapsed<3.0 or level.elapsed>4:
			fail("Manual turn or second missed turn failed")
		else:
			restarted = true
			press(KEY_R)
	return false

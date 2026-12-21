extends SceneTree

var frames := 0
var held := 0
var pos := Vector3.ZERO
var time := 0.0

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func pauseKey():
	for pressed in [true,false]:
		var key := InputEventKey.new()
		key.keycode = KEY_P
		key.pressed = pressed
		Input.parse_input_event(key)

func _process(_delta: float) -> bool:
	frames += 1
	var stage = current_scene
	if frames>540:
		push_error("Drop check timeout")
		quit(1)
	elif stage and stage.running:
		if held==0 and stage.elapsed>41.42 and stage.player.linear_velocity.y < -1:
			pauseKey()
			held = 1
		elif stage.paused:
			if held==1:
				pos = stage.player.position
				time = stage.elapsed
			elif stage.player.position.distance_to(pos)>.005 or time!=stage.elapsed:
				push_error("Drift while suspended")
				quit(1)
			held += 1
			if held==32:
				pauseKey()
		elif held>=210 and stage.elapsed>42.5:
			var expected: int = stage.stamps.bsearch(stage.elapsed,false)-stage.stamps.bsearch(stage.chapters[stage.selected])
			if stage.result or not stage.player.checkGrounded() or stage.inputTurns!=expected:
				print("Landing pause: result=",stage.result," grounded=",stage.player.checkGrounded()," turns=",stage.inputTurns," expected=",expected)
				push_error("Landing after pause failed")
				quit(1)
			else:
				print("AIR PAUSE OK ",pos," landing ",stage.player.position)
				quit(0)
	return false

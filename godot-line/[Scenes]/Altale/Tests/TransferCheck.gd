extends SceneTree

const offsets := [0.,-.05,.05]
var attempt := 0
var ready := false
var falls := 0
var airborne := false
var failed := 0
var held: Transform3D
var frozen := false

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	var level = current_scene
	if not ready:
		if level.selected!=6:
			push_error("Run with --test --chapter=7")
			quit(1)
			return false
		level.front.showPage("")
		level.autoPlay = true
		level.playback = level.stamps.duplicate()
		for i in level.playback.size():
			if level.playback[i] in [97.,97.667,100.,101.]:
				level.playback[i] += offsets[attempt]
		ready = true
	var t: float = level.elapsed
	if t>96.9 and t<101.3:
		if not level.player.checkGrounded():
			airborne = true
		elif airborne:
			airborne = false
			if absf(level.player.position.y-(level.Relief.height(t)+.5))>.09:
				failed += 1
			falls += 1
	if t>104.01 and t<104.53:
		var engine: Node3D = level.sceneArt.express.coaches[0]
		if level.sceneArt.skyline.light.get_shader_parameter("clockStop")!=104.:
			failed += 1
		for hand in level.sceneArt.motion.clockHands:
			if hand.basis.y.normalized().dot(Vector3.UP)<.99999:
				failed += 1
		if frozen and not engine.transform.is_equal_approx(held):
			failed += 1
		held = engine.transform
		frozen = true
	if level.result or t>105.:
		if level.result or falls!=2 or not frozen or held==level.sceneArt.express.coaches[0].transform:
			failed += 1
		print("Transfer offset=",offsets[attempt]," landings=",falls," clock=",frozen," failures=",failed)
		attempt += 1
		if attempt==offsets.size():
			quit(1 if failed else 0)
		else:
			ready = false
			frozen = false
			airborne = false
			falls = 0
			reload_current_scene()
	return false

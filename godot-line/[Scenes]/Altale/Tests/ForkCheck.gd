extends SceneTree

var offsetIndex := 0
var offsets := [0.,-.05,.05,-.19,.19]
var filming := false
var state := 0
var stateTime := 0
var failures := 0
var frames := 0
var merge := Vector3.ZERO

func _initialize():
	AudioServer.set_bus_mute(0,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			filming = true
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	var level = current_scene
	frames += 1
	if state==4:
		if frames>=160 and Time.get_ticks_msec()-stateTime>150:
			quit(1 if failures else 0)
		return false
	if frames>1600:
		push_error("Run ForkCheck with --chapter=3 --test --mute")
		quit(1)
		return false
	if state==0:
		level.autoPlay = true
		level.front.showPage("")
		merge = level.point(48.)
		state = 1
	if level.elapsed>=45.85 and state==1:
		level.currentNote += 1
		level.stamps[level.currentNote] += offsets[offsetIndex]
		state = 2
	if level.elapsed>=47.85 and state==2:
		level.currentNote += 1
		state = 3
	if level.result or level.elapsed>=(51. if filming else 48.3):
		var miss: bool = absf(offsets[offsetIndex])>.1
		var ok: bool = level.result==miss and level.elapsed>46.75 and (level.treasure.bag & (1<<2))==0
		if not miss:
			var expected: Vector3 = level.point(level.elapsed) if filming else merge+Vector3.RIGHT*(level.elapsed-48.)*level.player.levelData.speed
			var delta: Vector3 = level.player.position-expected
			ok = ok and Vector2(delta.x,delta.z).length()<.92 and level.player.checkGrounded()
		print("FORK ",offsets[offsetIndex]," time=",level.elapsed," result=",level.result," ok=",ok)
		if not ok:
			failures += 1
		offsetIndex += 1
		if filming:
			quit(1 if failures else 0)
		elif offsetIndex==offsets.size():
			frames = 0
			stateTime = Time.get_ticks_msec()
			state = 4
		else:
			frames = 0
			state = 0
			reload_current_scene()
	return false

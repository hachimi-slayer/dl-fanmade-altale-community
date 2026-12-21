extends SceneTree

const routes := ["main","dense","long","sparse","missMain","missDense","straight"]
var taps: Array[float] = []
var selected := ""
var trials: Array = []
var failures := 0
var started := false
var frames := 0
var finish := -1

func _initialize():
	AudioServer.set_bus_mute(0,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--brook="):
			selected = arg.get_slice("=",1)
	for route in routes:
		if selected!="" and route!=selected:
			continue
		trials.append([route,.0])
		if route=="dense":
			for delay in [.067,.083]:
				trials.append([route,delay])
		if route in ["main","dense","long","sparse"]:
			trials.append([route,-.05])
			trials.append([route,.05])
			trials.append([route,.033])
			trials.append([route,-.033])
	if trials.is_empty():
		quit(1)
		return
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(step: float) -> bool:
	if finish>=0:
		if Time.get_ticks_msec()-finish>180:
			print("BROOK failures=",failures)
			quit(1 if failures else 0)
		return false
	if not current_scene:
		return false
	var level = current_scene
	var trial: Array = trials.front()
	var route: String = trial[0]
	var offset: float = trial[1]
	if not started:
		started = true
		level.autoPlay = true
		level.front.showPage("")
		level.currentNote = level.stamps.bsearch(16.)
		taps = level.stamps.slice(0,level.currentNote)
		if route in ["dense","missDense"]:
			taps = level.brook.taps.duplicate()
			taps.append_array(level.stamps.slice(level.stamps.bsearch(13.,false),level.currentNote))
		if route=="long":
			taps.assign(level.brook.longTaps)
		if route=="sparse":
			for stamp in [4.333,4.667,7.333,7.667]:
				taps.remove_at(taps.bsearch(stamp-.001))
		if route.begins_with("miss"):
			taps.resize(taps.bsearch(6.))
		if route=="straight":
			taps.resize(2)
	frames += 1
	var index: int = level.inputTurns
	var error := -offset if absf(offset)==.033 and index%2 else offset
	if offset>.05 and index>=6:
		error = 0.
	if level.running and index<taps.size() and level.elapsed+step*.5>=taps[index]+error:
		level.player.Turn()
	if level.result or level.elapsed>=16.23 or frames>2100:
		var missed := route.begins_with("miss") or route=="straight"
		var delta: Vector3 = level.player.position-level.point(level.elapsed)
		var drift := Vector2(delta.x,delta.z).length()
		var missedAt := 4. if route=="straight" else 6.
		var ok: bool = level.result and level.collisionReason=="HIT" and level.elapsed>=missedAt and level.elapsed<missedAt+.75
		if not missed:
			ok = not level.result and level.elapsed>=16.23 and drift<.94 and level.player.checkGrounded()
			ok = ok and level.inputTurns==taps.size()+1 and level.treasure.bag==(1 if route in ["dense","long"] else 0)
			ok = ok and level.player._currentDirection==level.inputTurns%2
		print("BROOK ",route," offset=",offset," t=",level.elapsed," pos=",level.player.position," drift=",drift," gem=",level.treasure.bag," ok=",ok)
		if not ok:
			failures += 1
		trials.pop_front()
		if trials.is_empty():
			finish = Time.get_ticks_msec()
		else:
			started = false
			frames = 0
			reload_current_scene()
	return false

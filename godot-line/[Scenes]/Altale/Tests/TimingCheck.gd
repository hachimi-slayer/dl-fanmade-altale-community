extends SceneTree

const cases := [
	[.04,0.],[-.04,0.],[.03,-1.],[-.03,-1.],
	[-.14,22.],[.14,22.],[-.14,51.],[.14,51.]
]
var trial := 0
var started := false
var failures := 0
var note := 0
var worst := 0.
var worstAt := 0.
var finished := -1

func _initialize():
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(step: float) -> bool:
	if finished>=0:
		if Time.get_ticks_msec()-finished>180:
			quit(1 if failures else 0)
		return false
	if not current_scene:
		return false
	var level = current_scene
	var error: float = cases[trial][0]
	var target: float = cases[trial][1]
	if not started:
		level.autoPlay = true
		level.front.showPage("")
		level.currentNote = level.stamps.size()
		note = 0
		worst = 0.
		started = true
	if not level.running:
		return false
	if not level.result and note<level.stamps.size():
		var stamp: float = level.stamps[note]
		if target<0 and note%2:
			error = -error
		if target>0 and not is_equal_approx(stamp,target):
			error = 0.
		if level.elapsed+step*.5>=stamp+error:
			var offset: Vector3 = level.player.position-level.waypoints[note+1]
			var residual := absf(offset.dot(level.directionFor(note))/level.player.levelData.speed-(level.elapsed-stamp))
			if residual>worst:
				worst = residual
				worstAt = stamp
			level.player.Turn()
			note += 1
	if level.result or (target>0 and level.elapsed>target+.65):
		var ok: bool = level.front.victory and note==level.stamps.size() and worst<.05
		if target>0:
			ok = level.result and level.collisionReason=="HIT" and level.elapsed>=target-.15 and level.elapsed<target+.65
		print("TIMING ",cases[trial]," time=",level.elapsed," worst=",worst," at=",worstAt," ok=",ok)
		if not ok:
			failures += 1
		trial += 1
		started = false
		if trial==cases.size():
			print("TIMING failures=",failures)
			finished = Time.get_ticks_msec()
		else:
			reload_current_scene()
	return false

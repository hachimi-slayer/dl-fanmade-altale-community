extends SceneTree

const bends := [
	[21.667, "HIT", "HIT"],
	[22., "HIT", "HIT"],
	[22.333, "HIT", "FALL"],
	[22.667, "FALL", "HIT"],
	[25.333, "HIT", "FALL"],
	[28.5, "HIT", "FALL"],
	[30.667, "FALL", "HIT"],
	[32., "HIT", "HIT"]
]
const offsets := [-.05, .05, -.14, .14, 0.0]
var trial := 0
var failures := 0
var initialized := false
var frames := 0
var stateTime := 0

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	if trial==bends.size()*offsets.size():
		frames += 1
		if frames>=180 and Time.get_ticks_msec()-stateTime>150:
			quit(1 if failures else 0)
		return false
	var level = current_scene
	var bend := floori(float(trial)/offsets.size())
	var due: float = bends[bend][0]
	var offset: float = offsets[trial%offsets.size()]
	if not initialized:
		var note: int = level.stamps.bsearch(due-.001)
		assert(absf(level.stamps[note]-due)<.001)
		level.stamps[note] += offset
		level.autoPlay = true
		initialized = true
		frames = 0
	frames += 1
	if frames>2400:
		push_error("Dock check timeout")
		quit(1)
		return false
	if offset==0 and level.elapsed>due-.08:
		level.autoPlay = false
	if not level.result and level.elapsed<due+1.25:
		return false
	var expectedDeath := offset==0 or absf(offset)>.1
	var passed: bool = level.result==expectedDeath and level.elapsed>=due+minf(offset,0)
	if expectedDeath:
		var expected: String = bends[bend][1 if offset<0 else 2]
		passed = passed and level.collisionReason==expected and level.elapsed<due+.7
	print("DOCK ",due," ",offset," ",level.collisionReason if level.result else "PASS"," ",level.elapsed," ok=",passed)
	if not passed:
		failures += 1
	trial += 1
	if trial==bends.size()*offsets.size():
		print("DOCK failures=",failures)
		frames = 0
		stateTime = Time.get_ticks_msec()
	else:
		initialized = false
		reload_current_scene()
	return false

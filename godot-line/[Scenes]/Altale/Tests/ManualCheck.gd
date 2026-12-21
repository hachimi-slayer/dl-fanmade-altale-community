extends SceneTree

const taps := [114.+2./3.,115.,115.+1./3.]
const trials := [[0.,0.,0.],[-.05,0.,0.],[.05,0.,0.],[0.,-.05,0.],[0.,.05,0.],[0.,0.,-.05],[0.,0.,.05],[-.2,0.,0.],[.2,0.,0.],[0.,0.,.2]]
var trial := 0
var frames := 0
var hit := -1
var failures := 0
var launch := 0.
var landed := 0.
var done := -1
var filming := false

func _initialize():
	AudioServer.set_bus_mute(0,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			filming = true
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if done>=0:
		if Time.get_ticks_msec()-done>180:
			print("MANUAL failures=",failures)
			quit(1 if failures else 0)
		return false
	if not current_scene:
		return false
	var level = current_scene
	frames += 1
	if frames>2400:
		push_error("Use --test --mute --chapter=7 at 60 fps")
		quit(1)
		return false
	if frames==1:
		level.autoPlay = true
		level.front.showPage("")
	var t: float = level.elapsed
	if hit==-1 and t>113.78:
		level.currentNote += 3
		hit = 0
	if hit>=0 and hit<3 and t+.0083>=taps[hit]+trials[trial][hit]:
		level.player.Turn()
		hit += 1
	if t>114.15:
		if launch==0. and not level.player.checkGrounded():
			launch = t
		if launch>0. and landed==0. and level.player.checkGrounded() and level.player.position.y < -11.:
			landed = t
	if level.result or t>=118.:
		var negative := trial>=7
		var ok: bool = level.result==negative and t>114.45
		if not negative:
			var delta: Vector3 = level.player.position-level.point(t)
			ok = ok and hit==3 and launch>115.35 and landed>launch+.32 and landed<116.2
			ok = ok and (level.treasure.bag & (1<<7))!=0
			ok = ok and Vector2(delta.x,delta.z).length()<1. and level.player.checkGrounded()
		print("HIGH ",trials[trial]," ",t," fall=",launch," land=",landed," ok=",ok)
		if not ok:
			failures += 1
		trial += 1
		if filming or trial==trials.size():
			done = Time.get_ticks_msec()
		else:
			frames = 0
			hit = -1
			launch = 0.
			landed = 0.
			reload_current_scene()
	return false

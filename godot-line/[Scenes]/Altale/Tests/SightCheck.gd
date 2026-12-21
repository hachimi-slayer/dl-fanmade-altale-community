extends SceneTree

var frame := -3
var total := 0
var blocked := 0
var last := -1.
var worst := 0
var streak := 0
var begin := 0.
var finish := 145.
var done := false
var schoolSamples := 0
var schoolPeak := 0
var firstPass := false
var secondPass := false
var withoutSchool := false

func _initialize():
	AudioServer.set_bus_mute(0,true)
	for arg in OS.get_cmdline_user_args():
		if arg=="--without-school":
			withoutSchool = true
		if arg.begins_with("--begin="):
			begin = arg.get_slice("=",1).to_float()
		if arg.begins_with("--until="):
			finish = arg.get_slice("=",1).to_float()
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	if not current_scene:
		return false
	if done:
		var checkBeats := not withoutSchool and begin<=59.42 and finish>=60.24
		var missed := checkBeats and not (firstPass and secondPass)
		print("Sight samples=",total," hidden=",blocked," longest=",worst," school=",schoolSamples," peak=",schoolPeak," beats=",firstPass,"/",secondPass)
		quit(1 if worst>1 or schoolPeak>8 or schoolSamples>15 or missed else 0)
		return false
	frame += 1
	if frame<0:
		return false
	var level = current_scene
	if "--guide" in OS.get_cmdline_user_args():
		level.preferences.guide = true
	var t := begin+frame*.05
	level.front.showPage("")
	level.elapsed = t
	var offset: float = level.Relief.height(t)
	for edge in level.Relief.edges:
		if t>=edge and t<edge+.82:
			offset = maxf(level.Relief.height(edge+1.),level.Relief.height(edge)-13.*pow(maxf(t-edge-.19,0.),2.))
	var pos: Vector3 = level.playbackPoint(t)+Vector3.UP*(offset+.5)
	if "--alternate" in OS.get_cmdline_user_args() and t>46. and t<48.:
		pos = level.point(46.)+Vector3.UP*(offset+.5)+Vector3.BACK*minf(1.,t-46.)*12.+Vector3.RIGHT*maxf(0.,t-47.)*12.
	if ("--upper" in OS.get_cmdline_user_args() or level.densePlayback) and t>114. and t<116.:
		var height := maxf(level.Relief.height(116.),level.Relief.height(114.)-13.*pow(maxf(t-115.48,0.),2.))
		pos = level.Crossings.upperPoint(level,t)+Vector3.UP*(height+.5)
	level.player.position = pos
	level.running = true
	level.cameraPose()
	if withoutSchool:
		level.sceneArt.silverRun.hide()
	level.treasure.advance(pos,t)
	level.running = false
	if t>=finish:
		done = true
	if t<76.27 or t>84.84:
		check(t,level.camera.unproject_position(pos))
	return false

func check(time: float, center: Vector2):
	await RenderingServer.frame_post_draw
	total += 1
	var pic := root.get_texture().get_image()
	var visible := 0
	var xy := Vector2i(center*Vector2(pic.get_size())/root.get_visible_rect().size)
	for x in range(xy.x-2,xy.x+3):
		for y in range(xy.y-2,xy.y+3):
			if x>=0 and y>=0 and x<pic.get_width() and y<pic.get_height():
				var c := pic.get_pixel(x,y)
				if c.r>.69 and c.g>.51 and c.b<c.g-.085:
					visible += 1
	if visible>=12:
		streak = 0
		return
	streak += 1
	if not withoutSchool and time>=59.42 and time<=60.24:
		firstPass = firstPass or absf(time-59.667)<=.05
		secondPass = secondPass or absf(time-60.)<=.05
		schoolSamples += 1
		schoolPeak = maxi(streak,schoolPeak)
		return
	worst = maxi(worst,streak)
	blocked += 1
	if time-last>.32:
		var path := ProjectSettings.globalize_path("res://../altale-review/hidden-%d.jpg"%roundi(time*100))
		pic.save_jpg(path,.92)
		print("Inspect ",time," ",xy," count=",visible)
		last = time

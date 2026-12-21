extends SceneTree

const Treasures = preload("res://[Scenes]/Altale/Treasures.gd")

var frames := 0
var passed := 0
var captures := {}
var last := 0
var failures := 0
var finishFrame := -1

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _process(_delta: float) -> bool:
	frames += 1
	if not current_scene or frames<6:
		return false
	var level = current_scene
	var track = level.treasure
	if frames==6:
		checkEdges(level)
		checkMilestones(level)
		level.action("autoplay")
		var afterJoin: Array = level.playback.slice(level.playback.bsearch(10.),level.playback.bsearch(114.))
		if afterJoin!=level.stamps.slice(level.stamps.bsearch(10.),level.stamps.bsearch(114.)):
			failures += 1
	if track.allowed or not level.showcase:
		failures += 1
	if level.result or frames>10000:
		if finishFrame<0:
			if level.player.SoundTrack:
				level.player.SoundTrack.stop()
			finishFrame = frames
		if frames-finishFrame<180:
			return false
		print("PICKUPS ",passed," mask=",track.bag," failures=",failures)
		quit(0 if passed==13 and track.bag==8191 and level.front.victory and not failures else 1)
		return false
	for index in track.times.size():
		var stamp: float = track.times[index]
		if index<10 and not track.items[index].global_basis.y.normalized().is_equal_approx(Vector3.UP):
			failures += 1
		var bit: int = 1<<index
		if (track.bag & bit) and not (last & bit):
			passed += 1
			if level.front.visible or track.items[index].visible!=(index>=10) or absf(level.elapsed-stamp)>.14:
				failures += 1
			print("ITEM ",index," t=",level.elapsed," expected=",stamp," hud=",level.front.visible)
		if "--pictures" in OS.get_cmdline_user_args():
			for step in ([0,1,2] if index>=10 else [0,1]):
				var key: int = index+13*step
				if not captures.has(key) and level.elapsed>=stamp+[-.52,.18,.53][step]:
					captures[key] = true
					root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../altale-review/item-%02d.png"%key))
	last = track.bag
	return false

func checkMilestones(level):
	var track = level.treasure
	if track.markers.size()!=4:
		failures += 1
	for index in track.markers.size():
		var marker: Label3D = track.markers[index]
		var stamp: float = track.milestones[index]
		var center := Vector2(marker.position.x,marker.position.z)
		var nearby := false
		for segment in range(level.stamps.bsearch(stamp-1.6),level.stamps.bsearch(stamp+1.6)+1):
			var start: Vector3 = level.waypoints[segment]
			var end: Vector3 = level.waypoints[segment+1]
			var nearest := Geometry2D.get_closest_point_to_segment(center,Vector2(start.x,start.z),Vector2(end.x,end.z))
			var distance := center.distance_to(nearest)
			nearby = nearby or distance<7.
			if distance<2.8:
				failures += 1
				print("Progress overlaps route: ",marker.text," ",distance)
		if not nearby:
			failures += 1

func checkEdges(level):
	var probe := Treasures.new()
	probe.recordPath = ProjectSettings.globalize_path("res://../altale-review/treasure-test.cfg")
	probe.build(level,{})
	probe.saved = 0
	probe.bestPercent = 0
	probe.allowed = true
	var sequence := probe.times.duplicate()
	sequence.sort()
	for moment in sequence:
		var index := probe.times.find(moment)
		if index>=10:
			checkCrown(probe,index-10)
			continue
		var stamp: float = probe.times[index]
		var point := probe.points[index]
		var radius := .9
		var checkpoint := probe.checkpoint
		var previousBag := probe.bag
		var expected := previousBag | (1<<index)
		for offset in [radius+.02,-radius-.02,0.]:
			var center: Vector3 = point+Vector3.RIGHT*offset
			if offset==0.:
				center -= Vector3.UP*2.
			probe.previous = center-Vector3.BACK*2.
			probe.advance(center+Vector3.BACK*2.,stamp)
			if probe.bag!=previousBag or not probe.items[index].visible or probe.checkpoint!=checkpoint:
				failures += 1
		var inside := point+Vector3.RIGHT*(radius-.02)
		probe.previous = inside-Vector3.BACK*2.
		probe.advance(inside+Vector3.BACK*2.,stamp)
		if expected==8191:
			if probe.saved!=previousBag:
				failures += 1
			probe.saveBest(true)
		if probe.bag!=expected or probe.items[index].visible or probe.saved!=expected:
			failures += 1
		var record := ConfigFile.new()
		if record.load(probe.recordPath)!=OK or record.get_value("altale","items",0)!=expected:
			failures += 1
	checkRecords(probe)
	for item in probe.items+probe.models+probe.markers:
		item.queue_free()
	print("EDGE CHECKS ",probe.times.size()*4," errors=",failures)

func checkRecords(probe: Treasures):
	probe.bag = 5056
	probe.saveBest(true)
	var record := ConfigFile.new()
	if probe.saved!=8191 or record.load(probe.recordPath)!=OK or record.get_value("altale","items",0)!=8191:
		failures += 1
	probe.saved = 0
	for score in [1025,1026,2048,512]:
		probe.bag = score
		probe.saveBest()
		if probe.saved!=1025:
			failures += 1
	probe.bag = 5056
	probe.saveBest(true)
	if probe.saved!=5056 or probe.crownCount(probe.saved)!=1 or probe.gemCount(probe.saved)!=4:
		failures += 1
	checkProgress(probe)

func checkProgress(probe: Treasures):
	var legacy := ConfigFile.new()
	legacy.set_value("altale","items",1025)
	legacy.save(probe.recordPath)
	probe.saved = probe.loadBest()
	if probe.bestPercent!=25 or probe.legacyPercent(8191)!=100 or probe.legacyPercent(0)!=0:
		failures += 1
	probe.bag = 0
	probe.saveBest(false,probe.duration*.657)
	probe.saveBest(false,probe.duration*.4)
	probe.allowed = false
	probe.saveBest(true)
	probe.saved = probe.loadBest()
	if probe.saved!=1025 or probe.bestPercent!=65:
		failures += 1
	probe.allowed = true
	probe.bag = 8191
	probe.saveBest(false,probe.duration)
	probe.saved = probe.loadBest()
	if probe.saved!=1025 or probe.bestPercent!=99:
		failures += 1
	probe.saveBest(true)
	probe.saved = probe.loadBest()
	if probe.saved!=8191 or probe.bestPercent!=100:
		failures += 1

func checkCrown(probe: Treasures, i: int):
	var stamp: float = probe.crowns[i]
	var mark := probe.items[10+i]
	var before := probe.bag
	var side := probe.points[10+i]+Vector3.RIGHT*2.4
	probe.previous = side
	probe.advance(side,stamp-.01)
	if probe.bag!=before or mark.material_override.albedo_color!=probe.silver:
		failures += 1
	probe.advance(side,stamp+.01)
	if probe.checkpoint!=stamp or probe.bag!=(before | (1<<(10+i))):
		failures += 1
	probe.advance(side,stamp+.2)
	if not mark.visible or mark.material_override.albedo_color in [probe.gold,probe.silver] or not probe.models[i].visible or mark.position.distance_to(side)>10.:
		failures += 1
	probe.advance(side,stamp+.6)
	if probe.saved!=probe.bag or probe.models[i].visible or mark.material_override.albedo_color!=probe.gold:
		failures += 1

extends SceneTree

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
var frames := 0
var failures := 0
var probing := false
var sampled := false
var finished := -1
var stateTime := 0
var reference: Vector3
var space: PhysicsDirectSpaceState3D
var ray := PhysicsRayQueryParameters3D.new()
var head := PhysicsShapeQueryParameters3D.new()

func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func solid(pos: Vector3) -> bool:
	head.transform = Transform3D(Basis.IDENTITY,pos+Vector3.UP*.5)
	return not space.intersect_shape(head,1).is_empty()

func supported(pos: Vector3) -> bool:
	ray.from = pos+Vector3.UP*.18
	ray.to = pos-Vector3.UP*.18
	return not space.intersect_ray(ray).is_empty()

func _physics_process(_delta: float) -> bool:
	frames += 1
	if frames<6:
		return false
	var level = current_scene
	if finished>=0:
		if frames-finished>=180 and Time.get_ticks_msec()-stateTime>150:
			quit(1 if failures else 0)
		return false
	if frames==6 and "--beats" in OS.get_cmdline_user_args():
		# Only shift input timestamps after the physical scene is built.
		var index: int = level.stamps.bsearch(53.66)
		for beat in [53.66667,53.88889,54.,55.33333,55.66667,56.,57.,57.66667,58.]:
			level.stamps[index] = beat
			index += 1
		level.autoPlay = true
	if "--beats" in OS.get_cmdline_user_args():
		if level.result or level.elapsed>=58.2 or frames>5000:
			print("timing beats ",level.elapsed," drift=",level.maxDrift," collision=",level.result)
			quit(0 if not level.result and level.elapsed>=58.2 else 1)
		return false
	if probing:
		if not sampled and level.elapsed>=17.75:
			var distance: float = level.player.position.distance_to(reference)
			var grounded: bool = level.player.checkGrounded()
			print("Channel probe t=",level.elapsed," displacement=",distance," grounded=",grounded)
			if not grounded or distance<2.0 or not supported(level.player.position-Vector3.UP*.5):
				failures += 1
			sampled = true
		if level.result or level.elapsed>=19.0 or frames>1600:
			var bankHit: bool = level.result and level.collisionReason=="HIT" and level.elapsed>17.75 and level.elapsed<18.
			if not sampled or not bankHit:
				failures += 1
			print("Channel failures=",failures," time=",level.elapsed," result=",level.result," reason=",level.collisionReason)
			if level.player.SoundTrack:
				level.player.SoundTrack.stop()
			finished = frames
			stateTime = Time.get_ticks_msec()
		return false
	space = level.get_world_3d().direct_space_state
	ray.collision_mask = 2
	head.shape = level.player.get_node("Area3D/CollisionShape3D").shape
	head.collision_mask = 4
	head.collide_with_areas = true
	head.collide_with_bodies = false
	for i in level.stamps.size():
		var t: float = level.stamps[i]
		if t<54. or t>57.98:
			continue
		var limits := []
		for side in [-1,1]:
			var limit := 150
			for frame in range(0,ceili((level.stamps[i+1]-t)*120)):
				var p: Vector3 = level.point(t+frame/120.)+Vector3.UP*Relief.height(t)
				for ms in range(5,limit,5):
					if solid(p+Vector3(-1,0,1)*side*ms*.001*level.player.levelData.speed):
						limit = ms
						break
			limits.append(limit)
		if t<57.97 and limits.min()<100:
			failures += 1
		print("timing ",t," ",limits)
	for region in [Vector2(0.0,14.4),Vector2(14.4,21.667),Vector2(32.,40.),Vector2(54.,65.667)]:
		var clear := 0
		var gaps := 0
		var loose := []
		var widest := 0.
		for frame in range(roundi(region.x*60),roundi(region.y*60)):
			var time := frame/60.
			var origin: Vector3 = level.point(time)+Vector3.UP*Relief.height(time)
			if not supported(origin) or solid(origin):
				failures += 1
			for direction in [-1,1]:
				for step in range(1,49):
					var candidate: Vector3 = origin+level.lateral*(direction*step*.125)
					if solid(candidate):
						break
					if not supported(candidate):
						if gaps<2:
							print("gap=",time," offset=",direction*step*.125)
						gaps += 1
						break
					clear += 1
		for index in level.stamps.size():
			var time: float = level.stamps[index]
			if time<region.x or time>region.y:
				continue
			var origin: Vector3 = level.waypoints[index+1]+Vector3.UP*Relief.height(time)
			var forward: Vector3 = (level.waypoints[index+1]-level.waypoints[index]).normalized()
			var reach := ceili(((5.-time)*level.player.levelData.speed+3.)/.2) if time==4.333 else 31
			for step in range(1,reach+1):
				var candidate := origin+forward*(step*.2)
				if solid(candidate):
					break
				widest = maxf(widest,step*.2)
				if not supported(candidate) or step==reach:
					loose.append(time)
					break
		print("Basin ",region," open=",clear," gaps=",gaps," max miss travel=",widest," escaped=",loose)
		failures += gaps+loose.size()
	reference = level.point(17.75)+Vector3.UP*.5
	var bend: int = level.stamps.bsearch(17.66)
	level.stamps[bend] -= .14
	level.autoPlay = true
	probing = true
	return false

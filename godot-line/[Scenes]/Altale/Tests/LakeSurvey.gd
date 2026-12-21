extends SceneTree
var frames := 0
func _initialize():
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func _physics_process(_delta: float) -> bool:
	frames += 1
	if frames==4:
		for section in current_scene.sceneArt.sections:
			section.animate(35.)
	if frames<6:
		return false
	var level = current_scene
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = .51
	query.shape = sphere
	query.collision_mask = 6
	query.collide_with_areas = true
	var shoal = level.sceneArt.dreams
	var failures := 0
	var samples := 0
	for frame in range(15*60,23*60):
		var time := frame/60.
		shoal.leap(time,Vector3.ZERO)
		for index in shoal.carp.size():
			var fish: Node3D = shoal.carp[index]
			if not fish.visible:
				continue
			for part in [-5.,-2.,0.,3.]:
				var point := fish.to_global(Vector3.BACK*part)
				if point.y<-.25:
					continue
				if point.distance_to(level.point(time)+Vector3.UP*.5)<1.35:
					failures += 1
				query.transform = Transform3D(Basis.IDENTITY,point)
				samples += 1
				for hit in space.intersect_shape(query,8):
					if hit.collider==level.road and hit.collider.get_child(hit.shape).is_in_group("LakeSurface"):
						continue
					if failures<12:
						print("Fish ",index," blocked at ",time," ",point)
					failures += 1
					break
	print("Koi samples=",samples," blocked=",failures)
	var sky = level.sceneArt.skyline
	var hull := BoxShape3D.new()
	hull.size = Vector3(1.98,4.15,5.35)
	query.shape = hull
	var blocked := 0
	var positions := 0
	for frame in range(18*30,34*30):
		var time := frame/30.
		sky.animate(time)
		for vessel in sky.boats:
			var body: Transform3D = vessel.global_transform.orthonormalized()
			body.origin += Vector3.UP*1.65
			query.transform = body
			positions += 1
			for hit in space.intersect_shape(query,16):
				if hit.collider==level.road and hit.collider.get_child(hit.shape).is_in_group("LakeSurface"):
					continue
				if blocked<3:
					print("Hull contact ",time," ",body.origin," ",hit.collider)
				blocked += 1
				break
	print("Berths sampled=",positions," blocked=",blocked)
	quit(0 if samples>0 and positions>0 and failures+blocked==0 else 1)
	return false

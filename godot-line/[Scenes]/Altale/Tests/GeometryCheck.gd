extends SceneTree

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
var frames := 0
var failures := 0

func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("GeometryCheck needs a renderer to read MultiMesh transforms")
		quit(1)
		return
	AudioServer.set_bus_mute(0,true)
	change_scene_to_file("res://[Scenes]/Altale/Altale.tscn")

func matches(node: CollisionShape3D, mesh: Mesh, basis: Basis) -> bool:
	if node.shape is BoxShape3D:
		return mesh is BoxMesh and node.basis.scaled_local(node.shape.size).is_equal_approx(basis)
	if not node.shape is ConvexPolygonShape3D or mesh is BoxMesh:
		return false
	var points: PackedVector3Array = node.shape.points
	var local := node.basis.inverse()*basis
	for vertex in mesh.get_faces():
		var target := local*vertex
		var found := false
		for point in points:
			if point.distance_squared_to(target)<.000001:
				found = true
				break
		if not found:
			return false
	return true

func checkModels(level):
	var pending := {}
	var decks := 0
	var obstacles := 0
	var groups: Array = level.sceneArt.obstacleGroups.values()
	groups.append(level.road)
	for group in groups:
		for node in group.get_children():
			if node is CollisionShape3D:
				if group==level.road:
					decks += 1
				else:
					obstacles += 1
				if not pending.has(node.position):
					pending[node.position] = []
				pending[node.position].append(node)
	for parent in [level.road,level]:
		for node in parent.get_children():
			if not node is MultiMeshInstance3D:
				continue
			var batch: MultiMesh = node.multimesh
			for index in batch.instance_count:
				var pose := batch.get_instance_transform(index)
				if not pending.has(pose.origin):
					continue
				var candidates: Array = pending[pose.origin]
				for collider in candidates:
					if matches(collider,batch.mesh,pose.basis):
						candidates.erase(collider)
						break
				if candidates.is_empty():
					pending.erase(pose.origin)
	for pos in pending:
		print("Model mismatch ",pos)
		failures += pending[pos].size()
	if decks==0 or obstacles==0:
		failures += 1
	print("Decks=",decks," obstacles=",obstacles," mismatches=",failures)

func checkJoints(level, space: PhysicsDirectSpaceState3D):
	var boards: Array[AABB] = []
	var circles: Array[Vector4] = []
	for node in level.road.get_children():
		if not node is MultiMeshInstance3D:
			continue
		var batch: MultiMesh = node.multimesh
		for index in batch.instance_count:
			var pose := batch.get_instance_transform(index)
			if absf(pose.basis.y.length()-.1)<.001 and pose.basis.x.length()>2.1:
				if batch.mesh is CylinderMesh and batch.mesh.radial_segments==16:
					circles.append(Vector4(pose.origin.x,pose.origin.y,pose.origin.z,pose.basis.x.length()*.5*cos(PI/16)))
					continue
				if not batch.mesh is BoxMesh:
					continue
				var bounds: AABB = pose*batch.mesh.get_aabb()
				boards.append(bounds.grow(.018))
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = 2
	var joints := 0
	var exposed := 0
	var missing := 0
	for index in level.stamps.size():
		var stamp: float = level.stamps[index]
		var center: Vector3 = level.waypoints[index+1]+Vector3.UP*Relief.height(stamp)
		var timber: bool = (stamp>=level.sceneArt.boarding and stamp<=level.sceneArt.departure) or (stamp>=75.8 and stamp<95.) or stamp>=107.6
		var margin := 1.03 if stamp<40 else 1.42
		for along in [-1,0,1]:
			for across in [-1,0,1]:
				var pos := center+Vector3(along,0,across)*margin
				ray.from = pos+Vector3.UP*.15
				ray.to = pos-Vector3.UP*.15
				if space.intersect_ray(ray).is_empty():
					print("No support at ",stamp," ",pos)
					missing += 1
				if not timber:
					continue
				var covered := false
				for board in boards:
					if board.has_point(pos):
						covered = true
						break
				if not covered:
					for disc in circles:
						if absf(pos.y-disc.y)<.073 and Vector2(pos.x-disc.x,pos.z-disc.z).length()<=disc.w:
							covered = true
							break
				if not covered:
					print("Exposed corner at ",stamp," ",pos)
					exposed += 1
		joints += 1
	failures += missing+exposed
	print("Joints=",joints," unsupported=",missing," exposed=",exposed)

func checkMotion(level):
	var tested := 0
	for section in level.sceneArt.sections:
		var drawings := 0
		var supports := 0
		var stamp: float = section.cue-1.6
		section.animate(stamp)
		var motion: Transform3D = section.pose(section.progressAt(stamp))
		if motion.is_equal_approx(Transform3D.IDENTITY):
			failures += 1
		for index in section.parts.size():
			var part: Node3D = section.parts[index]
			if part is MultiMeshInstance3D:
				drawings += 1
			elif part is CollisionShape3D and part.get_parent()==level.road:
				supports += 1
			var expected: Transform3D = motion*section.poses[index]
			if not part.transform.basis.is_equal_approx(expected.basis) or part.position.distance_to(expected.origin)>.0002:
				print("Mismatched motion at ",section.cue," node=",part.name)
				failures += 1
		section.animate(section.cue-.95)
		for index in section.parts.size():
			if section.parts[index].transform!=section.poses[index]:
				failures += 1
		if not drawings or not supports:
			failures += 1
		tested += 1
	print("Moving sections=",tested," failures=",failures)

func _physics_process(_delta: float) -> bool:
	frames += 1
	if frames<6:
		return false
	var level = current_scene
	checkModels(level)
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	checkJoints(level,space)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = level.player.get_node("Area3D/CollisionShape3D").shape
	if not query.shape.size.is_equal_approx(level.player.mesh.get_aabb().size):
		push_error("Head contact box differs from the visible mesh")
		failures += 1
	query.collision_mask = 4
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var ignored: Array[RID] = []
	for gate in level.sceneArt.motion.gates+level.sceneArt.mechanisms.halves:
		for child in gate.get_children():
			if child is Area3D:
				ignored.append(child.get_rid())
	query.exclude = ignored
	var samples := 0
	var hits := {}
	for frame in range(ceili(level.finishTime*60)):
		var time := frame/60.0
		var edge := Relief.edges.bsearch(time,false)-1
		if edge>=0 and time<Relief.edges[edge]+.85:
			continue
		var center: Vector3 = level.point(time)+Vector3.UP*(Relief.height(time)+.5)
		for offset in [-.05,0.0,.05]:
			var pos: Vector3 = center+Vector3(1,0,-1)*offset*level.player.levelData.speed
			query.transform = Transform3D(Basis.IDENTITY,pos)
			var contacts := space.intersect_shape(query,1)
			samples += 1
			if not contacts.is_empty():
				var hit: Dictionary = contacts[0]
				var key := Vector2i(hit.collider_id,hit.shape)
				if not hits.has(key):
					print("Blocked ",time," offset=",offset," at ",pos," obstacle=",hit.collider.get_child(hit.shape).global_position)
					hits[key] = true
				failures += 1
	print("Static clearance samples=",samples," failures=",failures)
	checkMotion(level)
	quit(1 if failures else 0)
	return false

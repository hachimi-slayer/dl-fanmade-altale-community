extends RefCounted

const water := -14.07
const up := Vector3.UP
var sky := MeshInstance3D.new()
var shower := MultiMeshInstance3D.new()
var fire := ShaderMaterial.new()
var night := ShaderMaterial.new()
var impacts: Array[Vector4] = []

func build(art):
	var level = art.root
	night.shader = preload("res://[Scenes]/Altale/Shaders/Night.gdshader")
	var dome := SphereMesh.new()
	dome.radius = 78.
	dome.height = 156.
	sky.mesh = dome
	sky.material_override = night
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.camera.add_child(sky)
	var landings := {126057:-.35,128345:-.2,135209:-.46,137016:.71,140267:.79}
	for section in art.sections:
		var stamp := roundi(section.cue*1000.)
		if not landings.has(stamp):
			continue
		var impact: float = section.cue-2.47
		var age := .47
		var touch: Vector3 = section.pose(section.progressAt(impact+age))*section.origin
		var radius := 10.4*(1.-exp(-age*1.45))
		var center: Vector3 = touch+(-art.ahead).rotated(up,landings[stamp])*radius
		impacts.append(Vector4(center.x,center.z,impact,1.))
	var beats := [127.34,129.16,131.33,136.72,139.61,140.69,141.41]
	var offsets := [-9.,7.,-10.,-7.,-9.,-9.,8.]
	for i in beats.size():
		var t: float = beats[i]
		var point: Vector3 = level.point(t+.84)+art.side*offsets[i]
		impacts.append(Vector4(point.x,point.z,t,1.))
	var rng := RandomNumberGenerator.new()
	rng.seed = 141351
	for i in 39:
		var t := 141.84+i*.192+rng.randf_range(-.07,.07)
		var reach := rng.randf_range(9.,57.)
		var signValue := 1. if i%2 else -1.
		var right: Vector3 = level.finishDirection.cross(up)
		var pos: Vector3 = level.point(t)+level.finishDirection*reach+right*signValue*rng.randf_range(8.,18.+reach*.57)
		impacts.append(Vector4(pos.x,pos.z,t,1.-smoothstep(0.,74.,reach)*.59))
	fire.shader = preload("res://[Scenes]/Altale/Shaders/Meteor.gdshader")
	shower.multimesh = MultiMesh.new()
	shower.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	shower.multimesh.use_custom_data = true
	var mesh := PlaneMesh.new()
	mesh.size = Vector2.ONE*2.
	mesh.subdivide_depth = 6
	shower.multimesh.mesh = mesh
	shower.multimesh.instance_count = impacts.size()*3
	shower.material_override = fire
	shower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shower.extra_cull_margin = 66.
	level.add_child(shower)
	for i in impacts.size():
		var hit := impacts[i]
		var front: Vector3 = art.ahead.lerp(level.finishDirection,smoothstep(139.,144.,hit.z)).normalized()
		var across := front.cross(up)
		var basis := Basis(across,up,-front)
		var origin := Vector3(hit.x,water,hit.y)
		for mode in 3:
			shower.multimesh.set_instance_transform(3*i+mode,Transform3D(basis,origin))
			shower.multimesh.set_instance_custom_data(3*i+mode,Color(hit.z,hit.w,mode,sin(i*10.4)))

func animate(time: float):
	sky.visible = time>121.
	shower.visible = time>121. and time<152.
	if sky.visible:
		night.set_shader_parameter("song",time)
	if shower.visible:
		fire.set_shader_parameter("song",time)

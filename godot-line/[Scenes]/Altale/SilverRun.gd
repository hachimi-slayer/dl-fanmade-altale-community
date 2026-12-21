extends MultiMeshInstance3D

const start := 58.69
const end := 60.98
const firstBeat := 59.667
const lastBeat := 60.
const count := 62
const back := Color("10334c")
const flank := Color("318a98")
var paths: Array[Vector4] = []

func face(surface: SurfaceTool, first: Vector2, second: Vector2, third: Vector2, tint: Color):
	surface.set_color(tint)
	for point: Vector2 in [first,second,third]:
		surface.add_vertex(Vector3(point.x,point.y,0.))

func minnow() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nose := Vector2(.5,.005)
	var tail := Vector2(-.26,0.)
	var spine := Vector2(.13,.027)
	var crown := Vector2(.12,.139)
	var belly := Vector2(.17,-.109)
	face(surface,tail,Vector2(-.51,.153),Vector2(-.426,0.),flank)
	face(surface,tail,Vector2(-.426,0.),Vector2(-.48,-.12),back)
	face(surface,Vector2(-.145,.059),Vector2(-.16,.184),crown,back)
	face(surface,tail,spine,crown,back)
	var brow := Vector2(.361,.083)
	face(surface,spine,brow,crown,back.lightened(.07))
	face(surface,spine,nose,brow,back)
	face(surface,tail,spine,belly,flank)
	face(surface,belly,spine,nose,flank.darkened(.17))
	face(surface,Vector2(.18,-.015),Vector2(-.042,-.13),Vector2(.075,-.028),back)
	return surface.commit()

func build():
	var material := ShaderMaterial.new()
	material.shader = preload("res://[Scenes]/Altale/Shaders/SilverRun.gdshader")
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = minnow()
	multimesh.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 59667
	for index in count:
		var beat := rng.randf_range(firstBeat-.14,lastBeat+.13)
		var spread := rng.randfn(0.,.116)
		var depth := rng.randf_range(3.8,9.6)
		var length := rng.randf_range(.94,1.54)
		if index<2:
			beat = firstBeat if index==0 else lastBeat
			spread = 0.
			depth = 3.1
			length = 1.38
		paths.append(Vector4(beat,spread,depth,length))
		multimesh.set_instance_color(index,Color.WHITE.lerp(Color("62b8e7"),rng.randf_range(.0,.7)))
	hide()

func swim(time: float):
	visible = time>start and time<end
	if not visible:
		return
	material_override.set_shader_parameter("song",time)
	for index in count:
		var lane := paths[index]
		var age := time-lane.x
		var phase := index*2.4+age*5.4
		var depth := lane.z+age*age*3.4
		var along := .136+age*(1.86+.19*cos(index*4.1))
		var rise := -.213+lane.y+age*.17+.028*sin(phase)
		var pos := Vector3(along*lane.z,rise*lane.z,-depth)
		var yaw := .22*sin(phase*1.6)
		var turn := Basis(Vector3.BACK,.09+.077*cos(phase))*Basis(Vector3.UP,yaw)
		var size := lane.w*smoothstep(start,start+.32,time)*(1.-smoothstep(end-.36,end,time))
		multimesh.set_instance_transform(index,Transform3D(turn.scaled(Vector3.ONE*maxf(.001,size)),pos))

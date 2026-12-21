extends MeshInstance3D

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
const lift := Vector3.UP*.11
const radius := .53
const corners := [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,-1),Vector2(1,1),Vector2(-1,1)]
var ink := ShaderMaterial.new()
var lastTurn := 0.

func build(level):
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ink.shader = preload("res://[Scenes]/Altale/Shaders/Guide.gdshader")
	material_override = ink
	lastTurn = level.stamps.back()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var speed: float = level.player.levelData.speed
	var start := 0.
	var startLead := 2.8
	for index in level.stamps.size():
		var end: float = level.stamps[index]
		var lead := 2.8
		if index>=5:
			lead = minf(lead,maxf(.85,end-level.stamps[index-5]+.12))
		for section in level.sceneArt.sections:
			lead = minf(lead,.83+absf(end-section.cue))
		var axis: Vector3 = level.directionFor(index)
		var point: Vector3 = level.waypoints[index]+lift+Vector3.UP*Relief.height(start)
		var length := (end-start)*speed
		var first := radius if index else 0.
		if Relief.isEdge(start):
			stripe(surface,point,axis,first,1.8,start,speed,startLead,startLead)
			first = 6.
			point.y = Relief.height(end)+lift.y
		if start==76.:
			stripe(surface,point,axis,first,.28*speed,start,speed,startLead,startLead)
			first = (85.-start)*speed
			startLead = lead
		stripe(surface,point,axis,first,length-radius,start,speed,startLead,lead)
		var bend: Vector3 = level.waypoints[index+1]+lift+Vector3.UP*Relief.height(end)
		for corner in corners:
			surface.set_uv(corner)
			surface.set_uv2(Vector2(end,-lead))
			surface.add_vertex(bend+Vector3(corner.x,0.,corner.y)*radius)
		start = end
		startLead = lead
	mesh = surface.commit()

func stripe(surface: SurfaceTool, point: Vector3, axis: Vector3, first: float, last: float, stamp: float, speed: float, nearLead: float, farLead: float):
	var across := axis.cross(Vector3.UP)*.17
	for corner in corners:
		var distance := first if corner.y<0 else last
		surface.set_uv(corner)
		surface.set_uv2(Vector2(stamp+distance/speed,nearLead if corner.y<0 else farLead))
		surface.add_vertex(point+axis*distance+across*corner.x)

func updateTime(time: float):
	visible = time<lastTurn+.05 and (time<76.3 or time>84.9)
	if visible:
		ink.set_shader_parameter("clock",time)

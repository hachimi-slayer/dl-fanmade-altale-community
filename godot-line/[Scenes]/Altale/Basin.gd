extends RefCounted

const Rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const up := Vector3.UP
var speed := 12.0
var axis: Vector3
var side: Vector3
var random := RandomNumberGenerator.new()
var material := StandardMaterial3D.new()

func surfaces(art: RefCounted, road: StaticBody3D):
	var level: Node3D = art.root
	var start: Vector3 = level.point(art.boarding)
	var end: Vector3 = level.point(art.departure)
	var lip: Vector3 = level.waypoints[level.stamps.bsearch(39.96)+1]
	var upper := start.z+1.58
	var lower := end.z-1.58
	var outlet := lip.z+1.58
	art.lake.set_shader_parameter("sills",Vector3(upper,lower,outlet))
	art.chunk = -1
	art.deck(road,Vector3(87,0,(upper-48)*.5),Vector3(310,.7,upper+48),0.,Color.WHITE,7)
	art.deck(road,Vector3(240,0,(lower+outlet)*.5),Vector3(248,.7,outlet-lower),0.,Color.WHITE,7)
	for span in [Vector2(upper,upper+4),Vector2(upper+4,lower-4),Vector2(lower-4,lower),Vector2(outlet,outlet+4),Vector2(outlet+4,outlet+42)]:
		var center := Vector3(210,-.97,(span.x+span.y)*.5)
		art.put(center,Vector3(282,.7,span.y-span.x),Color.WHITE,7)
	var shelf: Vector3 = level.waypoints[level.stamps.bsearch(53.9)+1]
	var trench: Vector3 = level.waypoints[level.stamps.bsearch(65.4)+1]
	art.chunk = 13
	art.deck(road,(shelf+trench)*.5-up*4+Vector3.BACK*.48,Vector3(trench.x-shelf.x+64,.52,trench.z-shelf.z+3.96),0.,Color.WHITE,9)

func build(art: RefCounted):
	speed = art.root.player.levelData.speed
	axis = art.ahead
	side = art.side
	random.seed = 2409
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.94
	for interval in [Vector2(-7,76),Vector2(106,165)]:
		var start: float = interval.x
		while start<interval.y:
			strip(art.root,start,minf(start+5,interval.y))
			start += 5
	var center := Rail.anchor(141.7,speed)
	art.chunk = 29
	art.put(center-up*2.6,Vector3(510,1,74.*speed/sqrt(2.0)),Color.WHITE,7,PI/4)
	art.flush(art.root)

func sampleHeight(time: float, across: float, dist: float) -> float:
	var folds := sin(across*0.19+time)+cos(across*0.12-time*1.8)+sin(time*0.6+across*0.86)*0.4
	var cliffs := smoothstep(9,39,dist)*(12+folds*4+sin(time*1.8)*2.2)
	var bed := -0.36-0.1*absf(folds)
	if time<15.6:
		var stream := 11.8+sin(time*1.2)*2.7
		var bank := smoothstep(1.4,4.7,absf(across-stream))
		var land := -0.052+cliffs+smoothstep(5,10,dist)*(folds*0.34+0.64)
		var brook := smoothstep(.45,1.88,time)*(1.-smoothstep(13.3,15.4,time))
		land = lerpf(land,-.66,brook*(1.-smoothstep(11.5,14.,dist)))
		return lerpf(lerpf(-1.4,land,bank),-2.0,smoothstep(12.7,15.6,time+folds*0.55))
	if time<40 or time>100:
		var width := 17+6*sin(time*0.81)+7*cos(time*0.31+signf(across)*2)
		if across>0.:
			var quay := smoothstep(19.,20.8,time)*(1.-smoothstep(26.95,29.,time))
			width = lerpf(width,28.,quay)
		var shore := smoothstep(width,width+9,dist+folds*1.5)
		var valley := -4.5+shore*(6.2+cliffs+folds*1.1)
		if time>100:
			var canyon := smoothstep(111.,123.,time)
			var contour := time+folds*(.15+.58*canyon)+sin(across*.086)*1.14
			valley = lerpf(-5.+shore*(7.+folds*.42),valley,canyon)
			valley -= 68.*(1.-smoothstep(108.,121.,contour))
			valley -= 60.0*smoothstep(142,147,time+0.33*folds)
		return valley
	var chamber := smoothstep(46.5,49.,time)*(1.-smoothstep(53.,55.2,time))
	var trench := smoothstep(5,12,dist-17.*chamber)
	var rise := smoothstep(40,42.6,time+0.24*folds)
	var wall := trench*(2.1+folds*1.6)+cliffs
	if time>52 and time<69:
		wall -= smoothstep(5,13,dist)*smoothstep(52,57,time)*smoothstep(0,4,69-time)*8
		var passage := smoothstep(53.,56.,time)*(1.-smoothstep(66.,68.9,time))
		wall -= 23.*passage*smoothstep(6.,16.,-across)*(1.-smoothstep(38.,55.,-across))
	var dial := smoothstep(41.3,44,time)*(1-smoothstep(51,53,time))
	var ray := smoothstep(54,57,time)*(1-smoothstep(64,67.4,time))
	return lerpf(-4.5,bed+wall,rise)-smoothstep(65.5,69.3,time+0.4*folds)*76-(dial*11+ray*17)*(1-smoothstep(13,26,dist-16.*chamber))-12.*chamber

func strip(parent: Node3D, start: float, end: float):
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous: Array[Vector3] = []
	var count := roundi((end-start)*6)
	for row in range(count+1):
		var time := lerpf(start,end,float(row)/count)
		var center := Rail.anchor(time,speed)
		var current: Array[Vector3] = []
		for column in range(-40,41):
			var across := column*1.24+signf(column)*pow(maxf(0,absi(column)-20),2)*0.22
			var jitter := sin(46.0*column+time*44.0)*0.4
			across += jitter
			var height := sampleHeight(time,across,absf(across))
			height -= 4*smoothstep(40.1,41.26,time)+8*smoothstep(76,106,time)
			current.append(center+side*across+up*height+axis*jitter)
		if row>0:
			for column in range(80):
				var shade := Color("143a32") if time<40 else Color("12334b")
				if time>110:
					shade = Color("192846")
				var color := shade.lerp(Color("316557") if time<40 else Color("285469"),random.randf_range(0.06,0.46))
				if current[column].y>2:
					color = color.darkened(0.25)
				for vertex in [previous[column],current[column],current[column+1],previous[column],current[column+1],previous[column+1]]:
					surface.set_color(color)
					surface.add_vertex(vertex)
		previous = current
	surface.generate_normals()
	var ground := MeshInstance3D.new()
	ground.mesh = surface.commit()
	ground.material_override = material
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ground)

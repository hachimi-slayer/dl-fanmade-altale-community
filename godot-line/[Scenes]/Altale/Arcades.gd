extends RefCounted

const rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const up := Vector3.UP
const z := Vector3.BACK
const iron := Color("263046")
const brass := Color("bd7950")
const lantern := Color("ffcf89")
const pearl := Color("ffebc6")
const styles := [Color("653d50"),Color("874652"),Color("603f56"),Color("375364"),Color("935849")]
const roofs := [Color("264357"),Color("303350"),Color("347275")]
var scene: RefCounted
var rng := RandomNumberGenerator.new()
var bands: Array[Node3D] = []
var twilight := ShaderMaterial.new()
var origin: Vector3
var right: Vector3
var inside: Vector3
var phi: float

func tile(x: float, h: float, d: float, size: Vector3, color: Color, kind := 0, slope := 0.):
	scene.put(origin+right*x+inside*h+z*d,size,color,kind,0.,-phi-slope)

func build(art: RefCounted):
	scene = art
	twilight.shader = preload("res://[Scenes]/Altale/Shaders/Twilight.gdshader")
	rng.seed = 4167
	var center := rail.anchor(104.3,scene.root.player.levelData.speed)
	for i in 13:
		scene.chunk = 42+i
		for k in range(-10,11):
			phi = k*TAU/36.
			right = Vector3(cos(phi),sin(phi),0)
			inside = Vector3(-sin(phi),cos(phi),0)
			origin = -inside*43.2
			tile(0.,-.52,0.,Vector3(7.76,1.21,9.08),iron)
			tile(0.,.107,0.,Vector3(7.57,.14,9.03),Color("5d4355"))
			if i%4==2:
				viaduct(k)
			else:
				houses(i,k)
		var band := Node3D.new()
		scene.root.add_child(band)
		scene.flush(band)
		for layer in band.get_children():
			layer.material_override = twilight
			layer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		band.position = center+scene.ahead*(i-6)*9.
		bands.append(band)
	scene = null

func viaduct(k: int):
	tile(0.,1.12,0.,Vector3(7.51,1.99,4.42),iron)
	tile(0.,2.38,0.,Vector3(7.25,.75,5.37),brass)
	tile(0.,2.88,0.,Vector3(7.,.33,5.5),iron)
	for edge: int in [-1,1]:
		tile(0.,3.13,edge*1.96,Vector3(7.05,.13,.24),lantern,4)
		tile(0.,2.44,edge*2.72,Vector3(7.12,.19,.12),lantern,4)
		tile(0.,3.5,edge*2.51,Vector3(6.99,.1,.09),brass)
		for x in [-2.9,0.,2.9]:
			tile(x,3.26,edge*2.51,Vector3(.13,.66,.13),iron)
	if (k+10)%3==1:
		tile(0.,4.12,-2.42,Vector3(.24,2.26,.24),iron)
		tile(0.,5.37,-2.42,Vector3(.74,.85,.74),pearl,5)

func houses(i: int, k: int):
	var style := (i*5+k+23)%6
	var floors := rng.randi_range(2,4) if style!=0 else 1
	var cap := 1.95*floors+1.22
	var paint: Color = styles[rng.randi_range(0,4)]
	var roof: Color = roofs[(i+3*k+30)%3]
	var glow := pearl if style==1 or style==3 else lantern
	var w := 5.36 if floors<4 else 4.71
	tile(0.,.54,0.,Vector3(6.73,.88,7.85),iron)
	tile(0.,.98,0.,Vector3(6.68,.28,7.7),brass)
	tile(0.,(cap+1.)*.5,0.,Vector3(w,cap-1.,6.12),paint)
	for face in [-1,1]:
		var f: float = face*3.06
		for edge in [-1,1]:
			tile(edge*(w*.5-.17),(cap+1.)*.5,f,Vector3(.26,cap-1.,.31),brass)
		for floorIndex in floors:
			var y := floorIndex*1.95+2.02
			for col in range(-1,2):
				var x := col*w*.271
				var height := 1.19 if floorIndex else 1.53
				var lit := rng.randf()<(.44 if floorIndex else .75)
				var pane := glow if lit else iron
				var kind := 4 if lit else 0
				tile(x,y,f,Vector3(.74,height,.126),pane,kind)
				if floorIndex==floors-1:
					tile(x,y+.52,f,Vector3(.76,.82,.133),pane,5 if lit else 3)
				if lit and (style==3 or floorIndex==0):
					tile(x,y,f+face*.088,Vector3(.069,height,.073),iron)
			if floorIndex==0 and floors>1:
				tile(0.,y+.94,f,Vector3(w+.31,.19,.55),iron)
				tile(0.,y+1.13,f,Vector3(w,.085,.47),brass)
	tile(0.,cap,0.,Vector3(w+.56,.39,6.87),iron)
	tile(0.,cap+.23,0.,Vector3(w+.6,.11,6.9),brass)
	if style==1 or style==5:
		tile(0.,cap+.88,0.,Vector3(w*.85,1.35,4.56),paint,11)
		tile(0.,cap+1.49,0.,Vector3(w*.91,.18,4.78),brass,11)
		tile(0.,cap+1.48,0.,Vector3(w*.87,4.52,4.65),roof,3)
		tile(0.,cap+3.46,0.,Vector3(1.09,.32,1.09),brass,2)
		tile(0.,cap+3.95,0.,Vector3(.55,.81,.55),lantern,5)
	elif style==2:
		tile(0.,cap+.88,0.,Vector3(w-.32,1.12,6.15),roof)
		tile(0.,cap+1.48,0.,Vector3(w,.21,6.34),iron)
		for x in [-1.43,0.,1.43]:
			tile(x,cap+.89,-3.083,Vector3(.76,.53,.12),glow,4)
	else:
		for edge in [-1,1]:
			tile(edge*(w*.25+.08),cap+1.04,0.,Vector3(w*.59+.16,.32,6.66),roof,0,-edge*.486)
		tile(0.,cap+1.78,0.,Vector3(.37,.24,6.83),brass)
		if style==0:
			tile(0.,cap+.84,-2.8,Vector3(1.82,1.42,1.13),paint)
			tile(0.,cap+.84,-3.4,Vector3(1.04,1.04,.14),pearl,5)

func animate(time: float):
	twilight.set_shader_parameter("song",time)
	for i in bands.size():
		var town := bands[i]
		var rise := smoothstep(88.6+i*.48,98.4+i*.38,time)
		var setDown := smoothstep(109.6+i*.6,120.6+i*.4,time)
		var travel := 1.-rise+setDown
		town.visible = travel<.9999
		if not town.visible:
			continue
		var spin := (smoothstep(94.,111.,time)*2.42-1.14)*(1.-smoothstep(.0,.21,travel))
		var wave := .047*sin(time*.89-i*.51)
		town.position.y = -11.6-248.*travel*travel
		town.basis = Basis(up,PI*.25)*Basis(z,spin+wave)

extends Node3D

const up := Vector3.UP
const ink := Color("15223c")
const wall := Color("e1b285")
const slate := Color("222f58")
const pool := Color("104471")
const brass := Color("e59648")
const lamp := Color("ffdf87")
const ruby := Color("ce3830")
const dial := Vector3(-2.13,3.54,-.06)
const sun := Vector3(1.55,3.29,-1.18)
const radius := 2.18
const straight := 4.42
const circuit := 2.*straight+TAU*radius
var scenery: RefCounted
var island := Node3D.new()
var coaches: Array[Node3D] = []
var minute := Node3D.new()
var swimmer := MeshInstance3D.new()
var mist: Array[Node3D] = []

func build(art):
	position = Vector3(-310.,180.,0.)
	scenery = art
	add_child(island)
	var dusk := OmniLight3D.new()
	dusk.light_color = Color("ffae59")
	dusk.light_energy = 3.2
	dusk.omni_range = 12.
	dusk.position = Vector3(-3.,6.,4.3)
	island.add_child(dusk)
	art.env.background_color = Color("182334")
	art.env.fog_light_color = art.env.background_color
	pedestal()
	sky()
	paperBoat(Vector3(-3.36,.09,3.67),1.04,-.39)
	paperBoat(Vector3(3.42,.09,3.48),.85,.48)
	tower()
	railway()
	scenery.flush(island)
	island.add_child(minute)
	minute.position = dial+Vector3.BACK*.16
	scenery.put(up*.224,Vector3(.042,.56,.035),lamp,4)
	scenery.flush(minute)
	for coach in 4:
		carriage(coach)
	for index in 8:
		var steam := Node3D.new()
		island.add_child(steam)
		scenery.put(Vector3.ZERO,Vector3.ONE,Color("f6d6c4"),3)
		scenery.flush(steam)
		mist.append(steam)
	swimmer.mesh = art.dreams.swimmer.mesh
	swimmer.material_override = art.dreams.skin.duplicate()
	swimmer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(swimmer)
	scenery = null

func pedestal():
	scenery.put(-up*.51,Vector3(9.78,.275,9.78),ink)
	scenery.put(-up*.367,Vector3(9.94,.066,9.94),brass)
	scenery.put(-up*.18,Vector3(10.,.345,10.),slate)
	scenery.put(up*.033,Vector3(10.,.086,10.),pool)
	for signValue in [-1,1]:
		scenery.put(Vector3(4.94*signValue,.096,0),Vector3(.066,.064,10.),brass)
		scenery.put(Vector3(0,.096,4.94*signValue),Vector3(9.82,.064,.066),brass)
	for index in 59:
		var phase := index*2.39996
		var spot := Vector3(sin(phase)*4.62,.085,cos(phase*1.22)*4.65)
		var light := Color("72cde4") if index%5 else lamp
		scenery.put(spot,Vector3(.08+.25*absf(sin(phase)),.013,.035),light,4)
	for index in 19:
		var glow := Vector3(1.53+sin(index*1.7)*.42,.098,-.7+index*.29)
		scenery.put(glow,Vector3(.4+.8*pow(cos(index*1.1),2.),.014,.052),Color("f7b960") if index%3 else lamp,4)
	for index in 11:
		var key := Vector3((index-5)*.343,.13,4.02)
		scenery.put(key,Vector3(.326,.153,1.82),Color("96b6d3"))
		if index%7 not in [2,6] and index<10:
			scenery.put(key+Vector3(.17,.116,-.426),Vector3(.197,.147,.97),ink)
	for path in [Vector4(-1.03,4.41,.16,1.07),Vector4(-.515,3.95,1.19,.16),Vector4(0.,3.48,.16,1.07),Vector4(.515,3.02,1.19,.16)]:
		scenery.put(Vector3(path.x,.386,path.y),Vector3(path.z,.12,path.w),Color("ffb023"),4)
	scenery.put(Vector3(1.03,.487,3.02),Vector3.ONE*.314,lamp,4)

func sky():
	for layer in [[.0,3.89,lamp],[.034,3.78,brass],[.068,3.69,Color("070b20")]]:
		scenery.put(sun+Vector3.BACK*layer[0],Vector3(layer[1],.053,layer[1]),layer[2],8,PI*.5,PI*.5)
	for index in 60:
		var angle := TAU*index/60.
		var spoke := Vector3(sin(angle),cos(angle),0)
		var length := .185 if index%5==0 else .059
		scenery.put(sun+spoke*(1.817-length*.5)+Vector3.BACK*.11,Vector3(.032,length,.03),lamp,4,0.,angle)
	for star in [
		Vector3(-4.14,3.47,.135),Vector3(-3.51,4.5,.073),Vector3(-.78,5.15,.087),
		Vector3(.08,3.78,.083),Vector3(.79,4.04,.068),Vector3(1.47,4.55,.123),
		Vector3(3.88,3.65,.128),Vector3(4.31,4.72,.08),Vector3(3.45,5.3,.065)]:
		var spot := Vector3(star.x,star.y,-.83)
		scenery.put(spot,Vector3(.042,star.z*2.65,.042),lamp,5)
		scenery.put(spot,Vector3(star.z*2.,.046,.042),lamp,5)

func paperBoat(spot: Vector3, size: float, yaw: float):
	var vessel := MeshInstance3D.new()
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var peak := Vector3(0,.86,0)
	for side in [-1.,1.]:
		var tip := Vector3(1.09*side,.57,0)
		var keel := Vector3(.57*side,0,0)
		var fold := Vector3(.4*side,.12,0)
		for edge in [-1.,1.]:
			var rim := Vector3(0,.33,edge*.39)
			var foot := Vector3(0,0,edge*.28)
			var color := Color("ffeca9") if side<0 else Color("ffb76e")
			for face in [[tip,rim,keel,color],[keel,rim,foot,brass],[rim,tip,fold,wall],[rim,fold,peak,Color("fff1cb")]]:
				mesh.set_color(face[3])
				for corner in 3:
					mesh.add_vertex(face[corner])
	var paper := StandardMaterial3D.new()
	paper.vertex_color_use_as_albedo = true
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	paper.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vessel.mesh = mesh.commit()
	vessel.material_override = paper
	vessel.position = spot
	vessel.rotation.y = yaw
	vessel.scale = Vector3.ONE*size
	island.add_child(vessel)
	for index in 3:
		scenery.put(spot+Vector3(0,.023,index*.175+.41)*size,Vector3(1.32-index*.35,.02,.037)*size,Color("86def4"),4,yaw)

func tower():
	var center := dial-Vector3.BACK*.71
	scenery.put(center-up*1.38,Vector3(1.38,4.12,1.38),wall)
	scenery.put(center-up*2.89,Vector3(1.76,1.17,1.73),slate)
	scenery.put(center-up*2.27,Vector3(1.89,.09,1.86),brass)
	for tier in [1.32,1.51,2.61,2.78,4.12,4.32]:
		scenery.put(Vector3(center.x,tier,center.z),Vector3(1.67,.134,1.67),brass if tier>2.7 else slate)
	for side in [-1,1]:
		scenery.put(center+Vector3(side*.613,-.87,.69),Vector3(.103,2.9,.1),slate)
		scenery.put(center+Vector3(side*.23,-1.41,.7),Vector3(.19,.65,.075),lamp,4)
	for face in [[.0,1.256,ink],[.036,1.15,brass],[.066,1.04,Color("223757")]]:
		scenery.put(dial+Vector3.BACK*face[0],Vector3(face[1],.076,face[1]),face[2],8,PI*.5,PI*.5)
	for index in 12:
		var angle := TAU*index/12.
		scenery.put(dial+Vector3(.439*sin(angle),.439*cos(angle),.117),Vector3(.038,.099,.04),lamp,4,0.,angle)
	scenery.put(dial+Vector3(-.106,.093,.132),Vector3(.052,.34,.038),lamp,4,0.,-.86)
	scenery.put(center+up*1.58,Vector3(2.31,1.74,2.31),Color("27607e"),1)
	scenery.put(center+up*2.45,Vector3.ONE*.26,lamp,5)

func trackPoint(distance: float) -> Vector3:
	var half := circuit*.5
	var phase := fposmod(distance,circuit)
	var signValue := 1. if phase<half else -1.
	phase = fposmod(phase,half)
	var angle := maxf(0.,phase-straight)/radius
	var along := minf(phase,straight)-straight*.5+sin(angle)*radius
	return Vector3(signValue*along,1.24,signValue*radius*cos(angle)-.64)

func railway():
	const count := 96
	for index in count:
		var start := trackPoint(circuit*index/count)
		var end := trackPoint(circuit*(index+1)/count)
		var center := (start+end)*.5
		var tangent := (end-start).normalized()
		var normal := tangent.cross(up)
		var heading := atan2(-tangent.z,tangent.x)
		var span := start.distance_to(end)
		scenery.put(center,Vector3(span+.046,.214,.76),ink,0,heading)
		scenery.put(center+up*.101,Vector3(.113,.054,.808),wall,0,heading)
		for side in [-1,1]:
			scenery.put(center+up*.144+normal*.225*side,Vector3(span+.039,.057,.061),brass,0,heading)
			scenery.put(center-up*.069+normal*.388*side,Vector3(span+.057,.033,.022),brass,0,heading)
		if index%8==0:
			var pier := center-up*.67
			scenery.put(pier,Vector3(.37,1.19,.57),slate,0,heading)
			scenery.put(pier+up*.45,Vector3(.58,.16,.73),brass,0,heading)
			scenery.put(pier-up*.4,Vector3(.59,.14,.79),brass,0,heading)
			for side in [-1,1]:
				scenery.put(pier+tangent*side*.384+up*.272,Vector3(.18,.91,.43),slate,0,heading,side*.89)
				scenery.put(center+normal*side*.405,Vector3(.109,.109,.047),lamp,4,heading,PI*.25)

func carriage(index: int):
	var coach := Node3D.new()
	island.add_child(coach)
	coaches.append(coach)
	scenery.put(Vector3.ZERO,Vector3(1.22,.13,.55),ink)
	for axle in [-.39,.39]:
		scenery.put(Vector3(axle,-.015,0),Vector3(.245,.574,.245),brass,11,PI*.5,PI*.5)
	if index==0:
		scenery.put(Vector3(.174,.256,0),Vector3(.432,.84,.432),ruby,11,0.,PI*.5)
		scenery.put(Vector3(.6,.26,0),Vector3(.26,.072,.26),lamp,14,0.,PI*.5)
		scenery.put(Vector3(.36,.55,0),Vector3(.21,.31,.21),ink,2)
		scenery.put(Vector3(.36,.71,0),Vector3(.28,.08,.28),brass,2)
	var cabin := Vector3(-.366 if index==0 else .0,.302,0)
	var length := .445 if index==0 else 1.13
	scenery.put(cabin,Vector3(length,.55,.51),ruby if index==0 else Color("275373"))
	scenery.put(cabin+up*.316,Vector3(length+.08,.091,.61),ink)
	for window in (1 if index==0 else 4):
		var offset := .0 if index==0 else (window-1.5)*.262
		scenery.put(cabin+Vector3(offset,.053,0),Vector3(.193,.238,.531),lamp,4)
	scenery.flush(coach)

func present(camera: Camera3D, time: float, entry: float):
	var rect := camera.get_viewport().get_visible_rect().size
	var ratio := rect.x/rect.y
	var aim := Vector3(0.,1.21,0.)
	var zoom := smoothstep(.0,.33,entry)
	camera.fov = 34.4-zoom*4.
	camera.position = position+aim+Vector3(0.,11.4,25.2)
	camera.look_at(position+aim)
	var factor := minf(.866,ratio*1.17)
	island.position = aim*(1.-factor)
	island.scale = Vector3.ONE*factor
	var travel := 4.08+time*1.72
	for index in coaches.size():
		var distance := travel-index*1.32
		var tangent := trackPoint(distance+.37)-trackPoint(distance-.37)
		coaches[index].position = trackPoint(distance)+up*.284
		coaches[index].rotation.y = atan2(-tangent.z,tangent.x)
	minute.rotation.z = -.52*time-.48
	for index in mist.size():
		var age := fposmod(time*.79+index*.125,1.)
		var chimney := travel+.36-age*1.61
		mist[index].position = trackPoint(chimney)+up*(1.04+age*1.34)
		mist[index].scale = Vector3.ONE*(.01+.22*sin(PI*age))
	swimmer.position = island.position+factor*Vector3(1.94+sin(time*.39)*.59,3.93+.21*sin(time*.81),.54+.37*cos(time*.48))
	swimmer.rotation = Vector3(.38,-.71+.18*sin(time*.42),.16*cos(time))
	swimmer.scale = Vector3.ONE*.17*factor
	swimmer.material_override.set_shader_parameter("clock",55.+time*.54)

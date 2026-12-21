extends RefCounted

const up := Vector3.UP
const ink := Color("16263c")
const brass := Color("b57445")
const light := Color("ffdf88")
const clockStop := 104.
const clockHold := .54
var level: Node3D
var scene: RefCounted
var side: Vector3
var axis: Vector3
var angler := preload("res://[Scenes]/Altale/Angler.gd").new()
var gates: Array[Node3D] = []
var catches: Array[Node3D] = []
var doorCenter: Vector3
var unlockedAt := -1.0
var clockHands: Array[MeshInstance3D] = []
var dial: Vector3

func part() -> Node3D:
	var node := Node3D.new()
	level.add_child(node)
	scene.flush(node)
	return node

func wire() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var beam := BoxMesh.new()
	beam.material = scene.glowMaterial
	node.mesh = beam
	level.add_child(node)
	return node

func stretch(node: MeshInstance3D, start: Vector3, end: Vector3, width: float):
	var direction := end-start
	node.position = (start+end)*0.5
	node.basis = Basis(Quaternion(up,direction.normalized())).scaled_local(Vector3(width,direction.length(),width))

func build(art: RefCounted):
	level = art.root
	scene = art
	side = art.side
	axis = art.ahead
	angler.build(level)
	doorCenter = level.point(74.6)-up*7
	dial = preload("res://[Scenes]/Altale/CameraRail.gd").anchor(107.5,level.player.levelData.speed)+side*13-up*7
	clockHands = [wire(),wire()]
	for index in 2:
		var signValue := -1 if index==0 else 1
		var outward := side*signValue
		var pier := outward*9.52
		art.put(pier-up*8.4,Vector3(4.24,15.6,2.98),ink,0,PI/4)
		art.put(pier-up*.57,Vector3(7.15,1.02,3.),brass,0,PI/4)
		for face: int in [-1,1]:
			var casing := pier+axis*face*1.03
			art.put(casing+up*2.91,Vector3(6.55,6.1,.69),ink,0,PI/4)
			for rib in 3:
				var height := 7.34-rib*1.49
				art.put(casing+outward*(rib-.8)*1.9+up*(height*.5-.2),Vector3(1.76,height,.88),Color("24505b"),0,PI/4)
				art.put(casing+outward*(rib-.8)*1.9+up*(height-.2),Vector3(1.82,.22,1.),brass,0,PI/4)
		for rail: float in [-.19,6.31]:
			art.put(pier+up*rail,Vector3(6.86,.32,1.6),ink,0,PI/4)
		var receiver := outward*8.4+up*5.6-axis*1.62
		art.put(receiver,Vector3(1.48,1.48,.38),brass,0,PI/4,PI/4)
		art.put(receiver-axis*.25,Vector3(.84,.84,.14),ink,0,PI/4,PI/4)
		art.put(pier-up*6.9-axis*1.52,Vector3(.18,10.6,.17),Color("66969f"),0,PI/4)
		var frame := part()
		frame.position = doorCenter
		art.put(receiver-axis*.36,Vector3(.58,.58,.2),light,4,PI/4,PI/4)
		art.put(outward*6.44+up*3.1-axis*1.52,Vector3(.12,6.23,.13),light,4,PI/4)
		catches.append(part())
		var panel := Vector3(5.9,6.2,.48)
		art.put(up*3,panel,ink,0,PI/4)
		var seam := -outward*2.96+up*3.-axis*.31
		for edge: int in [-1,1]:
			art.put(seam+outward*2.95+up*edge*2.88,Vector3(5.9,.24,.16),brass,0,PI/4)
			art.put(seam+outward*3.45+up*edge*1.37,Vector3(3.68,.18,.17),brass,0,PI/4,edge*signValue*.79)
		art.put(seam+outward*.12,Vector3(.15,5.91,.16),brass,0,PI/4)
		for strip in 18:
			var fraction := (strip+.5)/18.
			var height := 4.76*pow(1.-fraction,2.)+.04
			art.put(seam+outward*fraction*2.21-axis*.16,Vector3(.128,height,.1),light,4,PI/4)
			if strip<4:
				art.put(seam+outward*fraction*2.21-axis*.24,Vector3(.128,.94-strip*.26,.09),ink,0,PI/4)
		var door := part()
		art.gatePanel(door,up*3,panel)
		gates.append(door)
	scene = null

func window(time: float, start: float, end: float, ramp: float) -> float:
	return smoothstep(start,start+ramp,time)*(1-smoothstep(end-ramp,end,time))

func cityTime(time: float) -> float:
	var delay := clampf(time-clockStop,0.,clockHold)
	return time-delay*(1.-smoothstep(clockStop+clockHold,108.6,time))

func animate(time: float):
	var turn := smoothstep(100.8,clockStop,time)
	var resume := smoothstep(clockStop+clockHold,108.4,time)
	for index in 2:
		var angle := 1.29*(1.-turn)+resume*.5 if index else lerpf(.32,TAU,turn)+resume*TAU
		var pointer := (up*cos(angle)+side*sin(angle))*(2.65 if index else 4.37)
		stretch(clockHands[index],dial,dial+pointer,0.18)
	if time<72.45:
		unlockedAt = -1.
	elif unlockedAt<0 and (time>=74. or (level.player.position.y< -6.35 and level.player.checkGrounded())):
		unlockedAt = minf(time,72.68)
	var age := time-unlockedAt if unlockedAt>=0 else 0.
	var opening := smoothstep(.24,1.54,age)
	var release := smoothstep(.02,.24,age)
	for index in gates.size():
		var outward := side*(1 if index==1 else -1)
		catches[index].position = doorCenter+up*5.6*(1.-release)
		catches[index].visible = release>.001
		catches[index].scale.y = maxf(.001,release)
		gates[index].position = doorCenter+outward*(2.96+.33*release+6.23*opening)
	angler.animate(time)

func direct(camera: Camera3D, time: float, center: Vector3):
	var shot := window(time,26.2,34.6,1.8)+window(time,130.4,137.8,1.7)
	var dive := window(time,39.1,43.4,1.7)
	var gate := window(time,69.8,76.3,1.7)
	var reveal := window(time,93.3,104,3.5)
	var home := window(time,120,128,2.9)
	var last := smoothstep(142.4,149.7,time)
	var elevation := 21.4+2.6*window(time,3,12,3.5)+3.2*window(time,25,39,4.0)
	elevation += 2.9*window(time,115,127,4.5)+2.0*window(time,135,143,3.4)
	var chase := up*(elevation-3.7*shot-7.4*dive-4.2*gate+6*reveal+3*home-15.6*last)
	var finish: Vector3 = level.finishDirection
	var yaw := 0.33*shot-0.33*dive+0.29*reveal-0.34*home+axis.signed_angle_to(finish,up)*last
	var back := axis.rotated(up,yaw)*(12.5+4*gate+4*reveal+4*dive+7*last)
	var focus := center+axis*(7.6+1.5*gate+2*last)+side*shot*2.25
	var eye := center+chase-back
	var brook := window(time,2.7,12.6,3.3)
	eye += brook*(-side*6.-up*4.5-axis*2.)
	focus += brook*(side*3.4+axis*1.3)
	var forkView := window(time,3.48,11.65,2.13)
	eye = eye.lerp(center+up*29.-axis*6.7-side*1.6,forkView)
	focus = focus.lerp(center+axis*4.85+side*.66,forkView)
	camera.fov = 55+8*gate-8*reveal+5*dive
	var screen := camera.get_viewport().get_visible_rect().size
	var widen := maxf(1.0,16.0*screen.y/(9.0*screen.x))
	camera.fov = rad_to_deg(2*atan(tan(deg_to_rad(camera.fov)*0.5)*widen))
	if angler.closeup:
		var shotPose := angler.shot(time,eye,focus)
		eye = shotPose[0]
		focus = shotPose[1]
	var overhead := window(time,41.8,51.8,2.9)
	var lock := window(time,34.3,41.,2.25)
	eye += lock*(up*7.2+side*11.-axis*3.)
	focus += lock*(axis*2.6-side*1.1)
	var ray := window(time,54.4,65.6,3.5)
	var roll := window(time,98.7,114.1,4.8)
	eye = eye.lerp(center+up*35-axis*2,overhead)
	focus = focus.lerp(center+axis*2,overhead)
	eye += up*(ray*5-roll*7.2)-axis*(ray*2+roll*3)
	var shoal := window(time,54.5,65.7,2.45)
	var cross := sin((time-54.5)*.63)
	eye += shoal*(side*cross*10.+up*(2.5-4.8*cross))
	focus -= side*cross*1.7*shoal
	var wings := window(time,54.63,64.36,3.66)
	eye = eye.lerp(center+up*32.8-axis*12.-side*3.7,wings)
	focus = focus.lerp(center+axis*6.2-side*7.7,wings)
	focus += up*roll*1.6
	var harbor := window(time,26.4,32.8,1.8)
	eye = eye.lerp(center+up*14.8-axis*11.8+side*7.,harbor)
	focus = focus.lerp(center+axis*5.1,harbor)
	var sweep := window(time,42.,52.,2.6)
	var tilt := sin((time-42.)*PI/10.)
	eye += up*15.*sweep
	var fork := window(time,43.5,49.6,1.85)
	var axisPoint: Vector3 = level.point(47.)-up*4.+side*8.48
	var pivot: Vector3 = axisPoint.lerp(center,.38)
	eye = eye.lerp(pivot+up*46.-axis*1.27,fork)
	focus = focus.lerp(pivot+axis*1.74,fork)
	var spool := window(time,48.5,55.,2.65)
	eye = eye.lerp(center+up*22.-axis*12.-side*14.,spool)
	focus = focus.lerp(center+axis*6.4,spool)
	camera.fov -= 8.*sweep
	var plunge := window(time,64.8,72.,2.1)
	eye = eye.lerp(center+up*34.-axis*5.,plunge)
	focus = focus.lerp(center+axis*3.,plunge)
	var threshold := window(time,73.5,76.35,1.25)
	eye = eye.lerp(center+up*7.8-axis*14.5-side*2.,threshold)
	focus = focus.lerp(center+axis*6.+up*1.4,threshold)
	var through := smoothstep(74.03,75.38,time)*(1.-smoothstep(75.68,76.81,time))
	eye += through*(side*11.4+up*3.4)
	focus -= through*side*2.2
	var alignment := smoothstep(141.38,147.4,time)
	var crossing := window(time,94.7,102.9,2.25)
	eye += side*crossing*4.8+up*crossing*1.3
	focus -= side*crossing*1.75
	var transit := window(time,85.2,94.3,2.6)
	var azimuth := .78*cos((time-86.)*.46)
	eye = eye.lerp(center+up*(26.+5.*sin((time-86.)*.45))-axis.rotated(up,azimuth)*13.,transit)
	focus = focus.lerp(center+axis*5.1,transit)
	var lily := window(time,122.6,130.7,2.5)
	eye = eye.lerp(center+up*30.-axis*6.+side*4.,lily)
	focus = focus.lerp(center+axis*4.4,lily)
	var settles := window(time,130.55,135.33,2.05)
	eye += (side*1.6-up*4.8+axis*.85)*settles
	focus += (side*.91-axis*2.38)*settles
	camera.fov -= 5.*settles
	var chime := window(time,110.2,120.7,3.)
	var ledge := smoothstep(113.1,115.5,time)
	eye = eye.lerp(center+up*(16.2+ledge*10.)-axis*(13.6-5.*ledge)+side*(7.-14.*ledge),chime)
	focus = focus.lerp(center+axis*5.8,chime)
	var split := window(time,111.5,117.84,2.2)
	var forkCenter: Vector3 = level.point(114.).lerp(level.point(116.),.5)-up*10.75
	var bench := center.lerp(forkCenter,.35)
	eye = eye.lerp(bench+up*30.-axis*11.+side*3.,split)
	focus = focus.lerp(bench+axis*2.85,split)
	var finalAxis: Vector3 = level.point(time)-up*12
	# Let the line pull ahead under the overlay instead of pinning it to the frame.
	var lag := 8.*smoothstep(149.1,152.19,time)
	var sink := window(time,141.35,150.55,3.9)
	eye = eye.lerp(finalAxis+chase-back-finish*lag-up*5.75*sink,alignment)
	focus = focus.lerp(finalAxis+finish*12+up*(3.25+1.1*last-3.2*sink),alignment)
	var breach := window(time,13.4,23.7,2.5)
	eye += up*breach*3.4
	focus += axis*breach*1.42
	camera.position = eye
	camera.look_at(focus)
	camera.rotate_object_local(Vector3.BACK,0.13*dive-0.08*home+.035*window(time,77,82,2.0)-.92*sweep*tilt+0.33*roll+0.19*ray+0.24*breach*sin((time-14)*0.66))

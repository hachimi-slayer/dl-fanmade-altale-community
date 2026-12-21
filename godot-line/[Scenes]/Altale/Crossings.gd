extends RefCounted

const up := Vector3.UP
const ink := Color("152b42")
const brass := Color("c58445")
const amber := Color("ffd17b")
const ivory := Color("efd8ae")
const jade := Color("52ccbc")
const rose := Color("b85345")
const upperTurns: Array[float] = [114.+2./3.,115.,115.+1./3.]
const upperCues := [113.92,114.56,114.88]
var art: RefCounted
var road: StaticBody3D
var level: Node3D

func _init(scene: RefCounted, surface: StaticBody3D):
	art = scene
	road = surface
	level = scene.root

func moor(time: float, a: Vector3, b: Vector3, c: Vector3, slot: int):
	var axis := (b-a).normalized()
	var outward := (b-c).normalized()
	var heading := atan2(outward.x,outward.z)
	var center := (a+c)*.5
	art.beginSpan(road,time,center,axis)
	art.staging.offset = outward*(5.6 if slot==7 else 3.6)
	art.staging.lift = .38
	art.staging.hinge = up
	art.staging.angle = (.35 if slot%2 else -.35)
	for end: int in [-1,1]:
		for i in 5:
			var hull := center+outward*end*(3.22+i*.43)
			var width := 5.7-i*1.03
			art.put(hull-up*(.49+.068*i),Vector3(width,.72,.46),rose if slot in [7,16] else ink,0,heading)
			art.put(hull-up*(.15+.068*i),Vector3(width,.08,.46),brass,0,heading)
		for side: int in [-1,1]:
			var peg := center+axis*side*2.87+outward*end*2.95
			art.put(peg-up*.41,Vector3(.48,.58,.48),ink,2)

func chain(time: float, a: Vector3, b: Vector3, axis: Vector3, yaw: float):
	var mid := (a+b)*.5
	var span := a.distance_to(b)
	var side := axis.cross(up)
	art.beginSpan(road,time,a,axis)
	art.staging.lift = 6.7
	art.staging.angle = -.41
	art.deck(road,mid,Vector3(3.,.58,span+3.),yaw,ink)
	art.put(mid-up*.046,Vector3(2.73,.12,span+2.66),Color("526973"),0,yaw)
	for edge: int in [-1,1]:
		var beam := mid+side*edge*1.27
		art.put(beam-up*.49,Vector3(.46,1.,span),brass,0,yaw)
		art.put(beam-up*1.24,Vector3(.23,.57,span),ink,0,yaw)
	art.put(b-up*.14,Vector3(2.8,.34,2.8),brass,11)
	art.put(b-up*.066,Vector3(2.21,.23,2.21),ink,11)
	art.put(b+up*.052,Vector3(.64,.04,.64),jade,2)
	var pole := b+axis*2.85
	art.solid(pole-up*1.8,Vector3(1.43,6.,1.43),ink,2)
	art.put(pole+up*1.2,Vector3(1.52,.22,1.52),brass,2)
	art.put(pole+up*1.36,Vector3(.58,.13,.58),jade,4,yaw)
	art.put(b+axis*1.48-up*.83,Vector3(.82,.62,3.1),brass,0,yaw)
	art.endSpan(road)

func bypass(hub: Vector3, first: Vector3, merge: Vector3):
	var elbow := hub+merge-first
	for i in 2:
		var a := hub if i==0 else elbow
		var b := elbow if i==0 else merge
		var axis := (b-a).normalized()
		var yaw := atan2(axis.x,axis.z)
		var length := a.distance_to(b)
		var middle := (a+b)*.5
		art.beginSpan(road,46.+i*.45,a,axis)
		art.staging.lift = 2.9+i*1.8
		art.staging.angle = -.56
		art.deck(road,middle,Vector3(2.5,.57,length+2.5),yaw,Color("315969"))
		for tick in 12:
			var p := a+axis*(tick+.5)*length/12.
			art.put(p-up*.026,Vector3(2.49,.077,.86),Color("4e8990"),0,yaw)
			for signValue in [-1,1]:
				art.put(p+axis.cross(up)*signValue*1.03+up*.021,Vector3(.25,.025,.14),jade,4,yaw)
		art.put(middle-up*1.07,Vector3(.56,1.66,length),ink,0,yaw)
		art.endSpan(road)

static func upperPoint(game, time: float) -> Vector3:
	var segment: int = game.stamps.bsearch(114.)
	var across := clampf(time-upperTurns[0],0.,upperTurns[1]-upperTurns[0])+maxf(0.,time-upperTurns[2])
	var delta: Vector3 = game.directionFor(segment)*(time-114.-across)+game.directionFor(segment+1)*across
	return game.point(114.)+delta*game.player.levelData.speed

func upperManual(start: Vector3, axis: Vector3):
	var along := Vector3(axis.z,0.,axis.x)
	var points := [start]
	for stamp in upperTurns:
		points.append(upperPoint(level,stamp))
	for i in 3:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i+1]
		var forward := (b-a).normalized()
		var across := forward.cross(up)
		var angle := atan2(forward.x,forward.z)
		var mid := (a+b)*.5
		var size := a.distance_to(b)
		art.beginSpan(road,upperCues[i],a,forward)
		art.staging.lift = 3.6
		art.staging.angle = -.44*PI
		art.staging.hinge = forward
		art.staging.offset = -axis*(9.-i)-along*3.2
		art.deck(road,mid,Vector3(3.04,.56,size+3.04),angle,ink)
		var h := .016+.013*i
		art.put(mid+up*(h-.05),Vector3(2.99,.1,size+2.99),Color("388598"),12,angle)
		for edge: int in [-1,1]:
			var beam := mid+across*edge*1.46
			art.put(beam-up*.46,Vector3(.21,.44,size+3.04),brass,0,angle)
			art.put(beam+up*h,Vector3(.085,.036,size-2.9),jade,4,angle)
		for pin in range(-1,2):
			art.put(mid+across*pin*.64+up*(h+.014),Vector3(.048,.03,size-2.88),ivory,0,angle)
		art.put(b-up*.96,Vector3(2.3,.84,2.3),brass,11)
		art.put(b-up*2.,Vector3(1.58,1.76,1.58),ink,11)
		for n in 4:
			art.put(b-up*(2.84+n*.25),Vector3.ONE*(1.74-.39*n),jade if n==3 else brass,2)
		art.put(b+up*.063,Vector3(1.55,.038,1.55),ink,11)
		art.put(b+up*.085,Vector3(1.23,.021,1.23),brass,11)
		art.put(b+up*.098,Vector3(.52,.019,.52),jade,2)
		if i==2:
			art.put(b+axis*1.45+up*.063,Vector3(2.97,.054,.14),amber,4,atan2(axis.x,axis.z))
		art.endSpan(road)

func liftStop(p: Vector3, yaw: float, index: int):
	var style := index%3
	if style==1:
		art.solid(p-up*1.2,Vector3(1.47,4.36,1.47),brass,2)
		art.put(p+up,Vector3(1.48,.1,1.48),ink,2)
		art.put(p+up*1.08,Vector3(.49,.1,.49),jade,4,yaw)
	else:
		var depth := 1.1 if style else 1.66
		var width := 2.48 if style and level.stamps[index]-level.stamps[index-1]>.26 else 1.46
		art.put(p-up*1.6,Vector3(width,4.84,depth),ink,0,yaw,0.,true)
		art.put(p+up*.84,Vector3(width,.11,depth),brass,0,yaw)
		art.put(p+up*.91,Vector3(width-.19,.07,depth-.19),ink,0,yaw)
		for i in 3:
			var tangent := Vector3(cos(yaw),0,-sin(yaw))
			art.put(p+up*.96+tangent*(i-1)*.29,Vector3(.094,.045,depth-.46),jade,4,yaw)
	art.put(p-up*7.,Vector3(.53,9.9,.53),brass,2)

func musicRoll():
	var step := .125
	var rate: float = level.player.levelData.speed*sqrt(.5)
	var pitch := step*rate
	var axis: Vector3 = art.ahead
	var side: Vector3 = art.side
	var start: Vector3 = level.point(49.)
	var yaw := PI*.25
	var width := 12.8
	for n in 40:
		var t := 49.+step*n
		var center := start+axis*rate*(t-49.+step*.5)+side*(7.+5.3*smoothstep(49.9,53.7,t))
		var limits := Vector2(INF,-INF)
		for s: float in [t,t+step*.5,t+step]:
			var d: float = (level.point(s)-center).dot(side)
			limits.x = minf(limits.x,d)
			limits.y = maxf(limits.y,d)
		var nearEnd := n<2 or n>=38
		var extension := -1.08 if n==0 else (1.08 if n==39 else 0.)
		var length := pitch+absf(extension)*2.
		var place := center+axis*extension
		art.deck(road,place-up*.026,Vector3(width*2.,.48,length+.012),yaw,ink)
		art.put(place-up*.042,Vector3(width*2.,.08,length-.003),Color("ca985d"),12,yaw)
		for edge: int in [-1,1]:
			var outer := side*edge
			var limit := (limits.y if edge>0 else -limits.x)+1.84
			var keyWidth := width-limit
			var peg := center+outer*(width-1.25)
			art.put(peg,Vector3(.95,.056,.66),ink,0,yaw)
			art.put(peg+outer*.98,Vector3(.12,.08,pitch),amber,4,yaw)
			if nearEnd:
				continue
			var key := center+outer*(limit+keyWidth*.5-1.05)
			var size := Vector3(keyWidth-2.1,.61,pitch-.01)
			art.put(key+up*.28,size,Color("213849"),0,yaw,0.,true)
			var holes := floori(size.x/1.24)
			for k in holes:
				var tooth := center+outer*(limit+.59+k*1.24)
				if (n*7+k)%5<2:
					art.put(tooth+up*.59,Vector3(.76,.025,.76),Color("07111a"),2,yaw)
				if (n+k*7+edge*4)%9==0 or (k==0 and n%3==1):
					var h := .83+k*.45
					art.solid(tooth+up*(.59+h*.5),Vector3(.59,h,.59),brass,2)
					art.put(tooth+up*(.59+h),Vector3(.63,.13,.63),amber,2)
			if n%4==0:
				art.put(key+up*.61-axis*.48,Vector3(size.x,.04,.057),jade,12,yaw)

func prism(cue: float, center: Vector3, axis: Vector3, yaw: float, depth: float, corner: bool):
	var normal := axis.cross(up)
	var flip := signf(axis.x-axis.z)
	var bright := Color("69dfff").lerp(amber,smoothstep(90.,95.,cue))
	var y := .014 if axis.x>.5 else .0
	art.beginSpan(road,cue,center,axis)
	art.staging.prism = true
	art.staging.hinge = axis
	art.staging.angle = flip*1.52
	art.staging.lift = 8.8
	art.staging.offset = normal*flip*4.5
	art.staging.release = cue+1.37
	art.deck(road,center+up*y,Vector3(3.18,.1,depth),yaw,ink,16)
	art.put(center-up*.19,Vector3(3.14,.24,depth),ink,0,yaw)
	var reach := 1.89+1.53*cos(5.2*cue)*cos(5.2*cue)
	for edge: int in [-1,1]:
		var p := center+normal*edge*1.535
		art.put(p-up*.21,Vector3(.125,.34,depth),brass,0,yaw)
		art.put(p-up*.32,Vector3(.134,.056,depth),bright,4,yaw)
	if corner:
		var king := center-up*.38
		art.put(king,Vector3(2.16,.5,2.16),brass,0,yaw+PI*.25)
		for n in range(-1,2):
			var point := king+normal*.86*n
			var h := reach*(1.-.42*absf(n))
			art.put(point-up*h*.5,Vector3(.065,h,.065),brass,0,yaw)
			art.put(point-up*h,Vector3(.46,1.22,.46),bright,5)
	else:
		art.put(center-up*.4,Vector3(.82,.4,depth),brass,0,yaw)
		art.put(center-up*(.53+reach*.5),Vector3(.34,reach,depth*.4),ink,0,yaw)
		art.put(center-up*(.53+reach),Vector3(.39,.19,depth*.44),bright,4,yaw)
	art.endSpan(road)

func orbit(time: float, a: Vector3, b: Vector3, axis: Vector3, yaw: float):
	var length := a.distance_to(b)
	var rate: float = level.player.levelData.speed
	var inner := length-3.18
	if inner>0.:
		var n := ceili(inner/1.45)
		var pitch := inner/n
		for i in n:
			var at := 1.59+pitch*(i+.5)
			prism(time+at/rate,a+axis*at,axis,yaw,pitch+.006,false)
	prism(time+length/rate,b,axis,yaw,3.18,true)

func lagoon(time: float, a: Vector3, b: Vector3, axis: Vector3, yaw: float):
	var span := a.distance_to(b)
	var mid := (a+b)*.5
	var normal := axis.cross(up)
	if time>=135. or time<130.:
		var side := -1. if axis.x>.5 else 1.
		var rate: float = level.player.levelData.speed
		var folded := Color(fposmod(time*.618,1.),.5,(.87 if time<130. else .13)+.1*cos(6.3*time))
		art.beginSpan(road,time,mid,axis)
		art.staging.lift = 2.51
		art.staging.hinge = up
		art.staging.angle = side*(.18+.08*sin(time*4.))
		art.staging.offset = normal*side*6.3
		art.staging.sail = (art.side*side*5.56-art.ahead*1.28)
		art.staging.release = time+span/rate+.39
		var y := (.017 if side<0 else .0)+.004*sin(time*41.)
		art.deck(road,mid+up*y,Vector3(3.53,.1,span+3.55),yaw,folded,15)
		art.put(mid,Vector3(5.,1.,minf(7.1,span+3.55)+3.),folded,19,yaw)
		art.endSpan(road)
	else:
		art.deck(road,mid,Vector3(3.,.53,span+3.),yaw,ink)
		art.planks(mid,axis,3.,span+3.,Color("aa6b44"),.012)
		for edge: int in [-1,1]:
			art.put(b+normal*edge*1.26-up*1.54,Vector3(.41,2.85,.4),ink,2)

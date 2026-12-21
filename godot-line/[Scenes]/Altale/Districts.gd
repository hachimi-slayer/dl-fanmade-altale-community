extends RefCounted

const Rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const Basin = preload("res://[Scenes]/Altale/Basin.gd")
const up := Vector3.UP
const ink := Color("17233b")
const iron := Color("2e4758")
const oxide := Color("985245")
const bronze := Color("c48450")
const gold := Color("ffd582")
const ice := Color("78dfd8")
const lime := Color("b5ca74")
var scene: RefCounted
var basin := Basin.new()
var axis: Vector3
var side: Vector3
var speed: float
var rng := RandomNumberGenerator.new()

func at(time: float, across: float, height := 0.0) -> Vector3:
	return Rail.anchor(time,speed)+side*across+up*height

func bar(first: Vector3, last: Vector3, width: float, tint: Color, lit := false):
	var ray := last-first
	var basis := Basis(Quaternion(up,ray.normalized()))
	var size := Vector3(width,ray.length()+width*0.28,width)
	var key := Vector2i(scene.chunk,4 if lit else 0)
	if not scene.batches.has(key):
		scene.batches[key] = []
	scene.batches[key].append([Transform3D(basis.scaled_local(size),(first+last)*0.5),tint])

func wire(first: Vector3, last: Vector3, sag: float, bulbs: bool):
	var prev := first
	for index in range(1,19):
		var fraction := index/18.0
		var pos := first.lerp(last,fraction)-up*(4*sag*fraction*(1-fraction))
		bar(prev,pos,0.085,ink)
		if bulbs and index%2==1:
			bar(pos,pos-up*0.49,0.035,ink)
			scene.put(pos-up*0.58,Vector3(0.24,0.46,0.24),gold,5)
		prev = pos

func hoop(center: Vector3, radial: Vector3, radius: float, width: float, tint: Color, lit := false, portion := 1.0):
	var prev := center+radial*radius
	for step in range(1,33):
		var angle := step*TAU*portion/32
		var pos := center+(cos(angle)*radial+sin(angle)*up)*radius
		bar(prev,pos,width,tint,lit)
		prev = pos

func mill(pos: Vector3, radius: float):
	var hub := pos+up*(radius-.58)
	for edge: int in [-1,1]:
		var bearing := hub+axis*edge*.85
		for foot in [-1,1]:
			bar(bearing,pos+axis*edge*.85+side*foot*1.46-up*.72,.27,oxide)
	bar(hub-axis*1.2,hub+axis*1.2,.36,bronze)
	scene.flush(scene.root)
	var wheel := Node3D.new()
	scene.root.add_child(wheel)
	scene.millWheel = wheel
	wheel.position = hub
	for rim in [-1.,1.]:
		hoop(axis*rim*.4,side,radius,.13,bronze)
		hoop(axis*rim*.4,side,radius*.8,.085,oxide)
	for step in 14:
		var angle := step*TAU/14.
		var radial := side*cos(angle)+up*sin(angle)
		var tip := radius*radial
		bar(Vector3.ZERO,tip,.14,oxide)
		bar(tip-axis*.53,tip+axis*.53,.38,bronze)
		bar(tip-radial*.22-axis*.54,tip-radial*.22+axis*.54,.19,oxide)
		if step%2==0:
			bar(tip*.8-axis*.45,tip*.8+axis*.45,.12,gold)
	scene.flush(wheel)

func tower(pos: Vector3, height: float, radius: float, luminous: bool):
	scene.put(pos+up*height*0.5,Vector3(radius,height,radius),iron,2)
	for step in 3:
		scene.put(pos+up*height*(0.28+0.36*step),Vector3(radius*1.19,0.36,radius*1.19),ink,2)
	var top := pos+up*height
	scene.put(top+up*0.93,Vector3(radius*0.79,1.55,radius*0.79),gold if luminous else ice,5 if radius<2 else 4,PI/4)
	scene.put(top+up*2.45,Vector3(radius*1.48,1.98,radius*1.48),oxide if luminous else ink,1)
	for corner in 4:
		var rib := top+Vector3(cos(corner*PI/2),0,sin(corner*PI/2))*radius*0.51
		bar(rib,rib+up*1.86,0.15,iron)

func reeds(base: Vector3, count: int):
	for index in count:
		var foot := base+axis*rng.randf_range(-1.6,1.6)+side*rng.randf_range(-1.0,1.0)
		var tip := foot+up*rng.randf_range(0.5,1.6)+side*rng.randf_range(-0.38,0.38)
		if Vector2(foot.x,foot.z).distance_to(Vector2(scene.crownSites[0].x,scene.crownSites[0].z))<1.85:
			continue
		bar(foot,tip,0.061,Color("80a983"))
		if index%3==0:
			bar(tip,tip+up*0.33,0.095,bronze)

func build(art: RefCounted):
	scene = art
	speed = scene.root.player.levelData.speed
	axis = scene.ahead
	side = scene.side
	rng.seed = 431
	scene.solidProps = true
	forest()
	inlet()
	sunken()
	details()
	wetlands()
	scene.solidProps = false
	heavens()
	scene.flush(scene.root)
	scene = null

func forest():
	for step in range(-8,57):
		var time := step*0.25
		scene.chunk = floori(time/4)
		for signValue: int in [-1,1]:
			var distance := rng.randf_range(10,32) if signValue<0 else rng.randf_range(16,32)
			if time>=4. and time<=12.:
				distance = maxf(distance,15.)
			if time<5 or time>10 or signValue<0:
				for tree in 3:
					var offset := signValue*(distance+tree*2)
					var height := basin.sampleHeight(time,offset,absf(offset))
					var pos := at(time,offset,height-0.45)
					scene.pine(pos,rng.randf_range(4,10))
					scene.put(pos,Vector3(4.6,1.8,4.8),Color("1b493b"),3)
			if step%3==0 and signValue<0:
				var bank := at(time,signValue*rng.randf_range(7,9.5),-0.54)
				if time>=4. and time<=12.:
					bank -= side*5.
				for index in 4:
					var rock := bank+axis*rng.randf_range(-1.7,1.7)
					scene.put(rock,Vector3(2.5,rng.randf_range(1,3.2),2.1),Color("284747"),3)
			for index in 8:
				var pos: Vector3 = scene.root.point(time)+side*signValue*(6.8+1.48*sin(1.83*time+signValue)+rng.randf_range(-1.1,1.1))+axis*rng.randf_range(-1.0,1.0)
				if time>=8.5 and time<11. and signValue>0:
					pos += side*5.
				var height := rng.randf_range(0.45,1.1)
				if (time<1.5 and step%4==0) or (time>8.5 and step%4==2 and index<4):
					if time<12. and signValue<0:
						pos -= side*2.4
					scene.solid(pos,Vector3(1.24,height+.45,1.28),Color("2a5c47"),3)
					var crown := pos+up*(height+.45)*.43
					for blade in 3:
						scene.put(crown+side*(blade-1)*.1,Vector3(.16,.43,.12),Color("759249"),1,PI/4,(blade-1)*.46)
					if index%3==0:
						scene.put(crown+up*.24,Vector3.ONE*.12,Color("fff1c3"),5)
				if index%3==0:
					scene.put(pos+up*rng.randf_range(1.2,2.3),Vector3.ONE*0.065,gold,5)
		if step==0:
			scene.lantern(scene.root.point(time)-side*4)
	scene.chunk = 1
	willow(at(6.56,16.5,-.22),false)
	for index in 22:
		var time := 1.84+index*.51
		var stream := 11.8+sin(time*1.2)*2.7
		if time>5.8 and time<9.7:
			continue
		if time>3.8 and time<5.8:
			stream += 6.1
		var edge := 1. if index%4<2 else -1.
		var bank := at(time,stream+edge*1.72,-.11)
		reeds(bank,5)
		if index%3==0:
			scene.put(bank,Vector3(1.45,.83,1.2),iron,3)

func willow(base: Vector3, autumn: bool):
	var bark := Color("453542")
	var leaf := Color("bb5341") if autumn else Color("216359")
	var tips := Color("ffc470") if autumn else Color("9bc66a")
	var lean := -side if autumn else side
	var bend := base+up*3.1+lean*1.34
	var fork := bend+up*2.7-axis*.83-lean*.51
	scene.put(base-up*.63,Vector3(8.4,2.56,7.6),iron,3)
	scene.put(base+up*.17,Vector3(7.4,1.24,6.8),leaf.darkened(.41),3)
	bar(base-up*.4,bend,1.41,bark)
	bar(bend,fork,.97,bark)
	for limb in 9:
		var a := limb*2.4
		var ray := axis*cos(a)+side*sin(a)
		var root := base+ray*2.37
		bar(base+up*1.38,root+up*.46,.56,bark)
		bar(root+up*.46,root+ray*1.62-up*.26,.31,bark)
		var joint := fork+ray*2.52+up*(.34+sin(a*3.))
		var end := joint+ray*(1.6+cos(a*2.)*.72)+up*1.52
		bar(bend.lerp(fork,.72),joint,.54,bark)
		bar(joint,end,.3,bark)
		var shade := leaf.lerp(tips,.16+.12*cos(a*4.))
		scene.put(end,Vector3(4.72,2.46,4.1),shade,3,a)
		scene.put(end-ray*2.61+up*.94,Vector3(5.3,2.87,4.7),shade.lightened(.065),3,a)
		for strand in 6:
			var radial := ray.rotated(up,(strand-2.5)*.46)
			var crown := end+radial*1.61
			var length := 2.65+2.3*sin(a+strand*1.7)*.8+strand*.24
			var low := crown+radial*.58-up*length
			bar(crown,low,.11,shade)
			for tuft in 4:
				var p := crown.lerp(low,(tuft+.4)*.25)
				scene.put(p,Vector3(.36,.97,.38)*(1.-.13*tuft),shade.lerp(tips,tuft*.18),3,a,.18)
			if strand==2:
				scene.put(low,Vector3(.21,.42,.21),gold,5)
func grove(pos: Vector3, height: float, autumn: bool):
	var crown := pos+up*height
	scene.put(pos+up*height*0.48,Vector3(0.45,height*1.12,0.45),oxide,2)
	for branch in 6:
		var phase := branch*2.4
		var end := crown+Vector3(cos(phase)*1.59,sin(phase*2.45)*1.18,sin(phase)*1.59)
		var shade := Color("b55650") if autumn else Color("246756")
		bar(crown-up*2.36,end,0.21,oxide)
		scene.put(end,Vector3(3.45,2.45,3.3),shade.lerp(Color("ffbf61") if autumn else Color("71be76"),rng.randf_range(0,0.65)),3)
		if branch%2==0:
			bar(end,end-up*2.24,0.042,bronze)
			scene.put(end-up*2.33,Vector3(0.24,0.52,0.24),warmLight(),5)

func warmLight() -> Color:
	return Color("ffb663")

func dock(time: float, offset: float, water: float, length: int):
	var pos := at(time,offset,water+0.42)
	var signValue := signf(offset)
	var prev := pos
	for index in length:
		var plank := pos+axis*index*0.53
		scene.put(plank,Vector3(2.84,0.22,0.51),bronze.darkened(0.16+index%3*0.08),0,PI/4)
		if index%7==0:
			for edge: int in [-1,1]:
				scene.put(plank+side*edge*1.26-up*0.84,Vector3(0.25,4.05,0.25),oxide,2)
			var top := plank+side*signValue*1.22+up*3.4
			bar(plank+side*signValue*1.22,top,0.13,oxide)
			if index>0:
				wire(prev,top,0.7,true)
			prev = top
		elif index%9==2:
			scene.put(plank+side*0.52+up*0.48,Vector3(0.76,0.93,0.76),oxide,2)
			scene.put(plank+side*0.52+up*0.83,Vector3(0.81,0.09,0.81),ink,2)
	var end := pos+axis*(length-3)*.53
	for step in 12:
		var foot := end+side*signValue*2.4+axis*(step-4)*1.3
		scene.put(foot-up*0.45,Vector3(3.9,2,3.3),iron,3)
		reeds(foot,6)

func details():
	rng.seed = 436
	scene.chunk = 1
	for index in 9:
		var time := 0.7+index*1.43
		var offset := -8.5-index%3*1.8 if index%3!=0 else 16.5
		if time>5. and time<9.:
			offset -= 5.
		grove(at(time,offset,basin.sampleHeight(time,offset,absf(offset))-0.32),3.5+index%4,false)
	scene.chunk = 6
	dock(21.6,10,-0.08,22)
	dock(33.15,-12,-0.08,29)
	for index in 10:
		var time := 21+index*1.61
		var pos := at(time,-18.5-1.6*sin(index),-0.45)
		scene.put(pos,Vector3(9.2,2.2,7.62),iron,3)
		grove(pos,4+index%4,true)
	scene.chunk = 32
	dock(124.4,10.7,-2.1,25)
	willow(at(129.65,-12.1,-2.25),true)
	for index in 2:
		var time := 135.7+index*1.21
		var pos := at(time,15.6+3.4*cos(index*.86),-2.26)
		scene.put(pos,Vector3(7.1,2.25,7.5),iron,3)
		grove(pos,3.2+2.4*sin(PI*index/4.),true)
func wetlands():
	rng.seed = 301
	for key in [Vector3(16.6,12,3),Vector3(20.8,-11,4),Vector3(24.7,15,3),Vector3(28.1,-12,4),Vector3(32.5,11,4),Vector3(35.9,-14,3),Vector3(38.2,10,3),Vector3(125.2,-12,4),Vector3(130.7,12,3)]:
		var time: float = key.x
		var radius: float = key.z
		var water := -.085 if time<40 else -2.1
		var signValue: float = signf(key.y)
		var island := at(time,key.y,water)
		scene.chunk = floori(time/4)
		var hollow := time>23 and time<30 or time>35 and time<38 or time>128 and time<134
		for slice in range(-10,11,2):
			var t := slice*.1
			var crest := island+axis*t*radius*1.96+side*signValue*(t*t*4.1+sin(t*3.8)*1.25)
			var w := radius*(1.05-.7*t*t+.11*sin(slice*2.1))
			var h := .34+1.5*pow(1-absf(t),2)
			scene.put(crest-up*.41,Vector3(w*2,h+1.2,2.45),Color("314d51"),3,PI/4)
			scene.put(crest+up*(h*.49-.12),Vector3(w*1.85,.78,3.43),Color("52784c") if time<40 else Color("486b67"),3,PI/4+sin(slice)*.21)
			var bank := crest-side*signValue*w
			if slice%3==0:
				reeds(bank,7)
			for rootIndex in 1:
				var stone := bank+axis*rng.randf_range(-.86,.86)-side*signValue*rng.randf_range(.25,1.2)
				scene.put(stone,Vector3(.73,rng.randf_range(.22,.74),.72),iron,3)
			if hollow:
				for tuft in range(2):
					var seedling := crest+side*rng.randf_range(-w*.61,w*.61)+up*(h*.5+.24)
					scene.put(seedling,Vector3(.61,.57,.72),Color("719445"),3)
					scene.put(seedling+up*.36,Vector3.ONE*.15,gold,5)
				if slice==0 and absf(time-28.1)>.01:
					tower(crest+up*.71,2.6,1.7,true)
			elif slice in [-6,2,6] and (slice!=6 or time>30):
				var foot := crest+up*.65
				var apex := foot+up*rng.randf_range(2.5,4.2)+side*1.18*signValue
				bar(foot-up,apex,.25,oxide)
				for fan in 7:
					var angle := fan*TAU/7
					var tip := apex+Vector3(cos(angle)*1.6,.39*sin(angle*2),sin(angle)*1.6)
					bar(apex-up*.55,tip,.12,oxide)
					var shade := Color("638345") if time<32 else Color("bc6a43")
					scene.put(tip,Vector3(2.92,1.2,2.24),shade.lightened(rng.randf_range(0,.22)),3)
					for strand in 2:
						var top := tip+Vector3(cos(angle)*.9,0,sin(angle)*.9)+axis*strand*.16
						var end := top-up*rng.randf_range(.9,2.77)+side*.35
						bar(top,end,.082,shade)
						if strand==1:
							scene.put(end,Vector3(.088,.32,.088),gold,5)

func salvageCrane(base: Vector3):
	var pivot := base+up*2.46
	var crown := base+up*8.6
	var reach := (side-axis*.53).normalized()
	var end := pivot+reach*7.45+up*3.43
	var heel := pivot-reach*2.85-up*1.31
	scene.put(base+up*.64,Vector3(5.6,1.36,5.6),iron,2)
	scene.put(base+up*1.43,Vector3(5.88,.27,5.88),bronze,2)
	scene.put(base+up*1.84,Vector3(3.2,.86,3.2),ink,2)
	for edge: int in [-1,1]:
		var direction := reach.cross(up)*edge
		var foot := pivot+direction*1.32
		bar(foot-up*.47,crown,.31,oxide)
		bar(heel+direction*.38,end+direction*.38,.36,bronze)
		bar(crown,end+direction*.38,.065,ink)
		bar(foot,pivot+reach*3.6+up*1.62,.23,oxide)
	hoop(pivot-axis*.83,side,1.31,.22,bronze)
	for spoke in 4:
		var radial := (side*cos(spoke*PI/4)+up*sin(spoke*PI/4))*1.28
		bar(pivot-axis*.83-radial,pivot-axis*.83+radial,.14,bronze)
	scene.put(crown+up*.25,Vector3(.48,.63,.48),gold,4)
	bar(crown,heel,.11,ink)
	scene.put(heel,Vector3(1.69,2.45,1.69),iron,0,PI/4)
	scene.put(end,Vector3(.85,.87,.85),ink,2)
	var sling := end-up*2.39
	bar(end,sling,.064,ink)
	for index in 6:
		var angle := index*TAU/6.
		bar(sling,sling+Vector3(cos(angle),-1.39,sin(angle)),.049,ink)
	var bell := sling-up*1.68
	scene.put(bell,Vector3(1.82,1.37,1.82),bronze,1)
	scene.put(bell-up*.54,Vector3(2.16,.23,2.16),bronze,2)
	scene.put(bell-up*.72,Vector3(1.86,.17,1.86),ink,2)
	scene.put(bell-up*.98,Vector3.ONE*.5,gold,5)

func sunkenDial(origin: Vector3):
	var vertical := (up+axis*.78).normalized()
	var normal := side.cross(vertical).normalized()
	for radius in [4.62,4.11,3.14]:
		var last: Vector3 = origin+side*radius
		for index in range(1,29):
			var phase := PI*index/28
			var point: Vector3 = origin+(side*cos(phase)+vertical*sin(phase))*radius
			bar(last,point,.28 if radius>4.5 else .13,bronze if radius>4.5 else iron)
			last = point
	for index in range(1,24):
		var phase := PI*index/24
		var ray := side*cos(phase)+vertical*sin(phase)
		if index%3==0:
			bar(origin,origin+ray*4.58,.24,iron)
		bar(origin+ray*4.07,origin+ray*(3.35 if index%3==0 else 3.75),.105,ice,index%3==0)
		if index%2==0:
			bar(origin+ray*4.66,origin+ray*4.99,.53,oxide)
	for angle in [.49,2.45]:
		bar(origin+normal*.32,origin+normal*.32+(side*cos(angle)+vertical*sin(angle))*3.42,.17,gold)
	scene.put(origin,Vector3.ONE*1.83,bronze,3)

func inlet():
	for visit in [0,1]:
		var start := 14 if visit==0 else 122
		var count := 54 if visit==0 else 48
		var surface := -0.08 if visit==0 else -2.1
		for index in count:
			var time := start+index*0.5
			scene.chunk = floori(time/4)
			for signValue: int in [-1,1]:
				var offset := signValue*rng.randf_range(24,38)
				var height := basin.sampleHeight(time,offset,absf(offset))
				if height>-2 and index%3==0:
					var pos := at(time,offset,height-0.8)
					scene.put(pos,Vector3(10,3,9),iron,3)
					if index%4==0 and visit==0:
						tower(pos,rng.randf_range(3,9),2.6,visit==1)
					else:
						scene.pine(pos,7.5)
				if time<21.2 or time>33 and time<38.6 or time>130 and time<134 and index%4==0:
					var patch: Vector3 = scene.root.point(time)+side*signValue*rng.randf_range(6.5,15)+up*surface
					if index%3==0:
						reeds(patch,14)
					for leaf in rng.randi_range(2,4):
						var pad := patch+axis*rng.randf_range(-1.8,1.8)+side*rng.randf_range(-1.55,1.55)
						var radius := rng.randf_range(0.5,1.55)
						scene.put(pad,Vector3(radius,0.14,radius),Color("28695b"),2)
						if leaf==0:
							for petal in 6:
								var angle := petal*TAU/6
								scene.put(pad+up*0.24+Vector3(sin(angle),0,cos(angle))*0.18,Vector3(0.16,0.47,0.16),Color("ffa4a0"),5,angle,0.68)
				elif index%3==1 and visit==0:
					var flame := at(time,signValue*rng.randf_range(7,17),surface+0.18)
					if time>=21. and time<=32.:
						continue
					scene.put(flame,Vector3(1.2,0.2,1.1),oxide,2)
					scene.put(flame+up*0.4,Vector3(0.48,0.7,0.48),gold,4,PI/4)
	scene.chunk = 4
	for index in 3:
		var pos := at(15.2+index*1.94,-15.8-1.2*sin(index*1.22),-1.2)
		bar(pos,pos+up*5,0.33,oxide)
		for signValue: int in [-1,1]:
			var fork := pos+up*4+side*signValue*1.5
			bar(pos+up*2.9,fork,0.18,oxide)
			scene.put(fork,Vector3(3.4,2.2,3.4),Color("884760"),3)
	for index in 2:
		var base := at(22.7+index*2.85,19.8,-.52)
		var yaw := PI*.25
		scene.put(base,Vector3(6.4,.76,9.6),iron,0,yaw)
		for edge: int in [-1,1]:
			for corner: int in [-1,1]:
				var leg := base+side*edge*2.62+axis*corner*4.1
				bar(leg,leg+up*3.8,.19,oxide)
				bar(leg+up*3.8,leg-side*edge*2.62+up*4.94,.16,bronze)
				scene.put(leg+up*2.8,Vector3(.4,.68,.4),gold,5)
			for stripe in 9:
				var cover := base+up*4.24+side*edge*1.5+axis*(stripe-4)*1.06
				var silk := Color("a6533d") if index==0 else Color("28747b")
				scene.put(cover,Vector3(3.34,.13,1.08),silk if stripe%4 else Color("f3cb8f"),0,yaw,-edge*.41)
		for bale in 5:
			var bundle := base+axis*(bale-2)*1.52+up*1.02
			scene.put(bundle,Vector3(2.8,1.28,1.43),bronze,0,yaw)
			scene.put(bundle+up*.65,Vector3(.18,.04,1.44),iron,0,yaw)
	var previousRoof := Vector3.ZERO
	for index in 4:
		var pos := at(23.5+index*2.45,-15+2.4*cos(index*2.32),-0.32)
		if index==0:
			pos += up*1.25-side*2.15
		if index==1:
			tower(pos-up*3,9.5,3.8,true)
		elif index==2:
			salvageCrane(pos)
		else:
			scene.house(pos)
		var anchor := pos+up*(8.6 if index==2 else 6.)
		if index>0:
			wire(anchor,previousRoof,3,true)
		previousRoof = anchor
	scene.chunk = 8
	sunkenDial(at(33.46,8.83,-.16))
	mill(at(36.7,-9.65,-.08),3.18)
	for signValue: int in [-1,1]:
		tower(at(39.15,signValue*16,-3),8.2,3.6,false)
func sunken():
	scene.chunk = 10
	for flank: int in [-1,1]:
		for index in 4:
			var base := at(41.25+index*.87,flank*(9.+index*1.45),-3.4)
			var height := 2.3+index*1.42
			bar(base-up*9,base+up*height,1.37,iron)
			scene.put(base+up*height,Vector3(1.92,.49,1.92),bronze,2)
			scene.put(base+up*(height+.37),Vector3(1.15,.27,1.15),ice,4)
			if index:
				var prev := at(41.25+(index-1)*.87,flank*(9.+(index-1)*1.45),height-5.12)
				wire(prev,base+up*(height-.3),1.8,false)
	scene.chunk = 15
	for index in range(0,36,2):
		var time := 54+index*0.36
		for signValue: int in [-1,1]:
			var base := at(time,signValue*rng.randf_range(13,22),-1.3)
			if signValue<0 and time>55.:
				base -= side*17.4+up*4.
			scene.put(base-up*1.35,Vector3(5,4.3,5.6),Color("214057"),3)
			for stem in 4:
				var foot := base+side*rng.randf_range(-1.8,1.8)
				var tip := foot+up*rng.randf_range(1.8,4.4)+axis*rng.randf_range(-1,1)
				var joint := foot.lerp(tip,0.54)
				var color := Color("c96172") if index%3 else Color("a195c4")
				bar(foot,tip,0.15,color)
				bar(joint,joint+side*signValue*0.7+up*0.85,0.12,color)
				scene.put(tip,Vector3.ONE*0.15,ice,5)
	scene.chunk = 17
	for step in 4:
		var width := 6.2+1.5*sin(step*0.6)
		var base := at(66.0+step*0.97,0,-1)
		for signValue: int in [-1,1]:
			var foot := base+side*signValue*(width+7.5)
			var shoulder := foot+up*4-side*signValue*1.4
			bar(foot-up*6,shoulder,0.95,iron)
			bar(shoulder,shoulder+up*1.4-side*signValue*1.6,0.74,bronze)
			scene.put(shoulder,Vector3.ONE*0.48,ice,5)

func heavens():
	for index in range(75,158):
		scene.chunk = floori(index/5)
		var center := at(index,0)
		for spark in 78:
			var pos := center+side*rng.randf_range(-72,72)+up*rng.randf_range(-52,-4)+axis*rng.randf_range(-6,6)
			scene.put(pos,Vector3.ONE*rng.randf_range(0.045,0.22),gold if spark%6==0 else Color("a5caf2"),4)
		if index>=94 and index<=122 and (index<100 or index>=111):
			var signValue := -1 if index%3 else 1
			var bank := center+side*signValue*rng.randf_range(9,27)-up*rng.randf_range(13,21)
			for puff in 12:
				var pos := bank+side*rng.randf_range(-11,11)+up*rng.randf_range(-2.5,2.5)+axis*rng.randf_range(-8,8)
				scene.put(pos,Vector3(12,7,11)*rng.randf_range(0.52,1.42),Color("e4a092") if index<108 else Color("b884ae"),3)
	station()
	scene.chunk = 26
	var center := at(107.5,13,0)
	hoop(center,side,6,0.45,bronze)
	hoop(center,side,5.4,0.12,gold,true)
	for index in 12:
		var angle := TAU*index/12
		var ray := side*sin(angle)+up*cos(angle)
		bar(center+ray*4.6,center+ray*5.3,0.21,gold,true)
	bar(center-up*6,center-up*14,1.54,iron)
	for edge in [-1,1]:
		bar(center+side*edge*4.7-up*3.67,center+side*edge*1.38-up*8.7,.46,bronze)
	for n in 4:
		var y := 8.6+n*1.36
		var width := 5.4-.93*n
		scene.put(center-up*y,Vector3(width,1.13,width),bronze if n==2 else ink,11)
	scene.put(center-up*14.12,Vector3(1.46,1.65,1.46),gold,5)
	scene.put(center,Vector3.ONE*0.7,gold,5)

func station():
	var hall := at(96.7,14,-0.6)
	scene.put(hall,Vector3(8.5,1.3,61),ink,0,PI/4)
	bar(hall-side*4.2-axis*30+up*0.61,hall-side*4.2+axis*30+up*0.61,0.12,gold,true)
	for step in range(-4,5):
		var pos := hall+axis*step*6.8
		var high := 7.8 if abs(step)<=1 else 5.1
		var roof := pos+up*high
		bar(pos,pos-up*8.,2.,ink)
		scene.put(pos-up*7.58,Vector3(3.1,.77,3.1),bronze,2)
		if step<4:
			hoop(pos+axis*3.4-up*4.84,axis,3.4,.73,iron,false,.5)
		scene.put(pos+side*2+up*high*0.5,Vector3(4,high,6.65),Color("693e50"),0,PI/4)
		bar(roof-axis*3.4,roof+axis*3.4,0.34,bronze)
		bar(roof-axis*3.4+up*0.2,roof+axis*3.4+up*0.2,0.058,gold,true)
		for rib in [-3,0,3]:
			for signValue: int in [-1,1]:
				bar(roof+up*0.17+axis*rib,roof+axis*rib+side*signValue*4.66-up*1.72,0.14,bronze)
		for signValue: int in [-1,1]:
			var post := pos+side*3.3*signValue
			bar(post,post+up*(high-1),0.31,bronze)
			bar(post+up*(high-2.6),roof-side*signValue,0.24,bronze)
			scene.put(roof+side*signValue*2.35-up*0.98,Vector3(5.18,0.26,6.85),iron,0,PI/4,-signValue*0.38)
		for pane in 4:
			var window := pos+axis*(pane-1.5)*1.48-side*0.04
			scene.put(window+up*(high*0.46),Vector3(0.17,high*0.54,1.08),gold,4,PI/4)
		bar(pos-side*2.3+up*(high-1),pos-side*2.3+up*(high-2),0.07,ink)
		scene.put(pos-side*2.3+up*(high-2.1),Vector3.ONE*0.52,gold,5)
	for end in [-1,1]:
		var tip: Vector3 = hall+axis*end*29.3+side*2.35
		scene.put(tip+up*3.72,Vector3(4.1,8.,4.1),iron,11)
		for y in [4.97,7.62,9.08]:
			scene.put(tip+up*y,Vector3(4.57,.24,4.57),bronze,11)
		scene.put(tip+up*8.48,Vector3(3.82,1.56,3.82),gold,5)
		scene.put(tip+up*9.04,Vector3(4.62,4.72,4.62),ink,3)

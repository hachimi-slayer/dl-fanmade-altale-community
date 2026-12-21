extends RefCounted

const Rail = preload("res://[Scenes]/Altale/CameraRail.gd")
const up := Vector3.UP
const rock := Color("445e68")
const cream := Color("eab572")
const ink := Color("213547")
const bark := Color("844f37")
const jade := Color("54824b")
const fresh := Color("92b756")
const rose := Color("c76979")
const shell := Color("e0a286")
var art: RefCounted
var level: Node3D
var random := RandomNumberGenerator.new()
var surface := SurfaceTool.new()
var speed: float
var silhouettes: Array[PackedVector3Array] = []
var hitAreas := {}
const lakeBanksState := 6921631758721343169
const lakeTurnsState := -3021780944878661516

func build(scene: RefCounted):
	art = scene
	level = art.root
	speed = level.player.levelData.speed
	random.seed = 615
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	brook()
	random.state = lakeBanksState
	for region in [
		Vector4(16.4,-6,6.2,6.3),
		Vector4(17.8,7.6,5.2,9),Vector4(19,-7.7,7,6.2),Vector4(20.6,6.5,5.4,5.6),
		Vector4(21.75,-7.8,6.1,4.3),Vector4(24.2,7.8,6.1,4.2),Vector4(26.6,-8.8,6.6,6.8),
		Vector4(29.3,10,6.6,7.1),Vector4(32.1,-7,7,5.2),Vector4(33.45,15.4,4.2,5.6),
		Vector4(35.6,-6,5.3,7),Vector4(36.8,7.4,7.3,9),Vector4(38.8,-8.2,5.4,5.9),
		Vector4(54.7,7.4,6.6,7),Vector4(56.4,-6,5.5,8.7),Vector4(57.9,6.5,6.3,6),
		Vector4(60,-7,6.6,8.8),Vector4(61.8,6.7,5.9,9),Vector4(63,-6,6.5,5),Vector4(64.6,7.2,5.9,6)]:
		if absf(region.x-24.7)<.02 or absf(region.x-28.1)<.02 or region.x in [16.6,19.0,21.75,24.2,29.3,36.8,56.4,60.0,63.0]:
			continue
		var site: Vector3 = Rail.anchor(region.x,speed)+art.side*region.y
		bank(site,region.z,region.w,region.x,random.randf_range(-.72,.72))
	for ledge in [
		Vector4(16.85,8.3,8.3,7.8),
		Vector4(18.6,-9.2,8.6,10.2),Vector4(19.65,5.6,4.44,4.1),
		Vector4(21.34,-6.8,5.5,5.2),Vector4(22.46,8.63,8.38,5.36),
		Vector4(23.89,-8.43,7.89,9.1),Vector4(25.56,9.4,4.61,5.42),
		Vector4(27.8,10.5,8.9,7.4),Vector4(28.96,-10.3,10.1,8.5),
		Vector4(30.69,7.96,6.8,6.33),Vector4(33.03,-8.2,8.61,4.6),
		Vector4(34.97,9.4,8.24,9.62),Vector4(37.84,-7.5,7.3,6.7)]:
		var pos: Vector3 = Rail.anchor(ledge.x,speed)+art.side*ledge.y
		bank(pos,ledge.z,ledge.w,ledge.x,.59*sin(ledge.x*1.9))
	random.state = lakeTurnsState
	for index in range(level.stamps.bsearch(54.1),level.stamps.bsearch(65.5)):
		var time: float = level.stamps[index]
		var corner: Vector3 = level.waypoints[index+1]
		var forward: Vector3 = (corner-level.waypoints[index]).normalized()
		if guarded(corner+forward*2.85) or guarded(corner+forward*3.64):
			continue
		var sway := forward.cross(up)*random.randf_range(-.83,.83)
		var site := corner+forward*3.91+sway
		var slope := signf((site-Rail.anchor(time,speed)).dot(art.side))
		var inlet := sin(time*.93+slope*1.57)
		if inlet>.69 and time>3 and time<54:
			var finger: Vector3 = site+art.side*slope*2.46+art.ahead*2.11
			bank(finger,random.randf_range(4.1,5.1),random.randf_range(5.6,8.8),time,random.randf_range(-.34,.34))
		else:
			bank(site,random.randf_range(1.87,2.65),random.randf_range(2.18,3.62),time,random.randf_range(-1.4,1.4))
	for shelf in [
		Vector4(17.36,-5.7,2.45,3.1),Vector4(18.97,4.7,1.76,3.38),Vector4(19.92,-4.68,1.84,3.68),
		Vector4(32.98,5.4,2.25,3.1),Vector4(33.95,-5.3,2.26,5.8),Vector4(34.13,5.48,2.46,5.88),
		Vector4(37.19,-8.2,3.7,4.6),Vector4(37.41,-1.13,1.9,3.4),Vector4(38.01,4.9,2.5,3.6),Vector4(39.26,8.2,2.9,4.4)]:
		var site: Vector3 = Rail.anchor(shelf.x,speed)+art.side*shelf.y
		bank(site,shelf.z,shelf.w,shelf.x,.28*sin(shelf.x*3),true)
	for mouth in [21.667,32.,40.]:
		var lip: Vector3 = level.point(mouth)
		var direction := -1. if mouth==32. else 1.
		var shoulder := lip+Vector3.BACK*direction*3.01
		bank(shoulder-Vector3.RIGHT*direction*6.04,5.43,2.94,mouth,-PI/4+.06,true)
		bank(lip+Vector3.RIGHT*direction*4.86+Vector3.BACK*direction*.54,3.33,3.28,mouth,-.5,true)
	var reefMouth: Vector3 = level.point(54.)
	bank(level.point(32.)+Vector3(-.64,0,4.4),2.45,2.65,32.,.26,true)
	var reefEnd: Vector3 = level.point(65.667)
	bank(reefMouth+Vector3(4.6,0,-1.38),2.8,4.1,54.,-.93)
	bank(reefEnd+Vector3(-4.65,0,3.24),4.28,2.82,65.667,-.82)
	bank(reefEnd+Vector3(3.42,0,-1.14),2.48,3.6,65.667,-.38)
	surface.generate_normals()
	var land := MeshInstance3D.new()
	land.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	land.material_override = mat
	level.add_child(land)
	art.flush(level)
	art = null

func brook():
	var scale := speed/12.
	for shore in [
		Vector4(6,6,6.8,4.2),Vector4(14,-6,8.4,4.),Vector4(16,6,3.6,5.5),
		Vector4(29.,-1.46,3.72,3.68),Vector4(21.9,17.3,6.3,3.6),Vector4(38.75,5.2,5.05,5.09),
		Vector4(28.4,22.4,3.45,6.8),Vector4(43.8,11.,6.2,6.4),
		Vector4(32.45,31.6,4.65,6.8),Vector4(38.9,40.,6.4,6.7),
		Vector4(53.,14.9,5.3,3.43),Vector4(58.7,24.2,4.72,6.1),
		Vector4(45.1,48.6,4.9,7.3),Vector4(55.7,52.4,5.8,5.34),
		Vector4(65.2,32.4,4.6,5.74),Vector4(70.,39.45,4.2,2.68),
		Vector4(60.,60.,5.5,5.2),Vector4(76.8,47.3,5.,6.9),
		Vector4(68.3,65.1,6.8,5.4),Vector4(80.4,67.3,6.2,6.1),
		Vector4(88.9,54.8,6.1,6.4),Vector4(95.6,63.6,6.,6.8),
		Vector4(87.3,77.1,5.9,6.3),Vector4(103.,65.35,6.7,5.9),
		Vector4(96.4,84.,7.2,6.45),Vector4(110.7,72.9,6.8,5.3)
	]:
		var center := Vector3(shore.x,0,shore.y)*scale
		bank(center,shore.z*scale,shore.w*scale,(shore.x+shore.y)/12.,-PI*.25)
	for bar in [
		Vector4(45.25,30.7,1.56,4.6),Vector4(50.4,38.6,2.13,1.26),
		Vector4(55.1,40.5,3.26,2.72),Vector4(66.1,51.04,2.91,1.43),
		Vector4(77.9,58.68,2.99,.26),Vector4(98.4,74.67,2.74,.26),
		Vector4(43.,18.3,2.1,.29),Vector4(42.45,21.75,1.55,.3),
		Vector4(66.5,53.94,1.12,.4),Vector4(78.5,55.45,2.5,.29)
	]:
		var center := Vector3(bar.x,0,bar.y)*scale
		bank(center,bar.z*scale,bar.w*scale,(bar.x+bar.y)/12.,-PI*.25,true)
	for shoal in [
		Vector3(26.,6.1,.52),Vector3(30.,10.,.52),Vector3(40.8,26.7,.79),
		Vector3(50.,26.,.63),Vector3(50.,30.,.68),Vector3(54.,34.,.76),
		Vector3(45.2,35.2,.62),Vector3(53.2,42.2,.66),Vector3(48.4,43.4,.67),
		Vector3(64.8,42.2,.82),Vector3(69.7,57.7,.67),Vector3(68.9,53.7,.69),
		Vector3(75.9,62.2,.71),Vector3(86.1,61.9,.7),Vector3(90.,70.4,.77)
	]:
		var center := Vector3(shoal.x,0,shoal.y)*scale
		var radius: float = shoal.z*scale
		bank(center,radius,radius*.94,(shoal.x+shoal.y)/12.,.26,true)

func rushes(crest: Vector3, length: float, axis: Vector3):
	var count := maxi(1,ceili(length*1.7))
	for stem in count:
		var phase := stem*2.4+crest.x
		var foot := crest+axis*length*((stem+.5)/count-.5)
		var height := .6+.2*cos(phase)
		for blade in 3:
			var angle := phase+blade*2.1
			var tip := foot+Vector3(cos(angle)*.065,height*.36,sin(angle)*.065)
			art.put(tip,Vector3(.19,height,.23),jade.lerp(fresh,.4*blade),1,angle,.54)
		if sin(phase)>.0 or count==1:
			art.put(foot+up*height*.5,Vector3(.045,height,.045),fresh,2)
			art.put(foot+up*height,Vector3(.15,.29,.15),Color("ffd38a"),5)

func maple(base: Vector3, size: float):
	art.chunk = floori((base.x+base.z)/(4.*speed))
	var bole := Color("452e38")
	art.put(base+up*size*.41,Vector3(.23,1.65,.23)*size,bole,2,.2,.08)
	for limb in 5:
		var angle := limb*2.4+.65
		var radial := Vector3(cos(angle),0,sin(angle))
		var reach := .77-.137*limb
		var crown := base+(radial*reach+up*(1.13+.21*limb))*size
		var foot := base+up*size*(.59+.205*limb)
		var delta := crown-foot
		art.put((foot+crown)*.5,Vector3(.11,delta.length()/size,.105)*size,bole,0,-angle,atan2(reach*size,delta.y))
		for spray in 3:
			var tint := Color("a32229").lerp(Color("ffac43"),.103*limb+.15*spray)
			var cluster := crown+radial.rotated(up,spray*2.1)*size*.31
			art.put(cluster+up*.091*spray*size,Vector3(1.34,.39,.94)*size,tint,3,angle+spray*.7,.09)
			art.put(cluster+up*.151*spray*size,Vector3(.95,.2,.61)*size,tint,5,angle+spray*.7,-.08)
	for index in 29:
		var phase := index*2.4
		var offset := Vector3(cos(phase),0,sin(phase))*(1.15+.121*index)
		var pos: Vector3 = base+offset+art.ahead*(2.35+.19*index)
		pos.y = -.032
		art.put(pos,Vector3(.19,.036,.35),Color("ff8055").lerp(cream,.48+.45*sin(phase)),18,phase)

func guarded(pos: Vector3) -> bool:
	for outline in silhouettes:
		if outline[0].distance_squared_to(pos)>430:
			continue
		var inside := true
		for i in outline.size():
			var edge := outline[i]-outline[i-1]
			if edge.cross(pos-outline[i-1]).y>.0:
				inside = false
				break
		if inside:
			return true
	return false

func clip(poly: PackedVector3Array, n: Vector3, origin: Vector3) -> PackedVector3Array:
	var result := PackedVector3Array()
	for i in poly.size():
		var a := poly[i-1]
		var b := poly[i]
		var da := n.dot(a-origin)
		var db := n.dot(b-origin)
		if (da>=0)!=(db>=0):
			result.append(a.lerp(b,da/(da-db)))
		if db>=0:
			result.append(b)
	return result

func tri(a: Vector3,b: Vector3,c: Vector3,tint: Color):
	for p in [a,b,c]:
		surface.set_color(tint)
		surface.add_vertex(p)

func coral(crest: Vector3, heading: float, time: float, large: bool):
	var mix := smoothstep(57.,63.,time)
	var tone := Color("ff9364").lerp(Color("70ffed"),mix)
	var base := Color("b72c57").lerp(Color("258894"),mix)
	var variant := floori(time*3.7)%3
	if large:
		var pearl := crest+up*.72
		for petal in 13:
			var angle := heading+petal*TAU/13.
			var ray := Vector3(sin(angle),0,cos(angle))
			var spread := 1.34+.3*cos(angle*4.)
			var p := crest+ray*spread*.77+up*(.32+.25*sin(petal*2.8))
			art.put(p,Vector3(1.23,.56,spread*1.65),base,3,angle)
			art.put(p+up*.19,Vector3(1.12,.37,spread*1.55),tone,3,angle)
			art.put(p+up*.27,Vector3(.74,.31,spread*1.31),base.lightened(.23),3,angle)
		art.put(pearl,Vector3(1.47,1.55,1.47),tone.lightened(.53),5)
		art.put(pearl+up*.73,Vector3(.38,.16,.39),Color("ffffee"),5)
	elif variant==1:
		for n in 5:
			var phi := heading+n*2.4
			var p := crest+Vector3(cos(phi),0,sin(phi))*.62
			var h := .75+.59*sin(n*1.47+time)
			var r := .4+.23*absf(cos(phi))
			art.put(p+up*(h*.5-.07),Vector3(r,h+.14,r),base,2)
			art.put(p+up*h,Vector3(r*1.09,.14,r*1.09),tone,2)
			art.put(p+up*(h+.083),Vector3(r*.7,.05,r*.7),Color("391842"),2)
	else:
		for n in (9 if variant==0 else 6):
			var angle := n*TAU/9.+time
			var radial := Vector3(cos(angle),0,sin(angle))
			var h := .61+.28*cos(time*3.+n*1.6)
			if variant==0:
				var basePos := crest+radial*.49+up*h*.37
				art.put(basePos,Vector3(.4,h*1.96,.33),base.lightened(.24),3,-angle,.82)
				art.put(basePos+radial*h*.62+up*h*.61,Vector3.ONE*.22,tone,5)
			else:
				var p := crest+up*.17*n+radial*(.38+.06*n)
				art.put(p,Vector3(1.36,.39,1.04),tone,3,angle)
				art.put(p+up*.14,Vector3(1.21,.24,.91),base,3,angle)

func bank(pos: Vector3, w: float, d: float, t: float, yaw: float, shelf := false):
	var grove := t<14.2
	var reef := t>50
	var harbor := t>22 and t<32
	var landing := absf(t-23.89)<.01 or absf(t-30.69)<.01 or absf(t-28.96)<.01
	var large := w>4
	var rng := random.randf()
	var barge := harbor and w<5 and not shelf
	var base := PackedVector3Array()
	var heading := PI/4+yaw
	var long := Vector3(sin(heading),0,cos(heading))
	var crossAxis := Vector3(cos(heading),0,-sin(heading))
	var count := 10 if large else 7
	if barge:
		w = 1.32
	for k in count:
		var phase := k*TAU/count
		base.append(pos+crossAxis*w*cos(phase)+long*d*sin(phase))
	var segment: int = level.stamps.bsearch(t)
	var narrow := shelf and t<15. and minf(w,d)<.32
	for j in range(maxi(0,segment-10),mini(level.waypoints.size()-1,segment+11)):
		var foot := Geometry3D.get_closest_point_to_segment(pos,level.waypoints[j],level.waypoints[j+1])
		var normal := (pos-foot).normalized()
		if pos.distance_to(foot)<maxf(w,d)+2.6:
			var clearance := 1.57+.69*(absf(normal.x)+absf(normal.z)-1.)
			if narrow:
				clearance = 1.19
			if reef and (level.stamps[j]>=53.87 and level.stamps[j]<58.3 or level.stamps[j]>=62.6 and level.stamps[j]<=65.34):
				clearance = 2.04
			base = clip(base,normal,foot+normal*clearance)
			if base.size()<3:
				return
	if t<16.:
		for path in [level.brook.points,level.brook.longPoints]:
			for index in range(1,path.size()):
				var foot := Geometry3D.get_closest_point_to_segment(pos,path[index-1],path[index])
				if pos.distance_to(foot)>maxf(w,d)+2.6:
					continue
				var normal := (pos-foot).normalized()
				var clearance := 1.19 if narrow else 1.57+.69*(absf(normal.x)+absf(normal.z)-1.)
				base = clip(base,normal,foot+normal*clearance)
				if base.size()<3:
					return
	var center := Vector3.ZERO
	for pt in base:
		center += pt
	center /= base.size()
	silhouettes.append(base)
	var height := random.randf_range(.4,1.35) if not large else random.randf_range(.64,1.51)
	if barge:
		height = .52
	if landing:
		height = .21
	var moss := (grove or large and rng>.11 or rng>.79) and not reef
	var cliff := not reef and not grove and large and (t<16 or t>17.5 and t<19.4 or t>26 and t<28.5 or t>34 and t<36)
	if cliff:
		moss = false
		height = 1.19+1.4*absf(cos(t))
	var tint := jade.lerp(fresh,rng*.62) if moss else rock.lerp(Color("899ba3"),rng*.52)
	var slope := Vector3.ZERO
	if grove:
		var bankSide := signf((center-Rail.anchor(t,speed)).dot(art.side))
		slope = (art.side*bankSide+art.ahead*.65*sin(t*1.54)).normalized()
		height = (.61+rng*.45) if not large else (1.25+.92*cos(t*1.8)*cos(t*1.8))
		slope *= height*.63/maxf(w,d)
		tint = Color("375f50").lerp(Color("8ca450"),.18+.68*smoothstep(6.,14.,t))
	if reef:
		height *= 1.12+.72*pow(sin(t*1.97),2.)
		slope = (long*cos(t)+crossAxis*sin(t))*height*.38/maxf(w,d)
		tint = Color("803e69").lerp(Color("156673"),smoothstep(56.,62.,t+rng*2.))
	if barge:
		tint = Color("ad7251")
	if shelf:
		height = .47+absf(sin(t*2))*.36
		tint = Color("476354").lerp(Color("5c7980"),rng)
		if t<16.:
			height = .21 if narrow else .4+rng*.25
			slope = Vector3.ZERO
			tint = jade.lerp(Color("6f9072"),rng)
	var depth := -4.0 if reef else 0.0
	var y := up*depth
	var hull := PackedVector3Array()
	var outer := base.duplicate()
	var top := base.duplicate()
	for i in base.size():
		var rise := (base[i]-center).dot(slope)
		outer[i] = base[i]+up*(height+rise)*(.36 if grove else .58)
		var inset := (.32 if large else .45) if grove else (.14 if moss or barge else .32)
		top[i] = base[i].lerp(center,inset)+up*(height+rise*(1.-inset))
		hull.append(base[i]-up*.23)
		hull.append(outer[i])
		hull.append(top[i])
	for i in base.size():
		var a := base[i-1]-up*(4.8 if reef else 1.1)
		var b := base[i]-up*(4.8 if reef else 1.1)
		var sideTint := (bark if barge else rock).darkened(random.randf_range(.08,.42))
		if reef:
			sideTint = tint.lerp(Color("0e2841"),.56+.21*sin(i*1.7+t))
			var foot := center-up*5.2+long*sin(t*3.)*1.1
			a = a.lerp(foot,.66)
			b = b.lerp(foot,.66)
			tri(b+y,a+y,foot+y-up*1.4,sideTint.darkened(.52))
		if reef:
			var lowA := base[i-1]-up*.23
			var lowB := base[i]-up*.23
			tri(a+y,b+y,lowB+y,sideTint.darkened(.25))
			tri(a+y,lowB+y,lowA+y,sideTint.darkened(.25))
			a = lowA
			b = lowB
		tri(a+y,b+y,outer[i]+y,sideTint)
		tri(a+y,outer[i]+y,outer[i-1]+y,sideTint)
		var rim := tint.darkened(random.randf_range(.11,.28))
		tri(outer[i-1]+y,outer[i]+y,top[i]+y,rim)
		tri(outer[i-1]+y,top[i]+y,top[i-1]+y,rim)
		tri(top[i-1]+y,top[i]+y,center+up*height+y,tint.lightened(random.randf_range(0,.06)))
	art.chunk = floori(t/4)
	if not hitAreas.has(art.chunk):
		var area := Area3D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.monitoring = false
		level.add_child(area)
		hitAreas[art.chunk] = area
	var body := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	for i in hull.size():
		hull[i] -= center
	shape.points = hull
	body.shape = shape
	body.position = center+y
	hitAreas[art.chunk].add_child(body)
	var crest := center+up*height
	if shelf:
		if t<16.:
			if d>4. or w>.8 and w<1.:
				maple(crest,1.18 if d>4. else .77)
			elif narrow:
				var axis := long if d>w else crossAxis
				var reach := 0.
				for vertex in top:
					reach = maxf(reach,absf((vertex-crest).dot(axis)))
				rushes(crest,reach*1.55,axis)
			else:
				rushes(crest,w*.82,crossAxis)
		if absf(t-38.01)<.001:
			art.crownSites[0] = crest
		return
	if grove and t<9. and large:
		if absf(t-5.675)<.01 or absf(t-3.35)<.01:
			maple(crest,.51*minf(w,d))
			return
		if t>2. and sin(t*8.)<.43:
			for index in 3:
				var plant := crest+crossAxis*(index-1)*.91
				var stem := .72+.31*sin(index*4.1+t)
				for leaf in 5:
					var angle := leaf*2.4+t
					var tip := plant+Vector3(cos(angle),0,sin(angle))*.27
					art.put(tip+up*stem*.41,Vector3(.37,stem*1.61,.42),jade.lerp(fresh,.17*leaf),1,-angle,.62)
				art.put(plant+up*stem,Vector3(.24,.49,.25),Color("ffcf95"),5)
			return
	art.solidProps = true
	if barge:
		for n in 4:
			art.put(crest+long*(n-1.5)*.49,Vector3(1.26,.11,.39),bark,0,heading)
		art.put(crest+up*.39,Vector3(.68,.72,.74),cream,0,heading)
		art.put(crest+up*.82,Vector3(.95,.25,1),ink,1)
	elif reef:
		coral(crest,heading,t,large)
	elif landing:
		for plank in 11:
			var deck: Vector3 = crest+art.ahead*(plank-5)*.53
			art.put(deck,Vector3(4.8,.27,.48),bark.lightened(.13*(plank%2)),0,PI/4)
		if t<25:
			dryingRack(crest+up*.14)
		elif t<30:
			spool(art,crest+up*.14,2.66,1.6)
		else:
			tideGauge(crest+up*.14)
	elif cliff:
		for stone in 3:
			var footing := top[stone*3%top.size()].lerp(crest,.5)
			var r := random.randf_range(2.42,4.4)
			for tier in (3-stone):
				var h := .54+tier*.81
				var block := footing+long*tier*.34+up*(h-.42)
				art.put(block,Vector3(r*(1.39-tier*.18),1.05,r*(1.24-tier*.15)),rock.lightened(.13+stone*.05+tier*.043),2,heading+stone+tier*.17)
			for fern in 2:
				art.put(footing+long*(fern*.28-.62)-crossAxis*r*.54,Vector3(.96,1.33,.89),jade.darkened(.17),3)
	elif large and harbor and t<23:
		netFrame(crest)
	elif large and harbor:
		for row in range(-6,7):
			art.put(crest+long*row*.49,Vector3(4.26,.18,.46),bark,0,heading)
		for edge: int in [-1,1]:
			for corner: int in [-1,1]:
				var mast := crest+long*edge*2.38+crossAxis*corner*1.73
				art.put(mast+up*1.33,Vector3(.21,2.72,.21),ink)
				art.put(mast+up*2.35,Vector3(.41,.58,.41),cream,5)
			for stripe in 9:
				var cloth := Color("d26743") if t<27 else Color("2d878c")
				var roof := crest+up*2.98+crossAxis*edge*1.15+long*(stripe-4)*.726
				var shade := Color("f8da9c") if stripe%2==0 else cloth
				art.put(roof,Vector3(2.77,.19,.73),shade,0,heading,edge*.35)
				art.put(roof+crossAxis*edge*1.29-up*.57,Vector3(.105,.38,.73),shade,0,heading)
		for n in 4:
			art.put(crest+up*.59+long*(n-1)*1.05,Vector3(.87,1.18,.87),copperTone(n),2)
	elif grove and (not large or rng>=.47 or t<9.):
		var cluster := top[0].lerp(crest,.6)
		for n in (6 if large else 3):
			var a := t+n*2.4
			var offset := Vector3(cos(a),0,sin(a))*sqrt(n)*.52
			var foot := cluster+offset+up*offset.dot(slope)
			var h := (.36+.23*cos(a*3.))*(1.4 if large else .9)
			if t<7.:
				art.put(foot+up*h*.41,Vector3(.14,h,.14),cream,2)
				art.put(foot+up*h,Vector3(.28+h,.18+h*.43,.28+h),Color("ce6e43").lightened(.16*cos(a)),3)
			else:
				for leaf in 3:
					var phi := a+leaf*2.1
					art.put(foot+up*h*.62,Vector3(.22,h*1.9,.32),fresh.darkened(.14*leaf),1,phi,.68)
				if n%2==0:
					art.put(foot+up*h*1.45,Vector3(.23,.4,.23),Color("ffcd8e"),5)
	elif large and t<35 and rng<.47:
		var trunk := crest-up*.1
		art.put(trunk+up*1.06,Vector3(.49,2.48,.54),bark,2)
		for leaf in 6:
			var a := leaf*TAU/6
			var p := trunk+Vector3(cos(a),2.45+.69*sin(2*a),sin(a))*1.17
			art.put(p,Vector3(3.2,2.74,2.83),Color("d98446").lerp(Color("df5078"),rng) if not grove else jade.darkened(.13+leaf*.048),3)
	elif moss and rng<.73:
		for i in 3:
			art.put(crest+long*(i-1)*.64,Vector3(1.12,1.07,1.52),Color("366445"),3,heading)
	art.solidProps = false
	if large and not reef and rng>.47 and not harbor and not cliff:
		for n in 7:
			var start := top[n%top.size()].lerp(crest,.21)
			var delta := long*random.randf_range(-.68,.68)
			var color := Color("c87b45") if harbor else Color("4e7255")
			if n%3==1 or t>15. and t<40. and n>=3:
				continue
			if not grove:
				art.put(start+delta,Vector3(1.31,.83,1.46),color,3,heading)
			if n==3 and not grove:
				art.put(start+delta+up*.59,Vector3(.23,.38,.23),cream,5)
	if not grove and not reef and not large and not barge:
		for i in 6:
			var root := base[i%base.size()].lerp(center,.18)+up*height*.7
			var heightStem := random.randf_range(.37,1.16)
			art.put(root+up*(heightStem*.38),Vector3(.13,heightStem,.14),Color("a7bc6d"),1,heading,.29)
			if i%2==0:
				art.put(root+up*heightStem*.83,Vector3(.14,.39,.14),Color("ffdda4"),5)
	if not barge and not reef and not harbor and not cliff:
		for n in (5 if large else 1):
			var tuft := top[random.randi_range(0,top.size()-1)].lerp(crest,random.randf_range(.06,.52))
			art.put(tuft,Vector3(.33,random.randf_range(.49,1.1),.34),fresh,1,heading,random.randf_range(-.6,.6))
			if n%4==0:
				art.put(tuft+up*.39,Vector3.ONE*.19,cream,5)

func netFrame(base: Vector3):
	var width := 4.8
	for edge: int in [-1,1]:
		var foot: Vector3 = base+art.side*edge*width*.5
		art.put(foot+up*1.88,Vector3(.26,3.92,.26),bark,2)
		art.put(foot+up*3.72,Vector3(.33,.21,.33),cream,2)
		art.put(foot+up*3.21,Vector3(.85,.4,.07),Color("d36740"),0,PI/4)
	for index in 17:
		var fraction := index/16.
		var top: Vector3 = base+art.side*(fraction-.5)*width+up*(3.-.88*sin(fraction*PI))
		art.put(top-up*.94,Vector3(.046,1.88,.046),Color("528f88"))
		for row in 5:
			var slope := .51*cos(fraction*PI)
			art.put(top-up*row*.46,Vector3(.34,.048,.052),Color("7bb6a4"),0,PI/4,-slope)
		if index%2==1:
			art.put(top,Vector3.ONE*.32,cream if index%4==1 else rose,3)

func dryingRack(base: Vector3):
	var direction: Vector3 = (art.ahead+art.side).normalized()
	for edge: int in [-1,1]:
		var foot := base+direction*edge*2.2
		art.put(foot+up*1.6,Vector3(.19,3.2,.19),ink)
		art.put(foot+up*3.24,Vector3(.32,.22,.32),cream,4)
	for row in 2:
		var rack := base+up*(1.56+1.36*row)
		art.put(rack,Vector3(.16,.16,4.75),bark)
		for index in 8:
			var pos := rack+direction*(index-3.5)*.5
			art.put(pos-up*.27,Vector3(.04,.6,.04),cream)
			art.put(pos-up*.71,Vector3(.21,.8,.32),Color("8abac3") if (index+row)%3 else shell,3,PI/4)
			art.put(pos-up*.41,Vector3(.11,.18,.26),cream,0,PI/4)

func spool(scene: RefCounted, base: Vector3, diameter: float, height: float):
	scene.solid(base+up*height*.5,Vector3(diameter*.79,height,diameter*.79),Color("af7041"),2)
	for layer in 7:
		var rim := layer==0 or layer==6
		var width := diameter if rim else diameter*.81
		var pos := base+up*(.08+(height-.16)*layer/6.)
		scene.solid(pos,Vector3(width,.15 if rim else .058,width),ink if rim else cream,2)
	scene.put(base+up*height,Vector3(diameter*.4,.11,diameter*.4),cream,2)
	scene.put(base+up*(height+.06),Vector3(diameter*.19,.035,diameter*.19),ink,2)

func tideGauge(base: Vector3):
	art.put(base+up*1.74,Vector3(.35,3.48,.38),ink,0,PI/4)
	for tick in 10:
		var pos := base+up*(.28+tick*.31)
		art.put(pos,Vector3(.47 if tick%3 else .87,.105,.45),shell if tick%3 else cream,0,PI/4)
	art.put(base+up*3.91,Vector3(.66,.89,.66),Color("88f4e3"),4,PI/4)
	art.put(base+up*4.54,Vector3(1.29,.58,1.29),ink,1)
	for index in 3:
		var pos: Vector3 = base+art.side*(1.35 if index==1 else -1.14)+art.ahead*(index-1)*1.64
		art.put(pos+up*.45,Vector3(.98,1.21,.98),rose,3)
		art.put(pos+up*.46,Vector3(1.02,.17,1.02),cream,2)

func wharf(scene: RefCounted, road: StaticBody3D, start: Vector3, bend: Vector3, end: Vector3, slot: int):
	var along := (bend-start).normalized()
	var across := (end-bend).normalized()
	var margin := 1.16 if slot<6 else 1.06
	var size := (end-start).abs()+Vector3(margin*2,.52,margin*2)
	var center := (start+end)*.5
	scene.deck(road,center,size,0.0,bark.darkened(.46))
	var span := start.distance_to(bend)+2*margin
	var breadth := bend.distance_to(end)+2*margin
	var wood := Color("a46641") if slot<6 else (Color("977458") if slot<13 else Color("826050"))
	scene.planks(center,along,breadth,span,wood,.007 if slot%4 else .013)
	var inset := margin+.25
	var cargoSize := ((bend-start).length()-inset+.34)*along+((end-bend).length()-inset+.34)*across
	var origin := bend+(across-along)*inset
	var columns := 2 if slot%3 else 3
	var cell := Vector3(cargoSize.x/columns,0,cargoSize.z/2)
	var corner := origin+(-along+across)*cargoSize*.5
	if slot in [0,2]:
		var depth := .8 if slot==0 else .54
		var tray := corner+up*depth
		scene.solid(corner+up*depth*.5,cargoSize+up*depth,Color("38626b"))
		scene.put(tray,Vector3(cargoSize.x-.23,.046,cargoSize.z-.23),Color("162d40"))
		if slot==2:
			for index in 4:
				var pos := tray+Vector3((index%2-.5)*1.24,.37,(index/2-.5)*1.24)
				scene.solid(pos,Vector3(1.14,.8,1.14),Color("b37141"),2)
				scene.put(pos+up*.41,Vector3(.9,.056,.9),ink,2)
				for band in 3:
					scene.put(pos+up*(band-1)*.29,Vector3(1.18,.06,1.18),cream,2)
				for floatIndex in 3:
					scene.put(pos+up*.47+Vector3(.18*cos(floatIndex*2.),0,.18*sin(floatIndex*2.)),Vector3.ONE*.36,rose if index%2 else cream,3)
			return
		for index in 5:
			var catchPos := tray+Vector3((index-2)*.48,.15,.24*sin(index*3.))
			var shade := Color("ffc369") if index%3==0 else Color("86d9d4")
			scene.put(catchPos,Vector3(.41,.38,1.65),shade,3,.12)
			scene.put(catchPos-Vector3(.11,0,.85),Vector3(.38,.18,.32),shade,0,.12)
		return
	if slot in [7,9]:
		scene.solid(corner+up*.2,cargoSize+up*.4,ink)
		if slot==7:
			spool(scene,corner+up*.4,minf(cargoSize.x,cargoSize.z)*.91,1.04)
		else:
			for index in 3:
				var pos := corner+Vector3(.62*cos(index*2.1),.4,.62*sin(index*2.1))
				spool(scene,pos,1.02,.64+index*.28)
		return
	if slot==16:
		scene.solid(corner+up*.42,cargoSize+up*.84,ink)
		for index in 3:
			var post := corner+along*(index-1)*.8
			var height := .37+.38*index
			scene.solid(post+up*(.84+height*.5),Vector3(.74,height,.74),Color("b97941"),2)
			scene.put(post+up*(.84+height),Vector3(.77,.16,.77),cream,2)
			scene.put(post+up*(.93+height),Vector3(.55,.045,.55),ink,2)
		return
	if slot==14:
		scene.solid(corner+up*.32,cargoSize+up*.64,Color("345266"))
		var pivot := corner+up*.71
		for tooth in 12:
			var angle := tooth*TAU/12
			scene.put(pivot+Vector3(sin(angle),0,cos(angle))*1.09,Vector3(.35,.19,.52),cream,0,angle)
		scene.solid(pivot,Vector3(2.14,.28,2.14),Color("bd7741"),2)
		scene.put(pivot+up*.16,Vector3(1.68,.08,1.68),ink,2)
		for spoke in 3:
			scene.put(pivot+up*.22,Vector3(.13,.08,1.72),cream,0,spoke*PI/3)
		scene.put(pivot+up*.29,Vector3(.59,.26,.59),cream,2)
		return
	for column in columns:
		for row in 2:
			var height := .74+.38*((column+row+slot)%3)
			var pos := corner+Vector3((column-(columns-1)*.5)*cell.x,height*.5,(row-.5)*cell.z)
			var crate := cell+up*height-Vector3(.035,0,.035)
			scene.solid(pos,crate,copperTone(column+row).darkened(.32))
			scene.put(pos+up*height*.5,Vector3(.095,.04,crate.z),ink)

func copperTone(index: int) -> Color:
	return Color("bc895d").darkened(index*.16)

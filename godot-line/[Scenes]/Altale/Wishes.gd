extends RefCounted

const up := Vector3.UP
const bronze := Color("ad5940")
const dark := Color("3e3141")
const amber := Color("ffaa45")
const paper := Color("ffdc88")
var homes: Array[Vector3] = []
var lamps: Array[Node3D] = []
var reflections: Array[Vector3] = []
var lit: Array[Node3D] = []
var direction: Vector3
var across: Vector3
var lake: ShaderMaterial

func build(art: RefCounted):
	direction = art.root.finishDirection
	across = direction.cross(up)
	lake = art.lake
	art.chunk = 38
	for i in 10:
		var edge := 1. if i%2 else -1.
		var t := 143.78+i*.748
		var spot: Vector3 = art.root.point(t)+edge*across*(4.31+sin(2.45*i)*.87)-up*14.36
		homes.append(spot)
		reflections.append(Vector3.ZERO)
		var dock := Node3D.new()
		dock.position = spot
		art.root.add_child(dock)
		art.put(Vector3.ZERO,Vector3(1.65,.44,1.65),dark,11)
		art.put(up*.22,Vector3(1.68,.064,1.68),bronze,11)
		for n in 8:
			var a := n*PI*.25
			art.put(.86*Vector3(sin(a),.31,cos(a)),Vector3(.54,.2,.92),Color("6e4557"),3,a)
		art.flush(dock)
		var lamp := Node3D.new()
		art.root.add_child(lamp)
		lamps.append(lamp)
		art.put(Vector3.ZERO,Vector3(1.,1.21,1.),Color("584059"),11)
		art.put(-up*.68,Vector3(.78,.21,.78),bronze,11)
		art.put(up*.636,Vector3(1.12,.15,1.12),bronze,11)
		art.put(up*.73,Vector3(.94,.07,.94),dark,11)
		art.put(up*.79,Vector3(.24,.13,.24),bronze,2)
		for n in 8:
			var a := n*PI*.25
			art.put(.516*Vector3(sin(a),0,cos(a)),Vector3(.031,1.26,.031),bronze,0,a)
		art.flush(lamp)
		var flame := Node3D.new()
		lamp.add_child(flame)
		lit.append(flame)
		art.put(Vector3.ZERO,Vector3(1.015,1.22,1.015),paper if i%3 else Color("ffb875"),14)
		art.put(-up*.58,Vector3(1.071,.13,1.071),amber,14)
		art.put(up*.55,Vector3(1.09,.096,1.09),amber,14)
		art.put(-up*.78,Vector3(.52,.39,.52),Color("ff7e34"),5)
		for panel in 4:
			var a := panel*PI*.5+PI*.25
			var front := Vector3(sin(a),0,cos(a))
			art.put(front*.519,Vector3(.286,.286,.038),bronze,0,a,PI/4)
			art.put(front*.54,Vector3(.176,.176,.034),Color("71fff2"),4,a,PI/4)
		art.put(-up*1.018,Vector3(.044,.47,.044),bronze,0)
		art.put(-up*1.285,Vector3(.15,.19,.15),amber,5)
		art.flush(flame)
		lamp.hide()

func animate(time: float, bag: int):
	if time<130.:
		return
	for i in lamps.size():
		var lamp := lamps[i]
		var t := time-(142.49+i*.608)
		var active := (bag & (1<<i))!=0 and t>-.36
		lit[i].visible = active
		var u := clampf(t,0.,10.) if active else 0.
		var rise := u*u/(u+1.12)
		var side := 1. if i%2 else -1.
		var sway := sin(i*4.37+time*1.59)
		lamp.position = homes[i]+up*(1.06+rise*2.37+.026*sway)
		lamp.position += across*rise*(side*(1.25+.13*sway))+direction*(rise*rise*1.54)
		if active:
			var lift := 24.*smoothstep(149.1,152.3,time)
			lamp.position += up*(lift+maxf(0.,time-151.7)*12.)
		lamp.rotation = Vector3(.062*sway,.62*i+.48*rise,.1*sin(time*1.72+i))
		lamp.visible = not active or t<10.
		lamp.scale = Vector3.ONE*maxf(.001,1.-smoothstep(6.4,10.,u))
		var glow := smoothstep(-.36,.16,t)*(1.-smoothstep(.25,3.6,u)) if active else 0.
		reflections[i] = Vector3(lamp.position.x,lamp.position.z,glow)
	lake.set_shader_parameter("lanterns",reflections)

extends Control

const CROWN := [Vector2(-1,-.55),Vector2(-.45,-.09),Vector2(0,-.92),Vector2(.45,-.09),Vector2(1,-.55),Vector2(.8,.55),Vector2(-.8,.55)]
const ivory := Color("fff6dc")
const mint := Color("7fe7df")
const gold := Color("ffd16c")
const navy := Color("0a2331")
var level: Node3D
var mode := ""
var actions := {}
var serif := SystemFont.new()
var ui := SystemFont.new()
var hover := ""
var victory := false
var cover := 0.
var pulseTime := 0.
var capture := -1
var dragging := ""
var notice := ""
const Preferences = preload("res://[Scenes]/Altale/Preferences.gd")
var prefs: Preferences

func setup(ownerLevel):
	level = ownerLevel
	prefs = level.preferences
	serif.font_names = PackedStringArray(["Georgia","Times New Roman","Noto Serif"])
	ui.font_names = PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"])
	hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func showPage(page: String):
	mode = page
	pulseTime = 0.
	visible = page!=""
	actions.clear()
	hover = ""
	queue_redraw()

func hit(pos: Vector2) -> String:
	if modulate.a<.72:
		return ""
	for key in actions:
		if actions[key].has_point(pos):
			return key
	return ""

func _process(_delta):
	if mode=="ready":
		pulseTime += _delta
		queue_redraw()
		return
	if mode=="":
		return
	if victory and mode=="result" and not level.result:
		queue_redraw()
	var next := hit(get_local_mouse_position())
	if next!=hover:
		hover = next
		queue_redraw()

func textAt(value: String, pos: Vector2, pixels: int, color: Color, face: Font = ui):
	draw_string(face,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,color)

func symbol(pos: Vector2, royal: bool, tint: Color, radius: float):
	var vertices := PackedVector2Array()
	if royal:
		vertices = PackedVector2Array(CROWN)
	else:
		vertices = PackedVector2Array([Vector2(-1,-.28),Vector2(-.55,-.83),Vector2(.55,-.83),Vector2(1,-.28),Vector2(0,.94)])
	for index in vertices.size():
		vertices[index] = vertices[index]*radius+pos
	draw_colored_polygon(vertices,tint)
	if royal:
		draw_line(pos+Vector2(-.78,.76)*radius,pos+Vector2(.78,.76)*radius,tint,2.5,true)
	else:
		draw_polyline(PackedVector2Array([vertices[1],pos+Vector2(0,-.19)*radius,vertices[2]]),Color(navy,.58),2,true)

func buttonFrame(key: String, center: Vector2, width: float, tint := ivory):
	var bounds := Rect2(center-Vector2(width*.5,52),Vector2(width,104))
	actions[key] = bounds
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(25)
	style.set_border_width_all(3)
	style.border_color = tint
	style.bg_color = Color(ivory,.23) if hover==key else Color(navy,.47)
	draw_style_box(style,bounds)

func iconButton(key: String, center: Vector2, width: float):
	buttonFrame(key,center,width)
	var outline := PackedVector2Array()
	if key=="retry" and width<150:
		for step in 35:
			var angle := -.6+step*.149
			outline.append(Vector2(cos(angle),sin(angle))*21.)
		outline.append(outline[-1]+Vector2(7,-15))
		outline.append(outline[-2])
		outline.append(outline[-1]+Vector2(16,4))
	elif key=="home":
		outline = PackedVector2Array([Vector2(-25,-2),Vector2(0,-23),Vector2(25,-2),Vector2(19,-7),Vector2(19,20),Vector2(6,20),Vector2(6,4),Vector2(-6,4),Vector2(-6,20),Vector2(-19,20),Vector2(-19,-7)])
	else:
		outline = PackedVector2Array([Vector2(-14,-24),Vector2(23,0),Vector2(-14,24),Vector2(-14,-24)])
	for index in outline.size():
		outline[index] += center
	draw_polyline(outline,ivory,4,true)

func panel(bounds: Rect2, color: Color, radius: int):
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(radius)
	style.bg_color = color
	draw_style_box(style,bounds)

func sparkle(center: Vector2, radius: float, tint: Color):
	var points := PackedVector2Array()
	for index in 8:
		var ray := Vector2.from_angle(index*PI*.25)
		points.append(center+ray*radius*(1. if index%2==0 else .27))
	draw_colored_polygon(points,tint)

func toolbar():
	var gear := Vector2(size.x-89,78)
	var guide := gear-Vector2(174,0)
	var auto := guide-Vector2(230,0)
	for control in [["settings",gear,106.],["guide",guide,211.],["autoplay",auto,214.]]:
		var bounds := Rect2(control[1]-Vector2(control[2]*.5,49),Vector2(control[2],98))
		actions[control[0]] = bounds
		if hover==control[0]:
			panel(bounds.grow(-6),Color(ivory,.13),42)
	for offset in [68,289]:
		var edge := gear-Vector2(offset,0)
		draw_line(edge-Vector2.UP*15.,edge+Vector2.UP*15.,Color(ivory,.3),2,true)
	var outline := PackedVector2Array()
	for tooth in 8:
		for step in 4:
			var angle: float = (tooth+[-.28,-.17,.17,.28][step])*TAU/8
			outline.append(gear+Vector2.from_angle(angle)*(23 if step in [1,2] else 18))
	outline.append(outline[0])
	draw_polyline(outline,ivory,3.5,true)
	draw_arc(gear,7,0,TAU,32,ivory,3.5,true)
	textAt("引导线",guide+Vector2(-81,11),30,ivory)
	panel(Rect2(guide+Vector2(24,-16),Vector2(61,32)),mint if prefs.guide else Color(ivory,.36),16)
	draw_circle(guide+Vector2(69 if prefs.guide else 40,0),12,navy if prefs.guide else ivory,true,-1.,true)
	for offset in [-79,-65]:
		var tip := auto+Vector2(offset,0)
		draw_polyline(PackedVector2Array([tip+Vector2(-5,-11),tip+Vector2(6,0),tip+Vector2(-5,11)]),mint,3.4,true)
	textAt("AutoPlay",auto+Vector2(-38,10),30,ivory)

func drawHome():
	toolbar()
	var best: int = level.treasure.saved
	var crowns: int = level.treasure.crownCount(best)
	var factor := clampf(size.y/1080.,1.,1.65)
	var title := Vector2(size.x*.5,size.y*.115+maxf(0.,size.y-1080.)*.055)
	draw_string(serif,title-Vector2(360,0),"Altale",HORIZONTAL_ALIGNMENT_CENTER,720,roundi(116*factor),ivory)
	var gems := title+Vector2(0,54*factor)
	var label := "%d/10"%level.treasure.gemCount(best)
	var pixels := roundi(41*factor)
	var width := ui.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	symbol(gems-Vector2(width*.5+9*factor,0),false,mint,21*factor)
	textAt(label,gems+Vector2(30*factor-width*.5,14*factor),pixels,ivory)
	var progress := Vector2(size.x*.5,size.y*.772)
	draw_string(ui,progress+Vector2(-260,21*factor),"%d%%"%level.treasure.bestPercent,HORIZONTAL_ALIGNMENT_CENTER,520,roundi(61*factor),ivory)
	for index in 3:
		symbol(progress+Vector2((index-1)*65,62)*factor,true,gold if index<crowns else Color(ivory,.27),24*factor)
	var play := Vector2(size.x*.5,size.y*.925)
	actions["play"] = Rect2(play-Vector2(150,70)*factor,Vector2(300,140)*factor)
	var active := hover=="play"
	var tint := mint if active else ivory
	for side in [-1,1]:
		var direction: Vector2 = Vector2.RIGHT*side*factor
		var span := 118. if active else 98.
		draw_line(play+direction*66.,play+direction*span,Color(tint,.72),2,true)
		sparkle(play+direction*(span+9.),8.,tint)
	var triangle := PackedVector2Array([Vector2(-23,-36),Vector2(37,0),Vector2(-23,36)])
	for index in triangle.size():
		triangle[index] = play+triangle[index]*factor*(1.12 if active else 1.)
	draw_colored_polygon(triangle,tint)
	if mode=="entry":
		draw_rect(Rect2(Vector2.ZERO,size),Color(navy,cover))

func drawCountdown():
	var remaining: float = level.countdown
	var phase := ceilf(remaining)-remaining
	var fade := smoothstep(0.,.26,remaining)
	var ink := smoothstep(.0,.085,phase)*(1.-smoothstep(.77,1.,phase))*fade
	var center := size*Vector2(.5,.417)
	draw_rect(Rect2(Vector2.ZERO,size),Color(Color("031222"),(.43+.14*(1.-phase))*fade))
	var drift := 16.*(1.-smoothstep(.0,.27,phase))-11.*smoothstep(.72,1.,phase)
	var origin := center+Vector2(-206,64+drift)
	var number := str(ceili(remaining))
	draw_string(serif,origin+Vector2(0,5),number,HORIZONTAL_ALIGNMENT_CENTER,412,198,Color(navy,ink*.48))
	draw_string(serif,origin,number,HORIZONTAL_ALIGNMENT_CENTER,412,198,Color(ivory,ink))
	for side in [-1,1]:
		var ray: Vector2 = Vector2.RIGHT*side
		var outer := center+ray*(104.+148.*(1.-smoothstep(.0,1.,phase)))
		draw_line(center+ray*88.,outer,Color(ivory,ink*.62),2,true)
		sparkle(outer,11.+5.*(1.-phase),Color(ivory,ink))

func choice(key: String, bounds: Rect2, label: String, accent := false):
	actions[key] = bounds
	var color := mint if accent else Color(ivory,.09)
	panel(bounds,color.lightened(.16) if key==hover else color,16)
	var pixels := 30
	while pixels>16 and ui.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>bounds.size.x-12:
		pixels -= 2
	draw_string(ui,bounds.position+Vector2(0,bounds.size.y*.5+pixels*.36),label,HORIZONTAL_ALIGNMENT_CENTER,bounds.size.x,pixels,navy if accent else ivory)

func slider(key: String, start: Vector2, fraction: float):
	var length := 370.
	actions[key] = Rect2(start-Vector2(0,32),Vector2(length,64))
	var knob := start+Vector2(length*fraction,0)
	draw_line(start,start+Vector2(length,0),Color(ivory,.23),7,true)
	draw_line(start,knob,mint,7,true)
	draw_circle(knob,14 if dragging==key or hover==key else 11,ivory,true,-1,true)

func drawSettings():
	var origin := size*.5-Vector2(490,375)
	draw_rect(Rect2(Vector2.ZERO,size),Color(navy,.57))
	panel(Rect2(origin,Vector2(980,750)),Color("0b2230f5"),44)
	textAt("设置",origin+Vector2(64,95),50,ivory)
	draw_line(origin+Vector2(64,139),origin+Vector2(916,139),Color(ivory,.15),2)
	textAt("音乐音量",origin+Vector2(64,218),32,ivory)
	slider("volume",origin+Vector2(345,207),prefs.volume*.01)
	draw_string(ui,origin+Vector2(740,218),"%d%%"%prefs.volume,HORIZONTAL_ALIGNMENT_RIGHT,176,32,mint)
	textAt("音乐延迟",origin+Vector2(64,314),32,ivory)
	choice("earlier",Rect2(origin+Vector2(255,272),Vector2(62,62)),"−")
	choice("later",Rect2(origin+Vector2(743,272),Vector2(62,62)),"+")
	var fraction := float(prefs.delayMs)/prefs.delayLimit
	slider("delay",origin+Vector2(345,303),.5+.5*fraction)
	draw_line(origin+Vector2(530,285),origin+Vector2(530,321),Color(ivory,.5),2)
	draw_string(ui,origin+Vector2(806,313),"%d ms"%prefs.delayMs,HORIZONTAL_ALIGNMENT_RIGHT,118,24,mint)
	textAt("提前",origin+Vector2(340,358),22,Color(ivory,.64))
	textAt("延后",origin+Vector2(675,358),22,Color(ivory,.64))
	textAt("主页音乐",origin+Vector2(64,422),32,ivory)
	actions["music"] = Rect2(origin+Vector2(814,382),Vector2(102,54))
	panel(actions.music,mint if prefs.menuMusic else Color(ivory,.22),27)
	draw_circle(origin+Vector2(889 if prefs.menuMusic else 841,409),20,navy if prefs.menuMusic else ivory,true,-1,true)
	textAt("转向键",origin+Vector2(64,531),32,ivory)
	for index in prefs.bindings.size():
		var pos := origin+Vector2(224+index*142,484)
		var label := "…" if capture==index else prefs.bindingName(prefs.bindings[index])
		choice("bind%d"%index,Rect2(pos,Vector2(90,70)),label,capture==index)
		if prefs.bindings.size()>1:
			choice("drop%d"%index,Rect2(pos+Vector2(91,0),Vector2(41,70)),"×")
	if prefs.bindings.size()<prefs.maxKeys:
		choice("add",Rect2(origin+Vector2(224+prefs.bindings.size()*142,484),Vector2(78,70)),"+",capture==prefs.bindings.size())
	textAt(notice,origin+Vector2(224,596),24,gold)
	choice("reset",Rect2(origin+Vector2(64,625),Vector2(200,76)),"恢复默认")
	choice("done",Rect2(origin+Vector2(716,625),Vector2(200,76)),"完成",true)

func slide(position: Vector2):
	var bounds: Rect2 = actions[dragging]
	var fraction := clampf((position.x-bounds.position.x)/bounds.size.x,0.,1.)
	if dragging=="volume":
		prefs.volume = roundi(100*fraction)
		AudioServer.set_bus_mute(0,prefs.volume==0 or "--mute" in level.args)
	else:
		prefs.delayMs = roundi((fraction*2.-1.)*prefs.delayLimit)
	queue_redraw()

func handleSettings(event: InputEvent):
	if event is InputEventMouseMotion and dragging!="":
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			slide(event.position)
		else:
			dragging = ""
		return
	if not event is InputEventKey and not event is InputEventMouseButton:
		return
	if not event.pressed:
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			dragging = ""
		return
	var code := prefs.inputCode(event)
	if event.is_echo() and (capture>=0 or code not in [KEY_LEFT,KEY_RIGHT]):
		return
	queue_redraw()
	notice = ""
	if capture>=0:
		if code==KEY_ESCAPE:
			capture = -1
		elif not prefs.allowed(code):
			notice = "不可用，请换一个键　·　Esc 取消"
		elif code in prefs.bindings and prefs.bindings.find(code)!=capture:
			notice = "该键已绑定　·　Esc 取消"
		else:
			if capture==prefs.bindings.size():
				prefs.bindings.append(code)
			else:
				prefs.bindings[capture] = code
			capture = -1
		return
	var key := ""
	if code in [KEY_ESCAPE,KEY_ENTER]:
		key = "done"
	elif code in [KEY_LEFT,KEY_RIGHT]:
		key = "earlier" if code==KEY_LEFT else "later"
	elif code==-MOUSE_BUTTON_LEFT:
		key = hit(event.position)
	match key:
		"done":
			dragging = ""
			prefs.apply(level.player)
			if prefs.save():
				showPage("home")
			else:
				notice = "设置未能保存"
		"reset":
			prefs.reset()
			AudioServer.set_bus_mute(0,"--mute" in level.args)
		"volume","delay":
			dragging = key
			slide(event.position)
		"earlier","later":
			var increment := 10 if event.shift_pressed else 1
			prefs.delayMs = clampi(prefs.delayMs+(-increment if key=="earlier" else increment),-prefs.delayLimit,prefs.delayLimit)
		"music":
			prefs.menuMusic = not prefs.menuMusic
		_:
			if key=="add" or key.begins_with("bind"):
				capture = prefs.bindings.size() if key=="add" else key.trim_prefix("bind").to_int()
				notice = "按下键盘或鼠标按键　·　Esc 取消"
			elif key.begins_with("drop") and prefs.bindings.size()>1:
				prefs.bindings.remove_at(key.trim_prefix("drop").to_int())

func drawTap():
	var pulse := .5-.5*cos(pulseTime*TAU/2.6)
	var tint := Color(ivory,(.42+.53*pulse)*smoothstep(0.,.35,pulseTime))
	var tip := Vector2(size.x*.5,size.y-139.)
	var hand := PackedVector2Array([Vector2(-8,26),Vector2(-8,1),Vector2(-6,-5),Vector2(0,-8),Vector2(6,-5),Vector2(8,1),Vector2(8,17),Vector2(23,21),Vector2(31,28),Vector2(28,49),Vector2(21,60),Vector2(-12,60),Vector2(-29,38),Vector2(-28,31),Vector2(-22,29),Vector2(-8,39),Vector2(-8,26)])
	for index in hand.size():
		hand[index] += tip+Vector2(0,5.*(1.-pulse))
	draw_polyline(hand,tint,4,true)

func _draw():
	actions.clear()
	if not level or mode=="":
		return
	if mode=="ready":
		drawTap()
		return
	if mode=="countdown":
		drawCountdown()
		return
	if mode=="settings":
		drawSettings()
		return
	if mode=="entry" and level.entryTime>=.33:
		draw_rect(Rect2(Vector2.ZERO,size),Color(navy,cover))
		return
	if mode in ["home","entry"]:
		drawHome()
		return
	var shade := .72
	if victory:
		shade = lerpf(.54,.21,smoothstep(150.,152.,level.elapsed))
	draw_rect(Rect2(Vector2.ZERO,size),Color(Color("091827"),shade))
	var center := Vector2(size.x*.5,size.y*.36)
	var mask: int = level.treasure.bag
	var count: int = level.treasure.gemCount(mask)
	var earned: int = level.treasure.crownCount(mask)
	for index in 3:
		var tint := gold if index<earned else Color(ivory,.22)
		symbol(center+Vector2((index-1)*116,-112),true,tint,41)
	var fraction := 1. if victory else clampf(level.elapsed/level.finishTime,0.,1.)
	draw_string(ui,center+Vector2(-260,23),"%d%%"%floori(100*fraction),HORIZONTAL_ALIGNMENT_CENTER,520,72,ivory)
	if not victory:
		var bar := StyleBoxFlat.new()
		bar.set_corner_radius_all(7)
		bar.bg_color = Color(ivory,.22)
		draw_style_box(bar,Rect2(center+Vector2(-224,59),Vector2(448,14)))
		if fraction>0:
			bar.bg_color = ivory
			draw_style_box(bar,Rect2(center+Vector2(-224,59),Vector2(448*fraction,14)))
	var digits := "%d/10"%count
	var labelWidth := ui.get_string_size(digits,HORIZONTAL_ALIGNMENT_LEFT,-1,48).x
	var itemRow := 91. if victory else 124.
	symbol(center+Vector2(-labelWidth*.5-12,itemRow),false,mint,22)
	textAt(digits,center+Vector2(32-labelWidth*.5,itemRow+16.),48,ivory)
	var row := Vector2(size.x*.5,size.y*.86)
	if mode=="pause" or (not victory and level.treasure.checkpoint>0):
		iconButton("home",row-Vector2(171,0),104)
		iconButton("resume",row,182)
		iconButton("retry",row+Vector2(171,0),104)
	else:
		iconButton("home",row-Vector2(105,0),104)
		iconButton("retry",row+Vector2(66,0),182)

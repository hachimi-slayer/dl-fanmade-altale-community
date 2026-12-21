extends RefCounted

const defaults := [KEY_SPACE, -MOUSE_BUTTON_LEFT, KEY_ENTER]
const mouseNames := {-1:"左键", -2:"右键", -3:"中键", -8:"侧键 1", -9:"侧键 2"}
const reserved := [KEY_ESCAPE, KEY_R, KEY_P, KEY_M, KEY_C, KEY_CTRL, KEY_ALT, KEY_META, KEY_SHIFT]
const maxKeys := 5
const delayLimit := 500
const previewStart := 91.6
const previewEnd := 107.
const crossfade := .4
const settingsPath := "user://altale-settings.cfg"
var path := settingsPath
var bindings := defaults.duplicate()
var volume := 100
var delayMs := 0
var menuMusic := true
var guide := false
var preview := AudioStreamPlayer.new()
var incoming := AudioStreamPlayer.new()

func loadValues(player: Player):
	var config := ConfigFile.new()
	if config.load(path)!=OK and path==settingsPath:
		for folder in ["Lumen","GodotLine"]:
			if config.load(ProjectSettings.globalize_path("user://../"+folder+"/lumen-settings.cfg"))==OK:
				break
	var stored = config.get_value("controls","turn",defaults)
	var valid := []
	if stored is Array:
		for code in stored:
			if code is int and allowed(code) and not valid.has(code) and valid.size()<maxKeys:
				valid.append(code)
	bindings = valid if not valid.is_empty() else defaults.duplicate()
	volume = clampi(config.get_value("music","volume",roundi(player.musicVolume*100)),0,100)
	delayMs = clampi(config.get_value("music","delay",roundi(player.musicDelay*1000)),-delayLimit,delayLimit)
	menuMusic = config.get_value("music","menu",true)
	guide = config.get_value("controls","guide",false)
	apply(player)

func apply(player: Player):
	player.musicVolume = volume*.01
	player.musicDelay = delayMs*.001

func save() -> bool:
	var config := ConfigFile.new()
	config.set_value("controls","turn",bindings)
	config.set_value("controls","guide",guide)
	config.set_value("music","volume",volume)
	config.set_value("music","delay",delayMs)
	config.set_value("music","menu",menuMusic)
	return config.save(path)==OK

func reset():
	bindings = defaults.duplicate()
	volume = 100
	delayMs = 0
	menuMusic = true
	guide = false

func allowed(code: int) -> bool:
	return mouseNames.has(code) or (code>0 and code not in reserved and code!=KEY_UNKNOWN and not OS.get_keycode_string(code).is_empty())

func bindingName(code: int) -> String:
	if code==KEY_SPACE:
		return "空格"
	if code==KEY_ENTER:
		return "回车"
	if code<0:
		return mouseNames.get(code,"")
	return OS.get_keycode_string(code)

func inputCode(event: InputEvent) -> int:
	if event is InputEventMouseButton:
		return -event.button_index
	if event is InputEventKey:
		var code: int = event.keycode if event.keycode else event.physical_keycode
		return KEY_ENTER if code==KEY_KP_ENTER else code
	return 0

func stopPreview():
	preview.stop()
	incoming.stop()

func updatePreview(fade: float):
	if not menuMusic or volume==0 or fade<=0. or not preview.stream:
		stopPreview()
		return
	var position := preview.get_playback_position()
	if not preview.playing:
		preview.volume_db = -80.
		preview.play(previewStart)
		return
	var gain := volume*.0032*fade
	var phase := smoothstep(previewEnd-crossfade,previewEnd,position)*PI*.5
	var attack := smoothstep(previewStart,previewStart+crossfade,position)
	preview.volume_db = linear_to_db(maxf(.0001,gain*attack*cos(phase)))
	if position>=previewEnd-crossfade:
		if not incoming.playing:
			incoming.stream = preview.stream
			incoming.volume_db = -80.
			incoming.play(previewStart+clampf(position-previewEnd+crossfade,0.,crossfade))
		incoming.volume_db = linear_to_db(maxf(.0001,gain*sin(phase)))
		if position>=previewEnd:
			preview.stop()
			var previous := preview
			preview = incoming
			incoming = previous

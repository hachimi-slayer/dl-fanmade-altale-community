extends Node3D

const Relief = preload("res://[Scenes]/Altale/Relief.gd")
const Crossings = preload("res://[Scenes]/Altale/Crossings.gd")
var landing := 0
var launch := -1.0
var launchPos := Vector3.ZERO
var minHeight := 0.5
var maxHeight := 0.5

const revealTime := 149.1
const finishTime := 152.19275
const coastTime := 3.2
const diagonal := Vector3(0.70710678,0,0.70710678)
const lateral := Vector3(-0.70710678,0,0.70710678)
const scenery = preload("res://[Scenes]/Altale/Scenery.gd")
const rail = preload("res://[Scenes]/Altale/CameraRail.gd")
@onready var player: Player = $BasicOBJ_Group/Player
@onready var sensor: Area3D = $BasicOBJ_Group/Player/Area3D
@onready var camera: Camera3D = $BasicOBJ_Group/Camera3D
@onready var road: StaticBody3D = $Scene_Group/Scene_001/Road
var treasure := preload("res://[Scenes]/Altale/Treasures.gd").new()
var front := preload("res://[Scenes]/Altale/Front.gd").new()
var preferences := preload("res://[Scenes]/Altale/Preferences.gd").new()
var guide: MeshInstance3D
static var pending := {}
var previewTime := 0.
var musicBox: Node3D
var showcase := false
var outroTime := 0.
var coast := 0.
var entryTime := -1.
var entryShot := false
var practice := false
var stamps: Array[float] = []
var playback: Array[float] = []
var densePlayback := false
var brook := preload("res://[Scenes]/Altale/Brook.gd").new()
var waypoints: Array[Vector3] = [Vector3.ZERO]
var finishDirection: Vector3
var sceneArt := scenery.new()
var elapsed := 0.0
var currentNote := 0
var running := false
var autoPlay := false
var args := OS.get_cmdline_user_args()
var simulated := "--verify" in args
var frames := 0
var result := false
var lastClock := 0
var frameTimes: Array[float] = []
var snapshot := 0
var maxDrift := 0.0
var paused := false
var countdown := 0.
var pauseVelocity := Vector3.ZERO
var inputTurns := 0
var paceChange := 0.
var paceLeft := 0.
static var selected := 0
const chapters := [0.0,12.05,39.99,54.12,70.02,76.31,92.08,120.08,137.4]
var waitingStart := false
var collisionReason := "FALL"
var capturePath := ""
var checkpoints := [0.0,2.8,6.2,10.5,13.3,15.5,19.4,23.2,26.1,29.1,33.3,37.7,41.1,44.6,48.3,53.1,57.7,61.6,65.8,68.2,72.1,75.0,77.4,79.4,81.2,82.9,84.5,89.5,93.6,96.2,98.5,104.0,108.7,114.5,118.0,123.3,128.0,132.9,137.2,141.4,146.5,150.0]
var cameraFaults := 0
var previewFaults := 0

func localMusic() -> AudioStreamMP3:
	var embedded := "res://Altale.mp3"
	if ResourceLoader.exists(embedded):
		var music := load(embedded) as AudioStreamMP3
		if music:
			print("Embedded Altale soundtrack: %.2f s" % music.get_length())
			return music
	var folder := ProjectSettings.globalize_path("res://../") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	var track := folder.path_join("Altale.mp3")
	if FileAccess.file_exists(track):
		return AudioStreamMP3.load_from_file(track)
	print("Altale.mp3 not found. Playing without music.")
	return null

func _ready():
	if "--mute" in args:
		AudioServer.set_bus_mute(0,true)
	player.levelData = player.levelData.duplicate()
	if not ((simulated or "--test" in args) and (DisplayServer.get_name()=="headless" or "--mute" in args)):
		player.levelData.levelAudioClip = localMusic()
	player.set_process_input(false)
	player.set_process(false)
	preferences.loadValues(player)
	add_child(preferences.preview)
	add_child(preferences.incoming)
	if not "--mute" in args:
		preferences.preview.stream = player.levelData.levelAudioClip
	if preferences.volume==0:
		AudioServer.set_bus_mute(0,true)
	var contact := BoxShape3D.new()
	contact.size = player.mesh.get_aabb().size
	sensor.get_node("CollisionShape3D").shape = contact
	sensor.area_entered.connect(onRock.unbind(1))
	for child in player.get_children():
		if child is CanvasLayer:
			child.hide()
			child.process_mode = Node.PROCESS_MODE_DISABLED
	var dataPath := "res://[Scenes]/Altale/turns.json"
	var notes = JSON.parse_string(FileAccess.get_file_as_string(dataPath))
	var previous := 0.0
	var speed := player.levelData.speed
	player.set_gravity_override(Vector3.DOWN*26)
	for value in notes:
		var stamp: float = value*0.001
		var direction := directionFor(stamps.size())
		waypoints.append(waypoints.back()+direction*speed*(stamp-previous))
		stamps.append(stamp)
		previous = stamp
	assert(not stamps.is_empty())
	finishDirection = directionFor(stamps.size())
	waypoints.append(point(finishTime+coastTime+.4))
	brook.build(self)
	playback = stamps
	sceneArt.build(self,road)
	if not sceneArt.motion or not sceneArt.dreams or not sceneArt.skyline:
		get_tree().quit(1)
		return
	var launchOptions := pending
	pending = {}
	showcase = launchOptions.get("showcase",false)
	for argument in args:
		if argument.begins_with("--capture="):
			capturePath = argument.trim_prefix("--capture=")
		if argument.begins_with("--chapter="):
			if launchOptions.is_empty():
				selected = clampi(argument.get_slice("=",1).to_int()-1,0,8)
	elapsed = launchOptions.get("time",chapters[selected])
	if elapsed==0. and (showcase or ("--dense" in args and (simulated or "--test" in args))):
		playDense()
	currentNote = playback.bsearch(elapsed)
	player._currentDirection = currentNote%2
	player.rotation_degrees = player.currentDirection
	player.position = point(elapsed)+Vector3.UP*(0.5+Relief.height(elapsed))
	landing = Relief.edges.bsearch(elapsed)
	PhysicsServer3D.body_set_state(player.get_rid(),PhysicsServer3D.BODY_STATE_TRANSFORM,player.global_transform)
	player.OnTurn.connect(countTurn)
	autoPlay = simulated or "--miss" in args or "--early" in args
	if not simulated and not "--bench" in args:
		Engine.max_fps = 120
	practice = selected!=0 or launchOptions.get("assisted",false)
	treasure.build(self,launchOptions)
	$HUD.add_child(front)
	front.setup(self)
	cameraPose()
	if launchOptions.has("time") or launchOptions.has("retry"):
		beginEntry(false)
	elif not autoPlay and not "--bench" in args and not selected and not launchOptions.has("retry"):
		front.showPage("home")
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		preview()

func playDense():
	densePlayback = true
	playback = brook.longTaps.slice(0,brook.longTaps.bsearch(brook.demoMerge,false))
	playback.append_array(stamps.slice(stamps.bsearch(brook.demoMerge,false),stamps.bsearch(114.)))
	playback.append_array(Crossings.upperTurns)
	playback.append_array(stamps.slice(stamps.bsearch(116.,false)))

func playbackPoint(time: float) -> Vector3:
	if densePlayback and time<=brook.demoMerge:
		return brook.demoPoint(time)
	if densePlayback and time>114. and time<116.:
		return Crossings.upperPoint(self,time)
	return point(time)

func preview():
	if not musicBox:
		musicBox = preload("res://[Scenes]/Altale/MusicBox.gd").new()
		add_child(musicBox)
		musicBox.build(sceneArt)
	musicBox.present(camera,previewTime,maxf(entryTime,0.))

func beginEntry(fromMenu: bool):
	entryTime = 0. if fromMenu else .33
	entryShot = elapsed==0.
	waitingStart = false
	front.showPage("entry")
	front.cover = 0. if fromMenu else 1.

func enterLevel(delta: float):
	entryTime = minf(1.12,entryTime+minf(delta,.05))
	preferences.updatePreview(1.-smoothstep(0.,.32,entryTime))
	if entryTime<.33:
		preview()
	else:
		if musicBox:
			musicBox.queue_free()
			musicBox = null
		cameraPose()
		var glide := 1.-smoothstep(.33,1.12,entryTime)
		camera.position += (Vector3.UP*3.2-lateral*1.65)*glide
	front.cover = smoothstep(.01,.29,entryTime)*(1.-smoothstep(.36,.85,entryTime))
	front.queue_redraw()
	if entryTime>=1.12:
		entryTime = -1.
		if showcase:
			autoPlay = true
			front.showPage("")
		else:
			front.showPage("ready")

func _exit_tree():
	if running and not result:
		treasure.saveBest(false,elapsed)

func resetRun(options: Dictionary):
	pending = options
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player.SoundTrack:
		player.SoundTrack.stop()
	get_tree().reload_current_scene()

func action(choice: String):
	match choice:
		"play":
			beginEntry(true)
		"autoplay":
			if front.mode=="home":
				showcase = true
				playDense()
				beginEntry(true)
		"settings":
			front.showPage("settings")
		"guide":
			if front.mode=="home":
				preferences.guide = not preferences.guide
				if not preferences.save():
					push_warning("Cannot save guide preference")
				front.queue_redraw()
		"sound":
			if not "--mute" in args and preferences.volume>0:
				AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
		"home":
			selected = 0
			resetRun({"home":true})
		"retry":
			resetRun({"retry":true,"assisted":practice,"showcase":showcase})
		"resume":
			if paused:
				togglePause()
			elif result and treasure.checkpoint>0 and not front.victory:
				resetRun({"time":treasure.checkpoint,"assisted":practice or autoPlay})

func togglePause():
	if paused and countdown<=0.:
		countdown = 3.
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		front.showPage("countdown")
		return
	if not paused:
		pauseVelocity = player.linear_velocity
		player.freeze = true
	paused = true
	countdown = 0.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	front.showPage("pause")
	if player.SoundTrack:
		player.SoundTrack.stream_paused = true

func resumePlay():
	paused = false
	front.showPage("")
	player.freeze = false
	player.linear_velocity = pauseVelocity
	if player.SoundTrack:
		player.SoundTrack.stream_paused = false
	lastClock = Time.get_ticks_usec()
	if sensor.has_overlapping_areas():
		onRock()

func countTurn():
	inputTurns += 1
	setPace()
	if elapsed>=54. and elapsed<66.:
		sceneArt.dreams.skin.set_shader_parameter("strike",elapsed)
	if elapsed>=86. and elapsed<95.:
		sceneArt.galaxy.set_shader_parameter("struck",elapsed)
	if elapsed>108. and elapsed<122.1:
		sceneArt.resonant.set_shader_parameter("strike",Vector3(player.position.x,player.position.z,elapsed))
		sceneArt.skyline.strike(elapsed)
	if sceneArt.onWater(elapsed):
		sceneArt.splash(player.position,elapsed)

func setPace():
	paceLeft = 0.
	var index := stamps.bsearch(elapsed-.135)
	if index%2==player._currentDirection:
		index += 1
	var matched := index<stamps.size()-1 and absf(elapsed-stamps[index])<=.135
	var offset := player.position-waypoints[index+1] if matched else Vector3.ZERO
	var distance := maxf(absf(offset.x),absf(offset.z)) if matched else INF
	if elapsed<15.2 and brook.matchTurn(self,distance):
		return
	if distance>1.62:
		return
	var outgoing := directionFor(index+1)
	var limit := .54 if stamps[index+1]-stamps[index]<.24 else .28
	paceToward(stamps[index],stamps[index+1],offset.dot(outgoing),Relief.isEdge(stamps[index]),limit)

func paceToward(stamp: float, next: float, offset: float, edge: bool, limit: float):
	var error := elapsed-stamp-offset/player.levelData.speed
	var duration := next-elapsed
	if duration<.06:
		return
	paceLeft = duration*.86 if edge else minf(.54,duration*.86)
	paceChange = clampf(error/paceLeft,-limit,limit)

func directionFor(segment: int) -> Vector3:
	return Vector3.RIGHT if segment%2==0 else Vector3.BACK

func point(stamp: float) -> Vector3:
	var segment := stamps.bsearch(stamp)
	var previous := stamps[segment-1] if segment else 0.0
	return waypoints[segment]+directionFor(segment)*(stamp-previous)*player.levelData.speed

func start():
	if not player.checkGrounded():
		return
	preferences.stopPreview()
	if simulated or (autoPlay and not showcase):
		player.musicDelay = 0
	front.showPage("")
	treasure.allowed = not autoPlay and not practice and not "--bench" in args and not "--test" in args
	LevelManager.musicCheckpointTime = elapsed
	player.Turn()
	running = player.gameStarts
	waitingStart = false
	lastClock = Time.get_ticks_usec()

func _input(event):
	if front.mode=="settings":
		front.handleSettings(event)
		return
	if front.victory and not result and event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE,KEY_P]:
		return
	if entryTime>=0 or (event is InputEventKey and event.echo):
		return
	if front.mode not in ["","ready"] and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		action(front.hit(event.position))
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			if running and not result:
				togglePause()
			elif front.mode!="home":
				action("home")
			return
		match event.keycode:
			KEY_R:
				action("retry")
				return
			KEY_C:
				if result:
					action("resume" if treasure.checkpoint>0 and not front.victory else "retry")
				return
			KEY_P:
				if running and not result and LevelManager.GameState==LevelManager.GameStatus.Playing:
					togglePause()
				return
			KEY_M:
				action("sound")
				return
	if event.is_pressed() and preferences.inputCode(event) in preferences.bindings and not result and not paused:
		if not running:
			if front.mode=="home":
				action("play")
			else:
				waitingStart = true
				start()
		elif not autoPlay and (elapsed<76.3 or elapsed>85.6) and elapsed<stamps.back()+.28 and LevelManager.GameState==LevelManager.GameStatus.Playing:
			player.Turn()

func onRock():
	if running and not result and not paused:
		collisionReason = "HIT"
		player.PlayerDeath(LevelManager.DieReason.Hit)
		finish(false)

func cameraPose():
	var center := rail.anchor(elapsed,player.levelData.speed)
	sceneArt.update(elapsed+outroTime,center)
	if preferences.guide and not showcase and (running or front.mode=="entry"):
		if not guide:
			guide = preload("res://[Scenes]/Altale/Guide.gd").new()
			add_child(guide)
			guide.build(self)
		guide.updateTime(elapsed)
	sceneArt.motion.direct(camera,elapsed,center+Vector3.UP*Relief.cameraHeight(elapsed))
	if elapsed>103. and elapsed<106.:
		var dial := camera.unproject_position(sceneArt.motion.dial)/get_viewport().get_visible_rect().size
		sceneArt.skyline.light.set_shader_parameter("dial",dial)
	if outroTime>0.:
		camera.position += finishDirection*8.*(1.-exp(-coast*1.5))
		camera.position += Vector3.UP*.28*sin(outroTime*.51)+Vector3.RIGHT*.45*sin(outroTime*.32)
	if entryShot and elapsed<1.48:
		var hold := 1.-smoothstep(0.,1.48,elapsed)
		var focus := center+diagonal*7.6
		var startEye := Vector3.UP*16.6-diagonal*11.2-lateral*3.
		camera.position = camera.position.lerp(startEye,hold)
		camera.look_at(focus.lerp(diagonal*2.6,hold))
	if elapsed>141.:
		var sun: Node3D = sceneArt.dreams.eclipse[0]
		var rim: float = sceneArt.dreams.eclipseRadius*sun.scale.x
		var opening := smoothstep(147.4,149.85,elapsed)
		var frameRadius := camera.position.distance_to(sun.position)*.261
		rim = lerpf(rim,maxf(rim,frameRadius),opening)
		sun.scale = Vector3.ONE*(rim/sceneArt.dreams.eclipseRadius)
		sceneArt.lake.set_shader_parameter("sun_center",sun.position)
		sceneArt.lake.set_shader_parameter("sun_radius",rim)
		if elapsed>144.:
			var viewport := get_viewport().get_visible_rect().size
			var origin := camera.unproject_position(sun.position)
			var radius := origin.distance_to(camera.unproject_position(sun.position+Vector3.UP*rim))
			sceneArt.skyline.light.set_shader_parameter("corona",Vector3(origin.x/viewport.x,origin.y/viewport.y,radius/viewport.y))
	if simulated and (elapsed<76.28 or elapsed>84.82) and elapsed<stamps.back()+.05:
		var viewportSize := get_viewport().get_visible_rect().size
		var screen := camera.unproject_position(player.position)/viewportSize
		if screen.x<0.12 or screen.x>0.88 or screen.y>0.92 or screen.y<0.2:
			if cameraFaults%20==0:
				print("Framing ",elapsed," ",screen)
			cameraFaults += 1
		if currentNote<playback.size() and playback[currentNote]-elapsed<1.0:
			var next := playback[currentNote]
			var height := Relief.height(114.) if densePlayback and next in Crossings.upperTurns else Relief.height(next)
			var bend := camera.unproject_position(playbackPoint(next)+Vector3.UP*height)/viewportSize
			if bend.x<0.05 or bend.x>0.95 or bend.y>0.95 or bend.y<0.05:
				previewFaults += 1

func drive(step: float):
	var paced := minf(step,paceLeft)
	paceLeft -= paced
	player._process(step+paced*paceChange)
	minHeight = minf(minHeight,player.position.y)
	maxHeight = maxf(maxHeight,player.position.y)
	if simulated and landing<Relief.edges.size():
		var edge: float = Relief.edges[landing]
		if densePlayback and edge==114.:
			edge = Crossings.upperTurns.back()
		if elapsed>edge and elapsed<edge+1.26:
			if not player.checkGrounded() and launch<0:
				launch = elapsed
				launchPos = player.position
			if launch>=0 and player.checkGrounded() and player.position.y<launchPos.y-1:
				var travel := player.position-launchPos
				print("LAND ",landing," air=",elapsed-launch," advance=",Vector2(travel.x,travel.z).length()," drop=",-travel.y)
				landing += 1
				launch = -1

func _process(delta):
	if result and front.victory:
		outroTime += delta
		var next := minf(coastTime,outroTime)
		if next>coast:
			player._process(next-coast)
			coast = next
		cameraPose()
		return
	if paused and player.SoundTrack and not player.SoundTrack.stream_paused:
		player.SoundTrack.stream_paused = true
	if countdown>0.:
		countdown = maxf(0.,countdown-delta)
		front.queue_redraw()
		if countdown<=.00001:
			countdown = 0.
			resumePlay()
		return
	if result or paused:
		return
	if not running:
		if entryTime>=0:
			enterLevel(delta)
			return
		if front.mode in ["home","settings"] and not autoPlay and not waitingStart:
			previewTime += delta
			preferences.updatePreview(1.)
			preview()
			return
		if (waitingStart or autoPlay) and Engine.get_physics_frames()>4:
			start()
		return
	if LevelManager.GameState!=LevelManager.GameStatus.Playing:
		return
	frames += 1
	var clock := Time.get_ticks_usec()
	if frames>4:
		frameTimes.append((clock-lastClock)/1000.0)
	lastClock = clock
	var target := minf(finishTime,elapsed+delta)
	if "--early" in args and elapsed<1.65 and target>=1.65:
		player.Turn()
	while autoPlay and currentNote<playback.size() and playback[currentNote]<=target:
		drive(playback[currentNote]-elapsed)
		elapsed = playback[currentNote]
		if not ("--miss" in args and currentNote==stamps.bsearch(chapters[selected])):
			player.Turn()
		currentNote += 1
	drive(target-elapsed)
	elapsed = target
	treasure.advance(player.position,elapsed)
	var deviation := player.position-playbackPoint(elapsed)
	maxDrift = maxf(maxDrift,Vector2(deviation.x,deviation.z).length())
	cameraPose()
	if not capturePath.is_empty():
		captureFrame(frames)
	if "--shots" in args and snapshot<checkpoints.size() and elapsed>=checkpoints[snapshot]:
		saveShot(snapshot)
		snapshot += 1
	if "--inspect" in args and frames%4==0 and (elapsed>39 and elapsed<43 or elapsed>66 and elapsed<120):
		var head := camera.unproject_position(player.position)
		print("PROBE ",frames," ",elapsed," ",head.x," ",head.y)
		saveShot(1000+frames)
	if player.position.y < Relief.height(elapsed)-1.5 or not player.isLive:
		if player.isLive:
			player.PlayerDeath(LevelManager.DieReason.Drowned)
		finish(false)
	elif elapsed>=finishTime:
		finish(true)
	elif elapsed>=revealTime and player.checkGrounded() and player._currentDirection==stamps.size()%2:
		if not front.victory:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			front.victory = true
			front.showPage("result")
		front.modulate.a = smoothstep(revealTime,revealTime+1.15,elapsed)

func captureFrame(index: int):
	await RenderingServer.frame_post_draw
	var file := capturePath.path_join("%05d.jpg"%index)
	if get_viewport().get_texture().get_image().save_jpg(file,0.94)!=OK:
		get_tree().quit(1)

func saveShot(index: int):
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.resize(800,450)
	image.save_jpg(ProjectSettings.globalize_path("res://../altale-review/tide-%02d.jpg"%index))

func finish(won: bool):
	result = true
	if guide:
		guide.hide()
	treasure.saveBest(won,elapsed)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if player.SoundTrack:
		player.SoundTrack.stop()
	front.modulate.a = 1. if won else 0.
	if not won:
		var fade := front.create_tween()
		fade.tween_interval(.12)
		fade.tween_property(front,"modulate:a",1.,.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not won or not front.victory:
		front.victory = won
		front.showPage("result")
	frameTimes.sort()
	print("Collection mask=",treasure.bag," checkpoint=",treasure.checkpoint)
	if frameTimes.is_empty():
		frameTimes.append(0.0)
	print("ALTALE won=",won," reason=","END" if won else collisionReason," time=",elapsed," turns=",inputTurns," drift=",maxDrift," frames=",frames," p50/p95/p99(ms)=",frameTimes[frameTimes.size()/2],"/",frameTimes[int(frameTimes.size()*0.95)],"/",frameTimes[int(frameTimes.size()*0.99)])
	if simulated or "--miss" in args or "--early" in args:
		print("Deck min/max ",minHeight," ",maxHeight)
		print("Camera framing exceptions: ",cameraFaults," upcoming turn: ",previewFaults)
		var ok := won and currentNote==playback.size() and inputTurns==playback.size()-playback.bsearch(chapters[selected]) and maxDrift<0.15 and cameraFaults==0 and previewFaults==0
		ok = ok and landing==Relief.edges.size()
		if selected==0:
			ok = ok and treasure.bag==(8191 if densePlayback else 8062)
		if "--miss" in args or "--early" in args:
			var missed := stamps[stamps.bsearch(chapters[selected])]
			ok = not won and elapsed>missed and elapsed<missed+2
			if "--miss" in args:
				var solid := missed<76 or (missed>=109.0 and missed<122.0)
				ok = ok and collisionReason==("HIT" if solid else "FALL")
		if not won:
			for clip in get_children():
				if clip is AudioStreamPlayer:
					clip.stop()
			var deadline := Time.get_ticks_msec()+90
			while Time.get_ticks_msec()<deadline:
				await get_tree().process_frame
		get_tree().quit(0 if ok else 1)

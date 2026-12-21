extends RefCounted

const opening: Array[float] = [
	1.667,1.889,2.,2.667,2.889,3.,3.667,3.889,4.,4.333,4.667,4.889,5.,
	5.667,6.,6.667,7.,7.333,7.667,8.
]
const shortPhrase: Array[float] = [
	9.,9.667,9.889,10.,10.667,11.,11.667,12.,12.333,12.667,12.889,13.
]
const longPhrase: Array[float] = [
	9.667,9.889,10.,
	10.667,10.889,11.,11.667,11.889,12.,12.333,12.667,13.,13.333,
	13.667,13.889,14.,14.667,14.889,15.,15.333,15.667
]
const demoMerge := 10.
var taps: Array[float] = opening.duplicate()
var longTaps: Array[float] = opening.duplicate()
var points: Array[Vector3] = []
var longPoints: Array[Vector3] = []
var outer: Array[Vector3] = []

func build(level):
	taps.append_array(shortPhrase)
	longTaps.append_array(longPhrase)
	points = trace(level,taps)
	longPoints = trace(level,longTaps)
	var join := longTaps.bsearch(demoMerge,false)
	assert(longPoints[join].distance_to(level.point(demoMerge))<.025)
	assert(join%2==level.stamps.bsearch(demoMerge,false)%2)
	outer.append(level.point(4.))
	for second in range(4,8):
		outer.append(outer.back()+level.directionFor(second-1)*level.player.levelData.speed)

func trace(level, beats: Array[float]) -> Array[Vector3]:
	var path: Array[Vector3] = [Vector3.ZERO]
	var previous := 0.
	for index in beats.size():
		var distance: float = (beats[index]-previous)*level.player.levelData.speed
		path.append(path.back()+level.directionFor(index)*distance)
		previous = beats[index]
	assert(path.back().distance_to(level.point(previous))<.025)
	assert(beats.size()%2==level.stamps.bsearch(previous,false)%2)
	return path

func demoPoint(time: float) -> Vector3:
	var index := longTaps.bsearch(time)
	var start := longTaps[index-1] if index else 0.
	return longPoints[index].lerp(longPoints[index+1],(time-start)/(longTaps[index]-start))

func matchTurn(level, mainDistance: float) -> bool:
	var time: float = level.elapsed
	var position: Vector3 = level.player.position
	var second := roundi(time)
	if second>=5 and second<=7 and absf(time-second)<=.105 and level.player._currentDirection==(second-1)%2:
		var offset := position-outer[second-4]
		if maxf(absf(offset.x),absf(offset.z))<=1.62:
			level.paceToward(second,second+1.,offset.dot(level.directionFor(second-1)),false,.28)
			return true
	var best := matchPath(level,mainDistance,taps,points)
	if time>8.2:
		best = matchPath(level,best,longTaps,longPoints)
	return best<mainDistance

func matchPath(level, best: float, beats: Array[float], path: Array[Vector3]) -> float:
	var time: float = level.elapsed
	for index in range(beats.bsearch(time-.105),beats.size()-1):
		var stamp := beats[index]
		if stamp>time+.105:
			break
		if index%2==level.player._currentDirection:
			continue
		var delta: Vector3 = level.player.position-path[index+1]
		var distance := maxf(absf(delta.x),absf(delta.z))
		if distance>=best or distance>1.62:
			continue
		var offset := delta.dot(level.directionFor(index+1))
		var interval := beats[index+1]-stamp
		var limit := .54 if interval<.24 else (.42 if interval<.35 else .28)
		level.paceToward(stamp,beats[index+1],offset,false,limit)
		return distance
	return best

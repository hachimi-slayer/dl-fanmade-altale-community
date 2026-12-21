extends RefCounted

const keys := [
	Vector3(0,-1,-7.4), Vector3(2.7,-12.6,-1.6), Vector3(5.9,-12.3,0),
	Vector3(8.35,-10.4,0), Vector3(10.3,-12,0), Vector3(15.8,-18.7,0), Vector3(22,-18.7,0),
	Vector3(34,-18.2,0), Vector3(39,-15.5,0), Vector3(44.2,-23.6,0),
	Vector3(48.2,-23.6,0), Vector3(53,-12,2.1), Vector3(61,-2,0),
	Vector3(67,1,0), Vector3(70,-3,0), Vector3(73.6,1.7,0), Vector3(75.95,-10,0),
	Vector3(78,3.72,8.48528), Vector3(84.6,59.72,8.48528),
	Vector3(87.1,70,0), Vector3(92,59,0), Vector3(94.8,63,0), Vector3(99.4,58,0),
	Vector3(104,60.5,0), Vector3(110,62,1), Vector3(113.6,66.5,0),
	Vector3(115,65.3,0), Vector3(119,67.6,0), Vector3(122.7,67,0),
	Vector3(125.8,64,0), Vector3(129.2,71,2), Vector3(131.8,79,0),
	Vector3(133.6,79.8,0), Vector3(135.6,73.6,0), Vector3(137,74.4,1.7),
	Vector3(139.5,81,3), Vector3(141.35,86.1,3),
	Vector3(142.5,94.4,8.48528), Vector3(154,191.98,8.48528)
]

static func anchor(time: float, speed: float) -> Vector3:
	var slot := 1
	while slot<keys.size()-1 and time>keys[slot].x:
		slot += 1
	var first: Vector3 = keys[slot-1]
	var last: Vector3 = keys[slot]
	var span := last.x-first.x
	var fraction := (time-first.x)/span
	var inverse := 1.0-fraction
	var across := lerpf(first.y,last.y,fraction*fraction*(3-2*fraction))
	across += span*fraction*inverse*(inverse*first.z-fraction*last.z)
	var forward := time*speed*0.5
	return Vector3(forward,0,forward)+Vector3(-1,0,1)*across/sqrt(2.0)

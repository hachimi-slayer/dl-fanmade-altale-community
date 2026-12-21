extends RefCounted

const edges := [41.,67.,97.,100.,114.]
const depth := [4.0,3.0,1.2,1.3,2.5]

static func height(t: float) -> float:
	var h := 0.0
	for i in edges.size():
		if t>edges[i]+.17:
			h -= depth[i]
	return h

static func cameraHeight(t: float) -> float:
	var h := 0.0
	for i in edges.size():
		h -= depth[i]*smoothstep(edges[i]+.31,edges[i]+1.19,t)
	return h

static func sceneryHeight(t: float) -> float:
	if t>112:
		return -12
	if t>67:
		return -7
	if t>40.6:
		return -4
	return 0

static func isEdge(t: float) -> bool:
	for edge in edges:
		if absf(t-edge)<.002:
			return true
	return false

extends RefCounted

# The same footprint is used by terrain sampling, vegetation and the streamed set.
const HOME=Vector2(-48,-37)
const RUINS=[Vector2(-56.2,-36),Vector2(-38,-37.5)]
const SIGNS=[Vector2(-17.8,-14.5),Vector2(-23.1,-21.6),Vector2(-33.9,-27.3)]
const BENCH=9
const KILN=10
const BELL=11
const FAMILY=12
const KEYS=["log28_seam","log28_mould","log28_bell"]
const LABELS=["Парус на столе","Медная форма","Синяя ставня"]
const STOPS=[Vector2(-1.85,-.75),Vector2(1.73,-1.27),Vector2(2.6,3.8)]

static func inside(p:Vector2)->bool:
	var v:=p-HOME
	return absf(v.x)<3.65 and absf(v.y)<3.1

static func floor_height(relief,p:Vector2,ground:float)->float:
	var v:=p-HOME
	if absf(v.x)>3.65 or v.y< -3.1 or v.y>3.36:return ground
	var level:float=relief.elevation(HOME)+.045+.026*smoothstep(.04,1.7,2.95-v.y)
	level+=.019*(1.-smoothstep(.93,1.16,absf(v.x-.035)))*(1.-smoothstep(1.64,1.84,absf(v.y-.235)))
	return lerpf(level,ground,smoothstep(3.,3.36,v.y))

static func clip_grass(p:Vector2)->bool:
	var v:=p-HOME
	return absf(v.x)<4.03 and v.y> -3.54 and v.y<(4.25 if absf(v.x)<1.45 else 3.48)

static func collision(solid:Array):
	# Radii overlap even for a ray of zero width. Leave a two-metre opening
	# in the south wall. The table, kiln and wheel have separate footprints.
	for side in [-1.,1.]:
		for i in 12:_disc(solid,side*3.65,-3.1+i*6.2/11.,.30)
		for i in 5:_disc(solid,side*(1.38+i*.56),3.10,.30)
	for i in 14:_disc(solid,-3.65+i*7.3/13.,-3.10,.30)
	for z in [-1.52,-.75,.02]:_disc(solid,-2.70,z,.61)
	for x in [2.28,2.93]:
		for z in [-2.22,-1.58]:_disc(solid,x,z,.49)
	for z in [1.73,2.3,2.87]:_disc(solid,4.36,z,.54)

static func _disc(solids:Array,x:float,z:float,radius:float):
	solids.append(Vector3(HOME.x+x,HOME.y+z,radius))

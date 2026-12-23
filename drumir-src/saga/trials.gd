extends RefCounted

# A lit tile toggles its four neighbours. The ferryman occupies the high bit.
# Both moves are reversible. A breadth-first walk from the goal gives the
# shortest next step from any reachable position, even after a detour.
const LIGHTS=511
const FAR_BANK=15
const CROSS=[11,23,38,89,186,308,200,464,416]
var paths:={}
var ordeal=preload("res://saga/ordeals.gd").new()

func sail(state:int,seat:int)->int:
	if seat<0 or seat>3:return -1
	var mask:=1<<seat
	var far:=bool(state&8)
	if far!=bool(state&mask):return -1
	var dest:=state^(mask|8)
	var alone:=(dest if (dest&8)==0 else ~dest)&7
	if (alone&3)==3 or (alone&6)==6:return -1
	return dest

func next_step(kind:String,state:int)->int:
	if not paths.has(kind):
		var lamps:=kind=="lights"
		var goal:int=LIGHTS if lamps else FAR_BANK
		var queue:=[goal]
		var first:={goal:-1}
		var i:=0
		while i<queue.size():
			var here:int=queue[i]
			i+=1
			for n in (9 if lamps else 4):
				var to:int=here^CROSS[n] if lamps else sail(here,n)
				if to!=-1 and not first.has(to):
					first[to]=n
					queue.append(to)
		paths[kind]=first
	return paths[kind].get(state,-1)

func initial(scene:Array)->int:
	if scene[0]=="ordeal":return ordeal.initial(scene)
	return scene[2] if scene[0]=="lights" else 0

func restored(scene:Array,state:int)->int:
	match scene[0]:
		"ordeal":
			if ordeal.hint(scene,state)>=0:return state
		"lights","bridge":
			if next_step(scene[0],state)>=0:return state
		"runes":
			if state>=0 and state<scene[3].length():return state
	return initial(scene)

func hint(scene:Array,state:int)->int:
	match scene[0]:
		"ordeal":return ordeal.hint(scene,state)
		"runes":return int(scene[3][state])
		"mind":return scene[3]
		"lights","bridge":return next_step(scene[0],state)
	return -1

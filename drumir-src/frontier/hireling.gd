extends "res://folk/npc.gd"

# The guard braces the shield. The healer and smith lift their casting hand.
var action:=0.

func _pose():
	super._pose()
	if action<=0.:return
	var phase:=sin(PI*action/.49)
	if role=="guard":
		_rot(5,-.88*phase,0.,-.26*phase)
		_rot(6,-.46*phase)
		_rot(1,-.11*phase,-.36*phase)
	elif role=="priest":
		_rot(3,-1.8*phase,.22*phase,.44*phase)
		_rot(4,-.56*phase)
		_rot(5,-1.08*phase,-.18*phase,-.43*phase)
	elif role=="smith":
		_rot(3,-1.35*phase,.22*phase,.41*phase)
		_rot(4,-.62*phase)

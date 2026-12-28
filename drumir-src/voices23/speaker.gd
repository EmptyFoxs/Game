extends "res://folk/npc.gd"
## A portrait uses the same costume and breathing pose as the witness.
## Apply a brief response on top of that pose, without changing town NPCs.
var age:=0.
var reaction:=""

func prepare(key:String,chapter:int):
	var variants:=["citizen","courier","mason"]
	if key in variants:
		var next:=_resident
		_resident=variants.find(key)
		setup("citizen")
		_resident=next
	else:
		setup(key)
	_time=fmod(chapter*1.47,TAU)
	rotation.y=.21
	attend(-.18,true,false,"")
	_pose()

func respond(action:String):
	age=0.
	reaction=action

func _process(dt:float):
	age+=dt
	super._process(dt)

func _pose()->void:
	var accent:=sin(PI*clampf(age/.93,0.,1.))
	var no:=reaction in ["wrong","trick"]
	voice28=accent
	mood28=-accent if no else accent
	super._pose()
	var turn:float=sin(age*11.)*.30*accent if no else 0.
	var dip:float=(.06+.16*sin(age*8.))*accent
	_add(2,-.13*accent if no else dip,turn,.034*cos(_time*1.5))
	_add(1,(-.105 if no else .064)*accent,.046*accent)
	# Keep props steady. Only gesture with an empty hand.
	if role in ["smith","priest","merchant"]:
		_add(3,-.29*accent,0.,-.085*accent)
		_add(4,-.49*accent)
	elif role=="citizen" and not _basket:
		_add(5,-.4*accent,0.,.15*accent)
		_add(6,-.52*accent)

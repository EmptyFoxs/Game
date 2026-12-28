extends "res://folk/npc.gd"

const People=preload("res://residents/people.gd")
var job:=-1
var available:=true
var _gesture:=0.
var standing:=0

func prepare(uid:int,costume,portrait:=false):
	job=People.job(uid)
	var model:String=People.MODELS[job]
	var variants:=["citizen","courier","mason","pilgrim"]
	var next:=_resident
	if model in variants:
		_resident=variants.find(model)
		super.setup("citizen")
		_resident=next
	else:super.setup(model)
	_time=fmod(uid*1.391,TAU)
	var tint:Color=People.tint(uid)
	var mesh:MeshInstance3D=find_child("Attire",true,false)
	for i in mesh.mesh.get_surface_count():
		var mat:StandardMaterial3D=mesh.mesh.surface_get_material(i)
		if mat.resource_name=="Silk":
			var cloth:StandardMaterial3D=mat.duplicate()
			cloth.albedo_color=Color.WHITE.lerp(tint,.52)
			mesh.set_surface_override_material(i,cloth)
	var width:=.94+.033*(uid%5)
	scale=Vector3(width,.955+.022*(uid%4),width)
	costume.fit(self,job)
	costume.insignia(self,uid/4)
	if portrait:
		greeting=true
		_gesture=.5
		set_process(false)
	_pose()

func _process(dt:float):
	_gesture=move_toward(_gesture,1. if greeting else 0.,dt*3.)
	super._process(dt)

# The parent still controls the legs using its distance-based walk cycle.
# Gestures are local to the upper body, including a working arm or tool.
func _pose():
	mood28=signf(standing)*_gesture
	super._pose()
	if job<0:return
	var time:=_time+job*.43
	var idle:=(1.-_gait)*(1.-_gesture)
	var pulse:=smoothstep(-.13,.97,sin(time*1.86))*idle
	var look:=sin(time*1.42)*.19
	var nod:=.069*sin(_time*4.5)*_gesture
	match job:
		0,7:
			var read:=.29*pulse
			_rot(2,read+nod,look*.67)
			_rot(3,-read)
			_rot(4,-read*.72)
			_rot(5,-read)
			_rot(6,-read*.72)
		1:
			var wave:=maxf(_gesture,pulse*.8)
			_rot(3,-1.34*wave+.33*_gait*cos(_phase*TAU),0.,-.59*wave)
			_rot(4,-1.08*wave,0.,.39*wave*sin(time*6.))
			_rot(2,nod,look)
		2:
			var lift:=smoothstep(.0,.96,cos(time*2.35))*idle
			_rot(3,-.25-.82*lift,0.,-.13)
			_rot(4,-.14-.44*lift)
			_rot(2,.25*idle+nod,look)
		3,11:
			_rot(5,-.63*pulse-.43*_gesture,0.,.15)
			_rot(6,-.87*pulse,0.,-.51*pulse)
			_rot(2,.3*pulse+nod,-.22*pulse)
		4:
			_rot(5,-.15-.74*pulse,0.,.13)
			_rot(6,-.15-.16*pulse)
			_rot(2,nod-.19*pulse,-.47*pulse)
		5:
			_rot(2,.22*idle+nod,-.38*pulse)
			_rot(3,-.38*pulse)
		6:
			_rot(5,-.12-.24*pulse,0.,.1)
			_rot(6,.12+.17*pulse)
			_rot(2,nod,look*1.9)
		8:
			_rot(2,.33*pulse+nod,look*.44)
			_rot(1,.17*pulse)
			_rot(4,-.39*pulse)
		9:
			_rot(2,-.12*idle+nod,look*2.3)
			_rot(3,-1.36*pulse,0.,-.19*pulse)
			_rot(4,-.86*pulse)
		10:
			_rot(5,-.38-.71*pulse,0.,.1)
			_rot(6,-.12+.32*pulse)
			_rot(2,.24*idle+nod,-.43*idle)

	# A suspicious craftsperson looks away and shields their wares. An
	# honoured visitor receives a bow, blended out before walking resumes.
	if _gesture<=0.:return
	if standing<0:
		_rot(2,-.08*_gesture,-.62*_gesture)
		_rot(5,-.54*_gesture,0.,.29*_gesture)
		_rot(6,-1.13*_gesture,0.,-.72*_gesture)
		if job==1:
			_rot(3,-.21*_gesture)
			_rot(4,-.38*_gesture)
	elif standing>0:
		var bow:float=_gesture*(1.-_gait)*(.10+.058*standing)
		_rot(1,bow)
		_rot(2,.78*bow+nod,look*.4)

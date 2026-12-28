extends Node3D

# Model-space rigs face -Z. The actual claw, gauntlet or muzzle drives contact.
const Models=preload("res://hunt/models.gd")
const SCALE := {"marsh":1., "ember":.98, "frost":1.04}
var _art:=Models.new()
var _exotic
var _species:String
var _boss:bool
var _trunk:Node3D
var _legs:=[]
var _limbs:=[]
var _head:Node3D
var _tail:Node3D
var _jaw:Node3D
var _strike:Node3D
var _base:Vector3
var _end:Vector3
var _height:float
var _stride:float
var _travel:=0.
var _motion:=0.
var _clock:=0.
var _hurt:=0.
var _last:=Vector3.ZERO
var _previous:=""
var _glint:StandardMaterial3D
var _surfaces:Array[Node]=[]
var _leap:=0.

# Bound only on a streamed field actor. Dungeons and the campaign still
# use the plane that their gameplay and authored attack poses expect.
var ground:Callable
var grade:=Vector2.ZERO
var inertia:=Vector2.ZERO
var hover:=false
var _lean:=Vector2.ZERO
var _stride_axis:=Vector3.BACK
var _slope:=Vector2.ZERO

var _quality24:=1
var _crest28:ShaderMaterial
var _opening28:=0.

func _signal28():
	if not _trunk:return
	var body:=_trunk as MeshInstance3D
	_crest28=null
	if _quality24>=2:
		_crest28=body.mesh.surface_get_material(0).duplicate()
		_crest28.set_shader_parameter("opening28",_opening28)
	body.material_override=_crest28
	body.extra_cull_margin=.42 if _crest28 else 0.


func _enter_tree():
	if not is_in_group(&"sculpt24"):add_to_group(&"sculpt24")
	refit_sculpt24()

func refit_sculpt24():
	if not is_inside_tree():return
	_quality24=get_tree().get_meta(&"sculpt24",1)
	for item in _surfaces:
		if item.has_meta(&"refit24"):item.get_meta(&"refit24").call(item,_quality24)
	_signal28()

func setup(species:String,boss:bool,glint:StandardMaterial3D):
	_species=species
	_art.species24=species
	_boss=boss
	scale=Vector3.ONE*SCALE.get(species,1.)*(1.415 if boss else 1.)
	_glint=glint
	_clock=fmod(get_instance_id()*.311,TAU)
	_travel=fmod(_clock,.9)
	_last=get_parent().position
	var tag:=species+("Royal" if boss else "Young")
	match _species:
		"marsh":
			_height=.685
			_stride=1.13
			_trunk=_art.part(self,tag,_art.shell.bind(boss),true)
			for s in [-1.,1.]:
				for i in 4:
					var z:float=(i-1.5)*.216
					var hip:=Vector3(.302*s,-.067,z*.7)
					var toe:=Vector3(s*(.966-absf(z)*.54),0,z*2.39+.113)
					_leg(hip,toe,Vector3(s*.23,1.,z*.29),.527,(i+(1 if s>0 else 0))%2*.5,_art.part(self,"Tibia",_art.shell_thigh),_art.part(self,"Dactyl",_art.shell_shin))
				var claw:=_art.part(self,tag+str(s),_art.claw.bind(s,boss))
				var pin:=_art.part(claw,"Pincer"+str(s),_art.pincer.bind(s))
				pin.position=Vector3(-s*.09,.016,-.172)
				_limbs.append([s,_art.part(self,"Tibia",_art.shell_thigh),_art.part(self,"Tibia",_art.shell_thigh),claw,pin])
				_strike=claw
			_base=Vector3(.025,.01,-.048)
			_end=Vector3(.047,0,-.52)
		"ember":
			_height=.971
			_stride=1.36
			_trunk=_art.part(self,tag,_art.basalt.bind(boss),true)
			for s in [-1.,1.]:
				_leg(Vector3(.173*s,-.084,.018),Vector3(.253*s,.133,.026*s),Vector3(.27*s,0.,-1.),.45,.5 if s>0 else 0.,_art.part(self,"Slag",_art.rocklimb),_art.part(self,"Slag",_art.rocklimb),_art.part(self,"Boot",_art.boot))
				_strike=_art.part(self,tag+"Fist",_art.fist.bind(boss))
				_limbs.append([s,_art.part(self,"Slag",_art.rocklimb),_art.part(self,"Slag",_art.rocklimb),_strike])
			_base=Vector3(.005,0,.26)
			_end=Vector3(.012,0,-.273)
		"frost":
			_height=.817
			_stride=1.48
			_trunk=_art.part(self,tag,_art.wolf.bind(boss),true)
			for s in [-1.,1.]:
				for rear in [false,true]:
					var z:=.402 if rear else -.354
					var hip:=Vector3(.185*s,.007,z)
					var toe:=Vector3(.197*s,.075,z+(.114 if rear else -.091))
					_leg(hip,toe,Vector3(.16*s,0,-1. if rear else 1.),.426,.5 if rear==(s>0) else 0.,_art.part(self,"Haunch",_art.haunch),_art.part(self,"Shank",_art.shank),_art.part(self,"Paw",_art.paw))
			_head=_art.part(_trunk,tag+"Head",_art.muzzle.bind(boss))
			_tail=_art.part(_trunk,tag+"Tail",_art.tail.bind(boss))
			_jaw=_art.part(_head,"Jaw",_art.jaw)
			_jaw.position=Vector3(0,-.166,-.077)
			_tail.position=Vector3(0,.089,.51)
			_strike=_head
			_base=Vector3(.005,-.063,.075)
			_end=Vector3(0,-.143,-.458)
		_:
			if preload("res://hunt/ecology.gd").COLORS.has(species):
				_exotic=preload("res://hunt/wildforms.gd").new()
			else:_exotic=preload("res://hunt/exotics.gd").new()
			_exotic.species24=species
			_exotic.setup(self,species)
	_surfaces=find_children("*","MeshInstance3D",true,false)
	_signal28()
	update(0.,"idle",0.)

func _leg(a:Vector3,b:Vector3,pole:Vector3,length:float,phase:float,upper:Node3D,lower:Node3D,paw:Node3D=null):
	_legs.append([a,b,pole,length,phase,upper,lower,paw,Vector3.INF])

func blade()->PackedVector3Array:
	return PackedVector3Array([_strike.global_transform*_base,_strike.global_transform*_end])

func impact():
	_hurt=.162

# Bind segment runs along +Y. Match contact even when feet are at different
# heights. The pole fixes the normal, preventing flips on steep steps.
func _span(part:Node3D,a:Vector3,b:Vector3):
	var d:=b-a
	var e:=d.normalized()
	var ax:=Vector3.BACK if absf(e.x)>.92 else Vector3.RIGHT
	var z:=ax.cross(e).normalized()
	part.transform=Transform3D(Basis(e.cross(z),d,z),a)

func _joint(upper:Node3D,lower:Node3D,shoulder:Vector3,tip:Vector3,pole:Vector3,length:float):
	var axis:=shoulder.direction_to(tip)
	var elbow:=shoulder.lerp(tip,.5)
	var reach:=maxf(.001,length*length-shoulder.distance_squared_to(tip)*.25)
	elbow+=pole.slide(axis).normalized()*sqrt(reach)
	_span(upper,shoulder,elbow)
	_span(lower,elbow,tip)

# A grounded paw remains at one world-space point through stance. A pivot
# or impact releases the anchor rather than stretching the limb. Vertical
# contact uses the same triangle sample as the terrain and combat marks.
func _plant(leg:Array,foot:Vector3,planted:bool)->Vector3:
	var at:=global_transform*foot
	var last:Vector3=leg[8]
	if planted and last.is_finite() and Vector2(last.x-at.x,last.z-at.z).length_squared()<.048:
		at.x=last.x
		at.z=last.z
	else:
		leg[8]=at if planted else Vector3.INF
	at.y+=float(ground.call(Vector2(at.x,at.z)))-global_position.y
	return to_local(at)

func update(dt:float,state:String,phase:float):
	var pos:Vector3=get_parent().position
	var distance:=pos.distance_to(_last)/scale.x
	var on_map:=ground.is_valid()
	if on_map:
		var inv:Basis=get_parent().basis.transposed()
		var delta:Vector3=inv*(_last-pos)
		delta.y=0.
		if delta.length_squared()>.0000001:
			_stride_axis=delta.normalized()
		var tilt:=inv*Vector3(grade.x,0,grade.y)
		var target:=Vector2(-atan(tilt.z),atan(tilt.x))*(.18 if hover else .74)
		_slope=_slope.lerp(target,1.-exp(-dt*14.))
		_lean=_lean.lerp(inertia,1.-exp(-dt*10.))
		inertia*=exp(-dt*15.)
	_last=pos
	_clock+=dt
	var moving:=state=="run"
	_motion=move_toward(_motion,1. if moving else 0.,dt*8.)
	if moving:
		_travel=fposmod(_travel+minf(distance,.35)/_stride,1.)
	if state=="hit" and _previous!="hit":impact()
	_previous=state
	if _hurt>0.:
		_hurt=maxf(_hurt-dt,0.)
		_glint.albedo_color=Color(1.,.64,.28,_hurt*2.6)
		for p in _surfaces:p.material_overlay=_glint if _hurt>0 else null
	var fall:=smoothstep(.0,.79,phase) if state=="dead" else 0.
	var attack:float=phase if state=="attack" else 0.
	var wind:=smoothstep(.03,.46,attack)*(1.-smoothstep(.49,.645,attack))
	var strike:=smoothstep(.465,.646,attack)*(1.-smoothstep(.699,.978,attack))
	# Anticipation follows the combat clock, including pauses and interrupted hits.
	var opening:=wind-.31*strike-.52*fall-1.75*_hurt
	if _opening28!=opening:
		_opening28=opening
		if _crest28:_crest28.set_shader_parameter("opening28",opening)
	var sweep:=smoothstep(.555,.773,attack)
	var walk:=sin(_travel*TAU)
	var sway:=sin(_clock*2.26)
	var y:=_height+.021*sway-.053*walk*walk*_motion-wind*.089
	var recoil:=_hurt*.7
	var pitch:=wind*.188-strike*.243+sway*.025+recoil
	var roll:=.058*_motion*walk+fall*1.21
	if on_map:
		pitch+=(_slope.x+_lean.x)*(1.-fall)
		roll+=(_slope.y+_lean.y)*(1.-fall)
	var fwd:=strike*.234-wind*.103-recoil
	var twist:=.34*wind+(.41-.99*sweep)*strike
	if _species=="marsh":pitch*=.46
	if _species=="frost":
		fwd+=strike*.138
		y+=strike*.064
		twist*=.49
	var centre:=Vector3(_motion*.034*walk,lerpf(y,_height*.246,fall),-fwd)
	_trunk.position=centre
	_trunk.rotation=Vector3(pitch,twist,roll)
	for leg in _legs:
		var step:=fposmod(_travel+float(leg[4]),1.)
		# While the foot is down its backward speed cancels forward motion.
		var z:=step-.28 if step<.56 else .28-.56*smoothstep(.56,1.,step)
		var lift:float=sin((step-.56)/.44*PI) if step>.56 else 0.
		var rise:=lift*(.143 if _species!="marsh" else .092)
		var foot:Vector3=leg[1]+(Vector3.UP*rise+_stride_axis*z*_stride)*_motion
		if _species=="frost" and foot.z<.0:foot+=Vector3(0,.139,-.289)*strike
		var hip:Vector3=_trunk.transform*leg[0]
		foot=foot.lerp(Vector3(foot.x*.5,hip.y*.29+.08,foot.z*.77+.186),fall)
		if on_map and fall<.01:foot=_plant(leg,foot,moving and step<.56 and _motion>.65)
		if leg[7]!=null:
			leg[7].position=foot
			leg[7].rotation=Vector3(-.44*lift*_motion+_slope.x,-.42*foot.x,fall+_slope.y)
			if _quality24>=2:
				# Toe-down at release, then extend before contact.
				leg[7].rotation.x+=lift*_motion*(.20+.28*sin((step-.76)*10.))*(1.-fall)
		_joint(leg[5],leg[6],hip,foot,leg[2],leg[3])
	if _exotic!=null:
		_exotic.animate(self,wind,strike,sweep,walk,fall)
		return
	if _species=="frost":
		_tail.rotation=Vector3(.48+.19*sway-.36*wind,.193*sin(4.*_clock)+walk*_motion*.216,.0)
		_head.position=Vector3(0,.294+.117*wind-.091*strike,-.586-.104*strike)
		_head.rotation=Vector3(.06+wind*.26+.15*strike,.088*sway+strike*(.62-1.31*sweep),-.121*wind+.2*strike)
		if _quality24>=2 and state=="idle":
			var sniff:=maxf(0.,sin(_clock*1.12))
			_head.rotation.x+=.047*sin(_clock*10.)*sniff
			_head.rotation.y+=.19*sniff*sin(_clock*.81)
			_tail.rotation.y+=.1*sniff*sin(_clock*6.4)
		_jaw.rotation.x=-.174-.043*sway-.491*wind-.295*strike*(1.-smoothstep(.57,.657,attack))
		return
	for limb in _limbs:
		var s:float=limb[0]
		var hand:Node3D=limb[3]
		var anchor:Vector3
		var at:Vector3
		var ray:=Vector3(0,0,-1)
		var pole:Vector3
		var length:float
		if _species=="marsh":
			anchor=_trunk.transform*Vector3(.293*s,.014,-.226)
			at=centre+Vector3(s*.556,.013+.068*s*sway,-.624-.058*s*walk*_motion)
			at+=Vector3(.158*s,.202,.108)*wind
			if s>0.:
				ray=Vector3.FORWARD.rotated(Vector3.UP,lerpf(-1.28,1.03,sweep))
				at=at.lerp(centre+ray*.818+Vector3.UP*.069,strike)
			hand.rotation=Vector3(.118*wind,.243*s+(atan2(-ray.x,-ray.z)-.243*s)*strike,-s*(.124+.278*wind))
			limb[4].rotation.y=s*(.25+.107*sway+.606*wind-.286*strike)
			pole=Vector3(s,-.6,.037)
			length=.321
		else:
			anchor=_trunk.transform*Vector3(.463*s,.41,0.)
			at=centre+Vector3(.637*s,-.264+.053*sway,-.193-.228*s*walk*_motion)
			at+=Vector3(.064*s,.72,.461)*wind
			if s>0.:
				ray=Vector3.FORWARD.rotated(Vector3.UP,lerpf(-1.056,.728,sweep))
				at=at.lerp(centre+ray*1.064+Vector3.UP*.096,strike)
			hand.rotation=Vector3(-.91+.91*strike+wind*.76,atan2(-ray.x,-ray.z)*strike,-.172*s)
			pole=Vector3(s,-.27,.56)
			length=.467
		at=at.lerp(Vector3(anchor.x+s*.322,.123,anchor.z-.319),fall)
		hand.position=at
		_joint(limb[1],limb[2],anchor,at,pole,length)

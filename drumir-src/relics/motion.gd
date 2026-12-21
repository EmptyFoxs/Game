extends RefCounted

# Center of mass moves toward the hilt in the light balance. Relative tempo
# and contact power keep sustained damage within 2% of the standard weapon.
const TIME:=[1.,.86,1.18]
const POWER:=[1.,.85,1.19]
const PACE:=[0.,.16,-.15]
const NAMES:=["Обычный","Лёгкий","Тяжёлый"]

static func apply(unit,grip:int,chain:int,t:float,magic:bool):
	if not is_instance_valid(unit._rig) or unit._job<0:return
	if magic and unit._rig.has_node("SoulForge/Fang"):
		var fang=unit._rig.get_node("SoulForge/Fang")
		fang.scale.y=.22+.78*smoothstep(.34,.52,t)*(1.-smoothstep(.62,.88,t))
	if grip==0:return
	# Sample the animation first, then layer a load transfer over it. The
	# shoulder releases before the wrist. Keep the active arc centred on
	# the original strike, which uses these same moving collision sockets.
	var heavy:=grip==2
	var side:=-1. if chain==1 else 1.
	var swing:=.55 if magic else .465
	var wind:=smoothstep(0.,.23,t)*(1.-smoothstep(.23,swing,t))
	var follow:=smoothstep(swing,.726,t)*(1.-smoothstep(.726,1.,t))
	var carry:=wind-follow
	var arm:int=unit._arm_l if unit._offhand else unit._arm_r
	var height:=1.32 if chain==2 else .86
	if heavy:
		# Brace the hips, load the opposite shoulder and recover below
		# the guard. The finisher uses a deeper downward follow-through.
		unit._offset_rotation(unit._spine,Vector3((.168*follow-.083*wind)*height,-.069*side*carry,.047*side*wind))
		unit._offset_rotation(unit._chest,Vector3(-.11*carry,.142*side*carry,-.072*side*follow))
		unit._offset_rotation(arm,Vector3(.134*wind,-.118*side*carry,-.073*follow))
		unit._offset_rotation(unit._head,Vector3(.095*carry,-.042*side*wind,0.))
	else:
		# A shorter, higher recovery keeps the point in line for a riposte.
		unit._offset_rotation(unit._spine,Vector3(.077*carry,.025*side*wind,-.042*side*follow))
		unit._offset_rotation(unit._chest,Vector3(.059*carry,-.086*side*carry,.044*side*wind))
		unit._offset_rotation(arm,Vector3(-.12*wind,.088*side*carry,.116*follow))
	if magic and is_instance_valid(unit._stave_light):unit._stave_light.global_position=unit.cast_origin()

extends RefCounted
## The party clock counts down, including when a cue starts mid-stride.
## All angles are in the folk rig (+Z forward). Tools follow the hands.

const HELP:=1.5
const REPLY:=1.94
const STRIKE:=26./60.
const HEAL:=47./60.
const BEATS:=[18./60.,29./60.,40./60.,47./60.,54./60.,70./60.]

static func cue(m:Dictionary,at:Vector2,reply:=false):
	# A rescue can interrupt a conversation. Ease from the last arm pose
	# instead of snapping the tools back to their walking positions.
	if m.get("act",0.)>0.:
		var r:Skeleton3D=m.node._rig
		var pose:Array[Quaternion]=[]
		for k in range(1,7):pose.append(r.get_bone_pose_rotation(m.node._bones[k]))
		m.transition=pose
		m.start_height=r.get_bone_pose_position(m.node._bones[0]).y
	m.action_at=at
	m.reply=reply
	m.act=REPLY if reply else HELP

static func animate(m:Dictionary,i:int,dt:float,walk:bool):
	var n=m.node
	n.walking(walk)
	n._process(dt)
	if not n.is_visible_in_tree():return
	var t:float=(REPLY if m.reply else HELP)-m.act
	var answer:=int(m.get("answer",0)) if m.reply else -1
	var fade:=.46 if m.reply else (.3 if i==4 else .42)
	var w:=smoothstep(0.,.35 if m.reply else .23,t)*smoothstep(0.,fade,m.act)
	var swing:float=cos(n._phase*TAU)*n._gait*n._advance*(1.-.95*w)
	var breath:float=.023*sin(2.35*n._time)
	match i:
		2:_smith(n,t,answer,w,swing,breath)
		3:_healer(n,t,answer,w,swing,breath)
		4:_drummer(n,t,answer,w,swing,breath,dt)
	if m.has("transition"):
		if t>=.2:
			m.erase("transition")
			m.erase("start_height")
		else:
			var r:Skeleton3D=n._rig
			var blend:=smoothstep(0.,.2,t)
			var y:=r.get_bone_pose_position(n._bones[0]).y
			_brace(n,(y-m.start_height)*(1.-blend))
			for k in range(1,7):
				var bone:int=n._bones[k]
				var initial:Quaternion=m.transition[k-1]
				r.set_bone_pose_rotation(bone,initial.slerp(r.get_bone_pose_rotation(bone),blend))

# A lowered stance must not displace the contact patches of the boots.
static func _brace(n,amount:float):
	var depth:float=amount*(1.-n._gait)
	if depth<=0.:return
	var r:Skeleton3D=n._rig
	var hip:=r.get_bone_pose_position(n._bones[0])
	hip.y-=depth
	for j in 2:
		var k:=7+3*j
		var foot:=r.get_bone_global_pose(n._bones[k+2]).origin
		foot-=Vector3(hip.x+(-.111 if j==0 else .111),.098,0.)
		n._leg(k,foot,hip.y)
	r.set_bone_pose_position(n._bones[0],hip)

static func _look(n,w:float,pitch:float,yaw:float,roll:=0.):
	var r:Skeleton3D=n._rig
	var head:int=n._bones[2]
	var face:=Quaternion.from_euler(Vector3(pitch,yaw,roll))
	r.set_bone_pose_rotation(head,r.get_bone_pose_rotation(head).slerp(face,w))

# Leave a small curl in the elbow at impact. The shoulder drives the arc
# first, the haft catches up on the downswing and kicks back on contact.
static func _smith(n,t:float,answer:int,w:float,swing:float,breath:float):
	n._rot(3,.19+.16*swing+breath,.10,-.17)
	n._rot(4,-.36-.06*swing,-.12)
	n._rot(5,-.31*swing-breath,0.,.055)
	n._rot(6,-.08-.07*swing)
	if w<=0.:return
	if answer<0:
		var drive:=smoothstep(.21,STRIKE,t)
		var recoil:=smoothstep(STRIKE,.62,t)
		var down:=clampf((t-.265)/(STRIKE-.265),0.,1.)
		var blow:=down*down
		var settle:=smoothstep(.63,1.17,t)
		var force:=drive-.72*recoil-.28*settle
		_brace(n,.093*w*force)
		n._add(1,w*(-.095+.36*force),w*(-.28+.46*drive-.22*settle),-.057*w*force)
		_look(n,w,.16-.19*force,.18-.36*drive+.16*settle)
		n._add(3,w*(-1.13-.21*drive+.23*recoil+.49*settle),w*(-.32+.38*drive),-.01*w)
		n._add(4,w*(-.94+1.06*blow-.4*recoil),w*(.096-.016*drive),.06*w)
		n._add(5,w*(-.61+.84*drive-.44*settle),-.13*w,.29*w)
		n._add(6,w*(-.74+.36*drive))
		return
	var turn:=smoothstep(.57,.94,t)
	match answer:
		0: # Expose the striking face, then indicate the opponent's shoulder.
			n._add(3,-.64*w,.13*w,-.11*w)
			n._add(4,w*(-.62+.23*turn),.36*w,.13*w)
			n._add(5,w*(-.41-.56*turn),-.19*w,.08*w)
			n._add(6,w*(-.86+.56*turn),-.19*w)
			_look(n,w,.27-.2*turn,-.27+.52*turn)
		1: # Size up the head, then remember the boy's height.
			n._add(3,-.38*w,0.,-.03*w)
			n._add(4,-.62*w,.28*w,.05*w)
			n._add(5,w*(-.52+.24*turn),.19*w,.38*w)
			n._add(6,w*(-.86+.49*turn))
			_look(n,w,.31+.14*turn,-.41+.82*turn,-.095)
		2: # Look from the old maker's mark to the space next to it.
			n._add(1,.07*w,.11*w*turn)
			n._add(3,-.4*w,.15*w,.02*w)
			n._add(4,-.63*w,.38*w,w*(.1+.36*turn))
			n._add(5,-.56*w,w*(-.49+.18*turn),.05*w)
			n._add(6,-.73*w,-.14*w)
			_look(n,w,.29,-.18+.41*turn)
		3: # Rehearse two stamps.
			var tap:=sin(PI*clampf((t-.44)/.78,0.,1.)*2.)
			tap*=tap
			n._add(1,.092*w*tap,.075*w)
			n._add(3,-.5*w,w*(.11+.12*turn),.05*w)
			n._add(4,w*(-.42+.19*tap),.4*w,.13*w)
			n._add(5,-.63*w,-.53*w,.005*w)
			n._add(6,-.41*w,-.15*w,-.06*w)
			_look(n,w,.41+.11*tap,.03+.17*turn)

# Keep the roll at the sternum for a beat, then open the elbow as the
# other hand reaches underneath to support the dressing.
static func _healer(n,t:float,answer:int,w:float,swing:float,breath:float):
	n._rot(3,.015+.09*swing+breath,.1,-.16)
	n._rot(4,-.56-.04*swing,.18)
	n._rot(5,-.26*swing-breath,0.,.082)
	n._rot(6,-.13-.07*swing)
	if w<=0.:return
	var ease:=smoothstep(.57,1.12,t)
	match answer:
		-1:
			var offer:=smoothstep(.47,HEAL,t)-.22*smoothstep(.96,1.14,t)
			_brace(n,w*(.07-.052*offer))
			n._add(1,w*(.03+.12*offer),.08*w)
			n._add(3,w*(-.27-.535*offer),w*(.1+.06*offer),w*(-.055+.165*offer))
			n._add(4,w*(-.42+.51*offer),w*(.14-.25*offer),.03*w)
			n._add(5,w*(-.29-.44*offer),w*(-.25-.17*offer),w*(.128-.13*offer))
			n._add(6,w*(-.85+.53*offer),w*(-.42+.23*offer),w*(-.18+.1*offer))
			_look(n,w,.4-.41*offer,-.24+.15*offer)
		0: # Count quietly at the child's height, listening between taps.
			var count:=sin(10.*PI*t)
			_brace(n,.096*w)
			n._add(1,.22*w,.14*w)
			n._add(3,-.27*w,.1*w,-.06*w)
			n._add(4,-.4*w,.14*w)
			n._add(5,w*(-.46+.04*count),-.19*w,.22*w)
			n._add(6,w*(-.6+.135*count),-.19*w)
			_look(n,w,.23+.042*count,.13,-.2)
		1: # Rock a sleeping child in the crook of both arms.
			var rock:=sin(5.8*t)
			n._add(1,.12*w,.15*w*rock,.055*w*rock)
			n._add(3,-.225*w,.11*w,-.04*w)
			n._add(4,-.33*w,.24*w,.1*w)
			n._add(5,-.24*w,-.35*w,.07*w)
			n._add(6,-.68*w,-.47*w,-.13*w)
			_look(n,w,.42,-.11-.05*rock,.18)
		2: # Offer the last roll and wait for a promise.
			n._add(3,w*(-.25-.23*ease),.115*w,-.05*w)
			n._add(4,w*(-.32-.08*ease),w*(.15-.14*ease),.1*w)
			n._add(5,w*(-.24-.32*ease),-.25*w,w*(.07-.04*ease))
			n._add(6,w*(-.68+.24*ease),-.31*w,-.08*w)
			_look(n,w,.32-.34*ease,-.24+.26*ease,.1)
		3: # Trace two quick little bounds at knee height.
			var skip:=sin(11.*t)
			n._add(1,.24*w,.32*w*ease)
			n._add(5,w*(-.54-.09*skip),w*(-.18+.62*ease),.27*w)
			n._add(6,w*(-.23-.13*skip))
			_look(n,w,.38+.06*skip,.19+.2*ease)

# Mirrored grip. At height zero the centres of the felt heads are 25 mm
# over the skin (body y = 228 mm). Lift the whole arm, keeping the tips
# outside the face and nearer to the drum than the wrists.
static func _stick(n,side:int,h:float):
	var mirror:=1.-2.*side
	n._rot(3+2*side,.456-.8*h,(.24-.2*h)*mirror,(-.79+.13*h)*mirror)
	n._rot(4+2*side,-1.6973-.3*h,(.17-.05*h)*mirror,(-.085+.03*h)*mirror)

static func _drummer(n,t:float,answer:int,w:float,swing:float,breath:float,dt:float):
	var punch:=0.
	for j in 2:
		var rest:=.25+(1.-2.*j)*(.058*swing+.04)+breath
		var lift:=rest
		if w>0.:
			match answer:
				-1:
					# Alternate hands, tighten the roll, then land together.
					var strength:=0.
					for k in BEATS.size():
						if k%2!=j and k!=5:continue
						var d:float=t-BEATS[k]
						# A 30 Hz display may skip the exact contact frame.
						# Hold it at the first sample on or after this strike.
						if d>=-.00001 and d<dt-.00001:d=0.
						var span:=.12 if d<0. else .15
						var speed:=maxf(0.,1.-absf(d)/span)
						strength=maxf(strength,speed*speed)
					punch=maxf(punch,strength)
					var accent:=smoothstep(.9,1.055,t)
					lift=(.61+.21*accent)*(1.-strength)
				0: # Three lamps. Raise both beaters on the last flash.
					var blink:=absf(sin(PI*clampf((t-.19)/.55,0.,1.)*2.))
					lift=.22+.26*blink+.84*smoothstep(.74,1.,t)
				1: # Two knocks at the door, then an ear to the road.
					var knock:=clampf(minf(absf(t-.48),absf(t-.75))/.13,0.,1.)
					lift=.48*knock if j==0 else .26+.53*smoothstep(.77,1.14,t)
				2: # A feint, suspended above the skin.
					lift=.17+.6*smoothstep(.26,.54,t)-.46*smoothstep(.89,1.,t)
				3: # Pull the hands back from a remembered blow.
					lift=.14+.69*smoothstep(.61,.81,t)-.51*smoothstep(1.12,1.41,t)
		_stick(n,j,lerpf(rest,lift,w))
	if w<=0.:return
	if answer<0:
		n._add(1,w*(.06+.036*punch),.071*w*sin(15.*t))
		_look(n,w,.18+.082*punch,0.)
	else:
		var look:=smoothstep(.69,1.12,t)
		n._add(1,.07*w,-.18*w*look if answer==1 else 0.)
		_look(n,w,.21+[-.41,-.27,-.18,.18][answer]*look,-.38*look if answer==1 else 0.,.17 if answer==1 else 0.)

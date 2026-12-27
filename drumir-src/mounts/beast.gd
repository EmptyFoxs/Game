extends RefCounted

# All dimensions are in world metres. Each pair of legs shares three
# meshes. The saddle and the skin follow one articulated torso.
const Form=preload("res://mounts/form.gd")
const SEAT:=Vector3(0,1.485,0)
const TREAD:=Vector3(.426,.946,-.14)
const TREAD_SIZE:=Vector3(.167,.024,.125)
const GOLD:=Color("e9b65f")
const HIDE:=Color("533124")
const FLAX:=Color("ffe5b6")
const INK:=Color("241925")

var mount:Node3D
var body:MeshInstance3D
var neck:MeshInstance3D
var tail:MeshInstance3D
var legs:=[]
var form:=Form.new()
var stag:=false
var tier:=0
var fur:=Color("a86240")
var mane:=Color("301f28")
var cloth:=Color("206054")
var time:=0.
var phase:=0.
var tail_phase:=0.
var weight:=0.
var lean:=Vector2.ZERO
var speed:=0.
var balance:=0.
var brace:=0.
var sag:=Vector2(.14,.14)
var hoof_basis:=[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY]
var offsets:=[.0,.5,.25,.75]
var released:=[false,false,false,false]
var bend:=0.
var course:=Vector2.ZERO
var ground:Callable
var prints
var dry_land:Callable
var planted:=[false,false,false,false]
var anchors:=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])
var reins:MultiMesh
const WALK:=[.0,.5,.25,.75]
const TROT:=[.0,.5,.5,1.]
const CANTER:=[.0,.165,.49,.665]

func build(parent:Node3D,kind:int,upgrade:int):
	stag=kind==2
	tier=upgrade
	if stag:
		fur=Color("acc6cb")
		mane=Color("455477")
		cloth=Color("524884")
	mount=Node3D.new()
	mount.name="Stag" if stag else "Horse"
	parent.add_child(mount)
	if ground.is_valid():
		prints=preload("res://mounts/prints.gd").new()
		prints.setup(mount,2 if stag else 0)
	_barrel()
	_bridle()
	_leather()
	_hair()
	_limbs(false)
	_limbs(true)
	motion(0.,0.)

func _barrel():
	form.profile([Vector3(0,1.15,-.79),Vector3(0,1.09,-.66),Vector3(0,1.11,-.44),Vector3(0,1.064,0),Vector3(0,1.105,.43),Vector3(0,1.11,.7),Vector3(0,1.16,.85)],
	[.13,.284,.322,.308,.342,.292,.111],[.224,.325,.404,.365,.382,.318,.18],fur,14,.34)
	# Wool under the seat, a stitched leather roll and a raised pommel.
	form.orb(Vector3(0,1.29,0),Vector3(.357,.172,.475),cloth,12)
	form.orb(Vector3(0,1.405,0),Vector3(.275,.082,.347),HIDE)
	form.rod(Vector3(-.165,1.46,.221),Vector3(.165,1.46,.221),.068,.068,HIDE)
	form.rod(Vector3(0,1.466,-.218),Vector3(0,1.59,-.218),.07,.05,GOLD)
	for side in [-1,1]:
		var shoulder:=Vector3(.206*side,1.05,-.473)
		form.orb(shoulder,Vector3(.127,.263,.193),fur)
		form.orb(Vector3(.19*side,1.05,.516),Vector3(.173,.316,.25),fur)
		var rear:=Vector3(.342*side,1.189,.346)
		form.block(rear,Vector3(.038,.389,.405),cloth,Vector3(.14,0,0))
		form.block(rear+Vector3(0,-.165,-.024),Vector3(.055,.032,.408),GOLD,Vector3(.14,0,0))
		# Two contrasting hems and a raised lozenge on each saddlecloth.
		for z in [-.155,.155]:
			form.block(rear+Vector3(.022*side,.01,z),Vector3(.017,.326,.027),FLAX,Vector3(.14,0,0))
		var badge:=rear+Vector3(.026*side,.012,0)
		form.block(badge,Vector3(.02,.152,.152),GOLD,Vector3(PI*.25,0,0))
		form.block(badge+Vector3(.012*side,0,0),Vector3(.018,.086,.086),cloth,Vector3(PI*.25,0,0))
		# The leather runs behind the boot and turns under its heel at the iron.
		var strap:=Vector3(side*.345,1.32,.02)
		var heel:=Vector3(side*.424,.97,-.016)
		form.rod(strap,heel,.021,.021,HIDE)
		form.rod(heel,Vector3(side*.424,.956,-.088),.021,.015,HIDE)
		form.block(Vector3(side*TREAD.x,TREAD.y,TREAD.z),TREAD_SIZE,GOLD)
		if tier>0:
			form.block(rear+Vector3(.052*side,.012,0),Vector3(.155,.212,.279),HIDE,Vector3(.12,0,0))
			form.block(rear+Vector3(.07*side,.076,0),Vector3(.164,.084,.289),Color("ae663c"),Vector3(.12,0,0))
			form.rod(rear,rear+Vector3(.182*side,.034,0),.107,.046,GOLD)
		if tier>1:
			form.orb(shoulder+Vector3(.023*side,.133,-.049),Vector3(.13,.25,.238),mane)
			for k in 3:
				var stud:=shoulder+Vector3(.142*side,.21-k*.075,-.09)
				form.rod(stud,stud+Vector3(.018*side,0,0),.029,.025,GOLD)
	body=form.place(mount,"Saddle")

func _bridle():
	var muzzle:=Vector3(0,.438,-1.035)
	form.profile([Vector3(0,-.15,-.08),Vector3(0,.194,-.127),Vector3(0,.476,-.287),Vector3(0,.714,-.47)],
	[.27,.234,.163,.124],[.286,.239,.189,.155],fur)
	if stag:
		form.profile([Vector3(0,.52,-.432),Vector3(0,.294,-.321),Vector3(0,-.052,-.332)],[.124,.142,.024],[.13,.108,.054],FLAX)
	else:
		for i in 8:
			var p:=Vector3(0,.147+i*.088,.123-i*.066)
			form.rod(p+Vector3(0,0,-.071),p+Vector3(.075,.054,.067),.113,.016,mane)
	form.profile([Vector3(0,.686,-.368),Vector3(0,.682,-.55),Vector3(0,.638,-.692),Vector3(0,.51,-.885),muzzle],
	[.112,.196,.163,.114,.123],[.16,.232,.185,.126,.099],fur)
	form.orb(muzzle,Vector3(.135,.119,.133),mane)
	form.rod(Vector3(0,.531,-.86),Vector3(0,.499,-.927),.142,.139,HIDE,10)
	form.rod(Vector3(0,.514,-.892),Vector3(0,.502,-.914),.147,.145,GOLD,10)
	form.rod(Vector3(0,.855,-.64),Vector3(0,.665,-.925),.063,.028,FLAX)
	for side in [-1.,1.]:
		var eye:=Vector3(.156*side,.704,-.711)
		form.orb(eye,Vector3(.029,.04,.045),INK,7,5)
		form.orb(eye+Vector3(.021*side,.014,-.017),Vector3.ONE*.012,FLAX,6,3)
		form.orb(muzzle+Vector3(.085*side,.042,-.095),Vector3(.033,.035,.023),INK,7,4)
		var ear:=Vector3(.112*side,.829,-.496)
		var tip:=ear+Vector3((.19 if stag else .06)*side,.247,.057)
		form.rod(ear,tip,.097,.012,fur)
		form.rod(ear+Vector3(0,.015,-.062),tip+Vector3(0,-.035,-.028),.045,.004,mane,5)
		var bit:=Vector3(.123*side,.497,-.88)
		form.rod(ear,eye+Vector3(.028*side,-.057,.076),.032,.023,HIDE)
		form.rod(eye+Vector3(.028*side,-.057,.076),bit,.023,.02,HIDE)
		form.rod(bit,bit+Vector3(.045*side,0,0),.053,.052,GOLD,9)
		form.orb(eye+Vector3(.002*side,.077,.043),Vector3(.032,.017,.082),fur.darkened(.21),7,4)
		if stag:_antler(ear,side)
		if tier>1:
			form.rod(ear+Vector3(0,0,-.088),Vector3(0,.872,-.671),.031,.028,GOLD)
			form.rod(ear+Vector3(0,-.09,0),ear+Vector3(.164*side,.08,.28),.059,.008,cloth)
	neck=form.place(body,"Bridle")
	neck.position=Vector3(0,1.27,-.46)

func _leather():
	# One draw for both reins. They are attached to the bit on the moving
	# head and to the hand targets on the saddle, not carried by the neck.
	form.rod(Vector3.ZERO,Vector3.UP,.014,.014,HIDE,5)
	reins=MultiMesh.new()
	reins.transform_format=MultiMesh.TRANSFORM_3D
	reins.mesh=form.finish()
	reins.instance_count=10
	var traces:=MultiMeshInstance3D.new()
	traces.name="Reins"
	traces.multimesh=reins
	body.add_child(traces)

func rider_load()->Vector4:
	return Vector4(bend,clampf(balance-.25*brace,-1.,1.),speed,sin(TAU*phase)*weight)

func _tension(dt:float):
	# A loose rein hangs vertically even on a sidehill. The inside hand
	# takes up slack first in a bend. Both tighten when the rider checks
	# the mount. Keep both endpoints pinned while the leather settles.
	var down:=body.basis.transposed()*Vector3.DOWN
	var across:=Vector3.RIGHT.slide(down).normalized()
	for i in 2:
		var side:=1. if i else -1.
		var bit:Vector3=neck.transform*Vector3(.152*side,.497,-.88)
		var hand:=SEAT+Vector3(.15*side,.31,-.52)
		var pull:=clampf(.24*weight+.29*smoothstep(2.,7.,speed)+.59*brace+.38*side*bend,0.,1.)
		var target:=lerpf(.143,.018,pull)
		var response:=22. if target<sag[i] else 8.
		sag[i]=lerpf(sag[i],target,1.-exp(-response*dt)) if dt>0. else target
		var bow:=across*(side*(.097+.15*sag[i]))+down*sag[i]
		var at:=bit
		for j in 5:
			var t:=(j+1)*.2
			var end:=bit.lerp(hand,t)+bow*(4.*t*(1.-t))
			var axis:=Basis(Quaternion(Vector3.UP,at.direction_to(end)))
			axis.y*=at.distance_to(end)
			reins.set_instance_transform(i*5+j,Transform3D(axis,at))
			at=end

func _antler(ear:Vector3,side:float):
	var base:=ear+Vector3(0,0,-.12)
	var a:=base+Vector3(.167*side,.237,.046)
	var b:=a+Vector3(.143*side,.148,.221)
	var c:=b+Vector3(.056*side,.137,.199)
	form.rod(base,a,.059,.046,GOLD)
	form.rod(a,b,.046,.039,GOLD)
	form.rod(b,c,.04,.026,GOLD)
	form.rod(c,c+Vector3(.083*side,.201,.089),.027,.001,FLAX)
	form.rod(a,a+Vector3(.092*side,.182,-.132),.038,.002,FLAX)
	form.rod(b,b+Vector3(-.057*side,.244,-.05),.036,.001,FLAX)
	form.rod(c,c+Vector3(-.059*side,.192,-.068),.027,.001,FLAX)

func _hair():
	if stag:
		form.rod(Vector3.ZERO,Vector3(0,.126,.346),.119,.022,FLAX)
	else:
		for i in [-1.,0.,1.]:
			form.profile([Vector3.ZERO,Vector3(.045*i,-.102,.182),Vector3(.071*i,-.415,.259),Vector3(.058*i,-.8,.28+.06*i),Vector3(.031*i,-.921,.398+.05*i)],
			[.099,.098,.066,.053,.004],[.103,.138,.093,.092,.01],mane.lightened(absf(i)*.07),7)
	tail=form.place(body,"Tail")
	tail.position=Vector3(0,1.254,.724)

func _limbs(rear:bool):
	var a:=.51 if rear else .465
	var b:=.536 if rear else .482
	form.profile([Vector3(0,.092,0),Vector3(0,-.105,-.077 if rear else .029),Vector3(0,-.266,-.02),Vector3(0,-a,0)],
	[.121,.132,.093,.063],[.146,.163,.097,.077],fur,9)
	var upper:=form.finish()
	form.rod(Vector3.ZERO,Vector3.DOWN*b*.7,.066,.038,fur)
	form.rod(Vector3.DOWN*b*.7,Vector3.DOWN*b,.039,.068,FLAX)
	form.orb(Vector3.ZERO,Vector3(.072,.081,.084),fur,8,4)
	if tier>1:
		form.rod(Vector3.DOWN*b*.36,Vector3.DOWN*b*.57,.067,.063,cloth)
		for band in [.38,.55]:
			form.rod(Vector3.DOWN*b*band,Vector3.DOWN*b*(band+.045),.07,.07,GOLD)
	var shin:=form.finish()
	form.rod(Vector3(0,.027,0),Vector3(0,-.099,-.033),.065,.095,INK)
	if tier>0:form.rod(Vector3(0,.044,0),Vector3(0,.015,0),.072,.075,GOLD)
	var hoof:=form.finish()
	for side in [-1,1]:
		var hip:=Vector3(side*.19,1.026,.513 if rear else -.467)
		legs.append([hip,a,b,form.place(mount,"Thigh",upper),form.place(mount,"Shin",shin),form.place(mount,"Hoof",hoof)])

# The step length grows with speed. Transitions move the four footfalls
# continuously from a walk to diagonal pairs and then a leading foreleg.
func motion(dt:float,distance:float,grade:=Vector2.ZERO,wet:=0.,snow:=0.)->Transform3D:
	time+=dt
	if prints:prints.advance(dt)
	var facing:=Vector2(-mount.basis.z.x,-mount.basis.z.z)
	var turn:=0.
	var pace:=distance/dt if dt>0. else 0.
	if dt<=0.:
		planted.fill(false)
		released.fill(false)
		for i in 4:offsets[i]=WALK[i]
		balance=0.
		brace=0.
		bend=0.
		speed=0.
		weight=0.
	elif not course.is_zero_approx():
		turn=clampf(course.angle_to(facing)/(dt*4.5),-1.,1.)
	course=facing
	var settling:=1.-exp(-dt*10.)
	bend=lerpf(bend,turn*smoothstep(.45,4.4,pace),settling)
	balance=lerpf(balance,clampf((pace-speed)*.38,-1.,1.),settling)
	# A hard stop on a wet trail takes a longer, lower stance. The
	# controller has already integrated velocity, never alter travel here.
	var slick:=clampf(maxf(wet,.72*snow),0.,1.)
	var check_load:=smoothstep(.13,1.6,speed-pace)*(.64+.36*slick)
	var response:=17. if check_load>brace else lerpf(10.,5.6,slick)
	brace=lerpf(brace,check_load,1.-exp(-dt*response))
	speed=lerpf(speed,pace,1.-exp(-dt*13.))
	weight=move_toward(weight,smoothstep(.025,.74,pace),dt*10.)
	var trot:=smoothstep(1.55,3.45,speed)
	var gallop:=smoothstep(4.05,6.15,speed)
	var stride:=lerpf(lerpf(1.31,2.34,trot),3.95 if stag else 3.66,gallop)
	var advance:=distance/stride
	phase=fposmod(phase+advance,1.)
	var beat:=sin(TAU*phase)*weight
	var rise:=lerpf(.024*trot+.011,.073 if stag else .055,gallop)
	var pulse:=lerpf(-cos(2.*TAU*phase)*weight,beat,gallop)
	var pitch:=clampf(atan(grade.x)*.78,-.25,.25)
	var roll:=clampf(atan(grade.y)*.64,-.168,.168)
	var rest:=Vector2(pitch,roll)
	lean=lean.lerp(rest,1.-exp(-dt*11.)) if dt>0. else rest
	# Tilt around the ribcage, leaving the legs to support the weight and
	# the rider to follow the saddle. Positive acceleration raises the head.
	body.rotation.x=lean.x+.041*balance+.038*weight*cos(TAU*phase)*gallop-.048*brace
	body.rotation.z=lean.y-.112*bend+.022*beat*(1.-gallop)
	var pivot:=Vector3(0,1.08,0)
	var settle:=Vector3(.032*bend,.008*sin(time*2.7)+rise*pulse-.078*brace,.052*brace)
	body.position=pivot-body.basis*pivot+settle
	neck.rotation.x=.019*sin(time*2.07)-.058*pulse+.063*balance+.122*brace-.39*lean.x
	neck.rotation.z=-.52*lean.y+.044*bend
	neck.rotation.y=-.17*bend+.042*sin(time*1.31)*(1.-weight)
	tail.rotation.x=-.34*weight-.082*beat
	tail_phase=fposmod(tail_phase+dt*(3.+.19*speed),TAU)
	tail.rotation.y=.22*sin(tail_phase)+.4*bend
	_tension(dt)
	var transform:=mount.transform
	var local:=transform.affine_inverse()
	for i in legs.size():
		var leg=legs[i]
		var rear:=i>=2
		var offset:=lerpf(lerpf(WALK[i],TROT[i],trot),CANTER[i],gallop)
		# Never wind the leg backwards when leaving a trot. Move its
		# footfall by less than the travel this frame, even under braking.
		offsets[i]=move_toward(offsets[i],offset,minf(.56*advance,.92*dt))
		var cycle:=fposmod(phase+offsets[i],1.)
		var reach:=lerpf(.38,.43,trot)
		var stance:=2.*reach/stride
		var swing:=maxf(0.,(cycle-stance)/(1.-stance))
		var z:=cycle*stride-reach if cycle<=stance else reach*(1.-2.*smoothstep(0.,1.,swing))
		var hip:Vector3=body.transform*leg[0]
		var foot:=Vector3(hip.x,0.,leg[0].z+z*weight)
		var touch:=cycle<=stance and weight>.66 and pace>.55
		if not touch:released[i]=false
		# A sharp change of course can lift a hoof before the nominal
		# swing. Never plant it twice in the same stance. Keep the toe's
		# heading fixed with its contact point as the body turns above it.
		if touch and planted[i]:
			var fixed:Vector3=local*anchors[i]
			if absf(fixed.x-hip.x)>.19 or fixed.x*hip.x<=0. or absf(fixed.z-hip.z)>.49 or fixed.distance_to(hip)>leg[1]+leg[2]+.176:
				released[i]=true
			else:foot=fixed
		touch=touch and not released[i]
		var strike:bool=touch and not planted[i]
		var lift:=weight*sin(PI*swing)
		if touch and not strike:
			leg[5].basis=local.basis*hoof_basis[i]
		else:
			if dt>0.:
				# A planted hoof may be behind its nominal track when the
				# mount brakes or pivots. Sweep it back through the air
				# rather than snapping to the new phase on release.
				var last:Vector3=leg[5].position
				var prior:=Vector2(last.x,last.z)
				var target:=Vector2(foot.x,foot.z)
				var step:=dt*lerpf(4.,9.,gallop)
				var travel:=prior.distance_to(target)
				if travel>step:
					var point:=prior.move_toward(target,step)
					foot.x=point.x
					foot.z=point.y
					if not strike:lift=maxf(lift,.38*smoothstep(.0,.31,travel-step))
			var height:=grade.y*foot.x-grade.x*foot.z
			if ground.is_valid():
				var site:Vector3=transform*foot
				height=ground.call(Vector2(site.x,site.z))-transform.origin.y
			# Do not claim a planted hoof on the far side of a cliff.
			# Ordinary 35–45% hills must still use the true ground plane.
			if absf(height)>.54:
				touch=false
				strike=false
			var up:=Vector3(-clampf(grade.y,-.5,.5),1.,clampf(grade.x,-.5,.5)).normalized()
			var surface:=Basis(Quaternion(Vector3.UP,up))
			foot.y=.1+lift*lerpf(.125,.263 if stag else .243,gallop)+clampf(height,-.54,.54)
			if dt>0. and not strike:
				foot.y=maxf(.1+clampf(height,-.54,.54),move_toward(leg[5].position.y,foot.y,dt*5.))
			leg[5].basis=surface*Basis(Vector3.RIGHT,-.31*lift)
			if strike:
				anchors[i]=transform*foot
				hoof_basis[i]=transform.basis*surface
				if prints and (not dry_land.is_valid() or dry_land.call(Vector2(anchors[i].x,anchors[i].z))):
					var mark:=Transform3D(surface,Vector3(foot.x,height+.023,foot.z))
					prints.strike(transform*mark,speed,wet,snow)
		planted[i]=touch
		# Let the shoulder blade slide forward under the skin instead
		# of stretching the whole leg to reach a downhill foothold.
		var excess:float=hip.distance_to(foot)-leg[1]-leg[2]
		if excess>0.:hip=hip.move_toward(foot,minf(.136,excess*.85))
		var d:=hip.distance_to(foot)
		# At the far end of a stride stretch both sections equally, so
		# even the fully extended knee stays at the end of the thigh.
		var stretch:float=maxf(1.,d/(leg[1]+leg[2]))
		var upper:float=leg[1]*stretch
		var lower:float=leg[2]*stretch
		var along:float=(upper*upper-lower*lower+d*d)/(2.*d)
		var flex:=sqrt(maxf(0.,upper*upper-along*along))
		var dir:=hip.direction_to(foot)
		var knee:=hip+dir*along+Vector3(0,-dir.z,dir.y).normalized()*flex*(-1. if rear else 1.)
		var size:=Vector3(1.,stretch,1.)
		leg[3].transform=Transform3D(Basis(Quaternion(Vector3.DOWN,hip.direction_to(knee))).scaled_local(size),hip)
		leg[4].transform=Transform3D(Basis(Quaternion(Vector3.DOWN,knee.direction_to(foot))).scaled_local(size),knee)
		leg[5].position=foot
	return body.transform.translated_local(SEAT)

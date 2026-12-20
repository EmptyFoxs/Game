extends RefCounted

# All dimensions are in world metres. Each pair of legs shares three
# meshes. The saddle and the skin follow one articulated torso.
const Form=preload("res://mounts/form.gd")
const SEAT:=Vector3(0,1.485,0)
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
var weight:=0.
var lean:=Vector2.ZERO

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
	_barrel()
	_bridle()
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
		var strap:=Vector3(side*.345,1.32,-.085)
		form.rod(strap,strap+Vector3(.104*side,-.354,0),.021,.021,HIDE)
		form.block(Vector3(side*.426,.946,-.14),Vector3(.167,.024,.125),GOLD)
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
		var strap:=Vector3(.239*side,.408,-.505)
		form.rod(bit,strap,.014,.017,HIDE)
		form.rod(strap,Vector3(.15*side,.516,-.055),.017,.02,HIDE)
		if stag:_antler(ear,side)
		if tier>1:
			form.rod(ear+Vector3(0,0,-.088),Vector3(0,.872,-.671),.031,.028,GOLD)
			form.rod(ear+Vector3(0,-.09,0),ear+Vector3(.164*side,.08,.28),.059,.008,cloth)
	neck=form.place(body,"Bridle")
	neck.position=Vector3(0,1.27,-.46)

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
	var shin:=form.finish()
	form.rod(Vector3(0,.027,0),Vector3(0,-.099,-.033),.065,.095,INK)
	if tier>0:form.rod(Vector3(0,.044,0),Vector3(0,.015,0),.072,.075,GOLD)
	var hoof:=form.finish()
	for side in [-1,1]:
		var hip:=Vector3(side*.19,1.026,.513 if rear else -.467)
		legs.append([hip,a,b,form.place(mount,"Thigh",upper),form.place(mount,"Shin",shin),form.place(mount,"Hoof",hoof)])

func motion(dt:float,distance:float,grade:=Vector2.ZERO)->Transform3D:
	time+=dt
	var stride:=3.95 if stag else 3.66
	phase=fposmod(phase+distance/stride,1.)
	weight=move_toward(weight,1. if distance>.0001 else 0.,dt*10.)
	var beat:=sin(TAU*phase)*weight
	body.position.y=.008*sin(time*2.7)+.043*beat
	# Transfer the angle to the saddle and solve each leg to its own height.
	# The filtered torso never snaps at a crest or rotates the hero collider.
	var pitch:=clampf(atan(grade.x)*.58,-.174,.174)
	var roll:=clampf(atan(grade.y)*.48,-.1,.1)
	var rest:=Vector2(pitch,roll)
	lean=lean.lerp(rest,1.-exp(-dt*11.)) if dt>0. else rest
	body.rotation.x=.034*weight*cos(TAU*phase)+lean.x
	body.rotation.z=lean.y
	neck.rotation.x=.019*sin(time*2.07)-.052*beat
	tail.rotation.x=-.26*weight-.073*beat
	tail.rotation.y=.27*sin(time*3.1)
	for i in legs.size():
		var leg=legs[i]
		var rear:=i>=2
		var cycle:=fposmod(phase+[.0,.165,.49,.665][i],1.)
		var stance:=.74/stride
		var swing:=maxf(0.,(cycle-stance)/(1.-stance))
		# World-locked hooves during stance. During flight the hoof arcs
		# forward. Solve the knee (hind hock bends the opposite way).
		var z:=cycle*stride-.37 if cycle<=stance else .37-.74*smoothstep(0.,1.,swing)
		var hip:Vector3=body.transform*leg[0]
		var foot:=Vector3(hip.x,.1+weight*sin(PI*swing)*.20,leg[0].z+z*weight)
		foot.y+=clampf(grade.y*foot.x-grade.x*foot.z,-.236,.236)
		var d:=hip.distance_to(foot)
		var along:float=(leg[1]*leg[1]-leg[2]*leg[2]+d*d)/(2.*d)
		var bend:=sqrt(maxf(0.,leg[1]*leg[1]-along*along))
		var dir:=hip.direction_to(foot)
		var knee:=hip+dir*along+Vector3(0,-dir.z,dir.y)*bend*(-1. if rear else 1.)
		leg[3].transform=Transform3D(Basis(Quaternion(Vector3.DOWN,hip.direction_to(knee))),hip)
		leg[4].transform=Transform3D(Basis(Quaternion(Vector3.DOWN,knee.direction_to(foot))),knee)
		if d>leg[1]+leg[2]:
			var scale_y:float=d/(leg[1]+leg[2])
			leg[3].scale.y=scale_y
			leg[4].scale.y=scale_y
		leg[5].position=foot
		leg[5].rotation.x=-.22*weight*sin(PI*swing)
	return body.transform.translated_local(SEAT)

extends Node3D

# Reuse the bestiary's muzzle. Each paw has its own stance and flight phase.
# The leg joints are solved from the moving shoulder down to the toe contact.
const Brush=preload("res://portraits/fauna.gd")
const COAT=Color("ac432e")
const STEEL=Color("849eb7")
const AMBER=Color("fabb59")
const DARK=Color("653227")
var _kind:="bear"
var body:=Node3D.new()
var head:MeshInstance3D
var legs:=[]
var phase:=0.
var weight:=0.
var clock:=0.
var previous:=Vector3.ZERO

func outfit(grade:int,shadow:Mesh):
	name="Gumungus"
	add_child(body)
	# The bestiary model looks down +Z, the combat rigs down -Z.
	body.rotation.y=PI
	var brush=Brush.new()
	brush.coat=COAT
	brush.trim=STEEL
	brush.accent=AMBER
	brush.bear=true
	brush.armed=grade>=1
	brush._muzzle(self)
	brush.profile([Vector3(0,.79,-.91),Vector3(0,.81,-.63),Vector3(0,.84,-.14),Vector3(0,.97,.33),Vector3(0,1.,.66),Vector3(0,1.06,.88)],
		[.115,.398,.414,.477,.43,.253],[.17,.394,.374,.49,.458,.26],COAT,11)
	brush.pearl(Vector3(0,.87,-.92),.103,COAT)
	for side in [-1.,1.]:
		for j in 4:
			var v:=Vector3(side*(.34+j*.02),1.19-j*.093,.49)
			brush.point(v,v+Vector3(.057*side,-.19,-.12),.114,COAT.darkened(.14))
		var join:=Vector3(.378*side,1.14,.42)
		brush.rod(join,Vector3(.321*side,.67,.674),.066,.061,DARK)
		brush.rod(join,Vector3(0,1.315,-.24),.062,.062,DARK)
		if grade>=2:
			brush.orb(join,Vector3(.193,.242,.321),STEEL,9,4)
			for j in 3:
				var tip:=join+Vector3(.164*side,.104-j*.087,.14)
				brush.point(tip,tip+Vector3(.118*side,.06,.13),.042,AMBER)
	if grade>=2:
		for j in 3:brush.orb(Vector3(0,1.369-.058*j,.165-.18*j),Vector3(.386,.12,.148),STEEL,10,4)
	brush.disc(Vector3(0,.807,.817),.107,.073,AMBER)
	brush.gem(Vector3(0,.804,.866),.055,.087,Color("67ffe7"))
	brush.settle(body,"Mantle")
	for i in 4:
		var front:=i<2
		var side:=1. if i%2==0 else -1.
		var hip:=Vector3(.266*side,.935 if front else .834,.482 if front else -.494)
		brush.profile([Vector3.UP*.125,Vector3.ZERO,Vector3.DOWN*.21,Vector3.DOWN*.44],
			[.124,.218,.199,.132],[.164,.259,.227,.137],COAT,8)
		var upper=brush.settle(body,"Upper%d"%i,hip)
		brush.rod(Vector3.ZERO,Vector3.DOWN*.432,.151,.113,STEEL if grade>=3 else COAT,8)
		if grade>=3:
			for y in [.07,.324]:brush.rod(Vector3.DOWN*y,Vector3.DOWN*(y+.035),.155,.156,AMBER,8)
		var lower=brush.settle(body,"Lower%d"%i)
		brush.orb(Vector3(0,.0,.069),Vector3(.154,.10,.193),DARK,8,4)
		for j in [-1.,0.,1.]:
			var p:=Vector3(.093*j,-.012,.188)
			brush.orb(p,Vector3(.063,.074,.091),COAT,7,4)
			brush.point(p,p+Vector3(0,-.068,.193 if grade>=3 else .127),.036,STEEL if grade>=3 else brush.IVORY)
		var foot=brush.settle(body,"Foot%d"%i)
		legs.append([upper,lower,foot,hip])
	var contact:=MeshInstance3D.new()
	contact.name="Contact"
	contact.mesh=shadow
	contact.scale=Vector3(1.22,1.,1.75)
	contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.position.y=.052
	add_child(contact)
	previous=position
	pose(0.,"idle",0.)

func pose(dt:float,stance:String,t:float):
	clock+=dt
	var step:=minf(position.distance_to(previous),dt*8.)
	previous=position
	weight=move_toward(weight,1. if step>.001 else 0.,dt*11.)
	phase=fposmod(phase+step/1.31,1.)
	var lash:=sin(PI*clampf((t-.32)/.66,0.,1.)) if stance=="attack" else 0.
	var sniff:=.37+.033*sin(clock*13.) if stance=="sniff" else 0.
	var duck:=.15 if stance=="block" else .0
	body.position.y=.016*sin(clock*2.67)-.036*cos(phase*TAU*2.)*weight+.103*lash-duck
	body.position.z=-.144*lash
	head.rotation.x=sniff-.15*lash+.084*sin(2.*TAU*phase)*weight
	head.rotation.y=.109*sin(2.1*clock)*(1.-weight)
	head.position.y=1.119-.88*sniff-.15*lash
	for i in 4:
		var leg:Array=legs[i]
		var hip:Vector3=leg[3]
		var ph:=fposmod(phase+([0.,.5,.55,.05][i] as float),1.)
		var swing:=clampf((ph-.5)*2.,0.,1.)
		var travel:=.328-1.31*ph if ph<.5 else lerpf(-.327,.328,smoothstep(0.,1.,swing))
		var paw:=Vector3(hip.x,.109-body.position.y+.196*weight*sin(swing*PI),hip.z+weight*travel+body.position.z)
		if i==0:paw+=Vector3(.032,.758,.806)*lash
		# Equal bone lengths put the bend on the perpendicular bisector.
		var axis:=paw-hip
		var bow:=sqrt(maxf(.0,.45*.45-axis.length_squared()*.25))
		var knee:=hip.lerp(paw,.5)+axis.cross(Vector3.RIGHT).normalized()*(bow if i>=2 else -bow)
		leg[0].rotation.x=atan2(hip.z-knee.z,hip.y-knee.y)
		leg[1].position=knee
		leg[1].rotation.x=atan2(knee.z-paw.z,knee.y-paw.y)
		leg[2].position=paw

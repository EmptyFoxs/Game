extends RefCounted

# A planked dinghy, a striped coastal cutter and a deep-keel dragon ship.
# Vessel and rider share the same local waterline transform.
const Form=preload("res://mounts/form.gd")
const GOLD=Color("f7c362")
const LEATHER=Color("522719")
const BRASS=Color("ab6737")
const LINEN=Color("ffecca")
const FLEET=[Color("155967"),Color("204b96"),Color("176950")]
const BEAM=[.635,.82,.933]
const LENGTH=[1.86,2.38,2.83]
const BANK=[.106,.088,.069]
const SEAT=Vector3(0,.53,.27)
var boat:Node3D
var helm:MeshInstance3D
var sweeps:=[]
var flags:=[]
var hull:=0
var rank:=0
var time:=0.
var sweep:=0.
var force:=0.
var roll:=0.
var steering:=0.
var heel:=0.
var course:=Vector2.ZERO
var form=Form.new()

func _at(s:float,side:float,e:float)->Vector3:
	var h:float=BEAM[hull]
	var len:float=LENGTH[hull]
	var bow:=smoothstep(.0,1.,absf(s))
	var half:=h*(1.-pow(absf(s),2.82))*(.74+.26*e)
	return Vector3(half*side,-.17+(.60+hull*.054+bow*bow*(.35+hull*.12))*e,len*s)

func _hull():
	var tint:Color=FLEET[hull]
	var wood:=Color("8b4930") if hull<2 else Color("53302b")
	var x:float=BEAM[hull]
	var len:float=LENGTH[hull]
	for side in [-1,1]:
		for i in 18:
			var a:float=i/9.-1.
			var b:float=(i+1)/9.-1.
			for n in 6:
				var p:Vector3=_at(a,side,n/6.)
				var q:Vector3=_at(b,side,n/6.)
				var r:Vector3=_at(a,side,(n+1)/6.)
				var t:Vector3=_at(b,side,(n+1)/6.)
				var dye:=tint if n==4 else wood.lightened(.055*(n%2))
				if n==2 and rank>=1:dye=GOLD
				form.quad(p,q,t,r,dye,Vector3(side,0,0))
				if n==5:form.rod(r,t,.046,.046,GOLD,6)
			var p1:=_at(a,side,.51)
			var p2:=_at(b,side,.51)
			var axis1:=Vector3(0,p1.y,p1.z)
			var axis2:=Vector3(0,p2.y,p2.z)
			form.quad(axis1,p1,p2,axis2,Color("946445") if i%2 else Color("ad8058"),Vector3.UP)
			# Keel and bottom strakes are visible in the dry dock preview.
			form.quad(_at(a,side,0.),_at(b,side,0.),Vector3(0,-.265,b*len),Vector3(0,-.265,a*len),LEATHER,Vector3.DOWN)
		for side2 in [-1,1]:
			var p0:=Vector3(0,.17,len*side2*.95)
			var p1:=Vector3(0,.90+float(hull)*.18,len*side2*1.03)
			if side==1:
				form.rod(p0,p1,.07,.092,BRASS,8)
				form.rod(p1,p1+Vector3.UP*.13,.09,.04,GOLD)
			if hull>0:
				for i in 4:
					var f:=Vector3(side*x*.99,.40,side2*len*(.08+i*.135))
					var a:Vector3=f+Vector3.RIGHT*.026*side
					form.rod(f,a,.145,.145,LEATHER,10)
					form.rod(a,a+Vector3.RIGHT*.025*side,.135,.135,tint if i%2 else LINEN,10)
					form.rod(a,a+Vector3.RIGHT*.06*side,.065,.044,GOLD,10)
	for step in [-1.,1.]:
		form.block(Vector3(0,.39,.27+step*.09),Vector3(x*1.76,.11,.185),Color("7d4931"))
	form.block(Vector3(0,.46,.27),Vector3(.58,.095,.34),tint)
	form.block(Vector3(0,.555,-.375),Vector3(.106,.76,.116),LEATHER,Vector3(-.2,0,0))
	form.rod(Vector3(0,.855,-.41),Vector3(0,.855,-.22),.05,.05,BRASS)
	for side in [-1,1]:
		var y:=.23 if hull==0 else .30
		var p:=Vector3(side*x*.59,y,len*.51)
		form.block(p,Vector3(.30,.30,.32),Color("955933"))
		for j in [-1,1]:form.block(p+Vector3(0,0,.115*j),Vector3(.318,.32,.034),GOLD if rank>0 else LEATHER)
		if rank>0 or hull==2:
			var lamp:=_at(.63,side,1.)
			form.rod(lamp,lamp+Vector3.UP*.27,.028,.028,BRASS)
			form.rod(lamp+Vector3.UP*.27,lamp+Vector3.UP*.46,.075,.075,Color("ffe989"),6)
			form.rod(lamp+Vector3.UP*.46,lamp+Vector3.UP*.54,.117,0.,GOLD)
	if hull==2:
		var brow:=Vector3(0,1.52,-len*1.04)
		form.profile([Vector3(0,.7,-len),Vector3(0,1.25,-len*.965),brow,brow+Vector3(0,-.09,-.30)],[.09,.135,.15,.082],[.14,.155,.145,.07],GOLD,8)
		for side in [-1,1]:
			form.rod(brow+Vector3(side*.07,.04,.06),brow+Vector3(side*.185,.265,.255),.068,.008,BRASS)
			form.orb(brow+Vector3(side*.137,.025,-.04),Vector3(.036,.052,.045),tint,6,4)
			for i in 4:
				form.rod(brow+Vector3(0,-.055*i,.09),brow+Vector3(0,.08-.081*i,.24+i*.04),.073,0.,GOLD)
	if hull>0:
		# Foremast stands clear of the wheel and seats. Its two panels are
		# reefed on the starboard side so the player remains visible.
		var mast:=Vector3(0,.24,-len*.55)
		var up:=mast+Vector3(0,2.2+hull*.20,0)
		form.rod(mast,up,.063,.039,LEATHER)
		form.rod(up,up+Vector3.UP*.12,.063,.011,GOLD)
		form.rod(up-Vector3.UP*.38,Vector3(0,.86,-len),.012,.012,LINEN,4)
		form.rod(up-Vector3.UP*.42,Vector3(0,.83,len),.012,.012,LINEN,4)
		for s in [-1,1]:
			form.rod(up-Vector3.UP*.25,_at(-.25,s,1.),.012,.012,LINEN,4)
		var top:=up-Vector3.UP*.38
		var spar:=Vector3(.70+.08*hull,0,-.31)
		form.rod(top-spar*1.09,top+spar*1.09,.034,.034,BRASS)
		for j in 7:
			var a:float=j/3.5-1.
			var b:float=(j+1)/3.5-1.
			var tint2:Color=tint if j%2==0 else LINEN
			for i in 7:
				var s1:=float(i)/7.
				var s2:=float(i+1)/7.
				var p:=top+Vector3(0,-s1*(1.12+hull*.16),-.29*sin(s1*PI))
				var q:=top+Vector3(0,-s2*(1.12+hull*.16),-.29*sin(s2*PI))
				form.quad(p+spar*a*(1.+s1*.20),q+spar*a*(1.+s2*.20),q+spar*b*(1.+s2*.20),p+spar*b*(1.+s1*.20),tint2,Vector3.FORWARD)
		flags.append(up)
	if rank>=2:
		for side in [-1,1]:
			var o:=Vector3(side*.07,.78,-len)
			for n in 4:form.rod(o+Vector3.UP*.08*n,o+Vector3(side*(.24+n*.08),.46+n*.055,.32),.053,.009,GOLD,5)

func _wheel():
	for n in 12:
		var a:=TAU*n/12
		var b:=TAU*(n+1)/12
		var p:=Vector3(cos(a),sin(a),0)
		var q:=Vector3(cos(b),sin(b),0)
		form.rod(p*.21,q*.21,.014,.014,GOLD,5)
		if n%2==0:form.rod(Vector3.ZERO,p*.25,.014,.012,BRASS,5)
	form.rod(Vector3.FORWARD*.02,Vector3.BACK*.034,.055,.048,GOLD,7)

func build(parent:Node3D,kind:int,tier:int):
	boat=Node3D.new()
	boat.name="Vessel"
	parent.add_child(boat)
	hull=kind
	rank=tier
	sweeps.clear()
	flags.clear()
	_hull()
	form.place(boat,"Planking")
	_wheel()
	helm=form.place(boat,"Wheel")
	helm.position=Vector3(0,.855,-.23)
	if hull>0:
		var p:Vector3=flags[0]
		form.tri(Vector3.ZERO,Vector3(0,-.22,0),Vector3(.13,-.11,.56),GOLD)
		var f:MeshInstance3D=form.place(boat,"Pennant")
		f.position=p
		flags=[f]
	for side in [-1,1]:
		var left:=Vector3(side,0.,0.)
		form.rod(left*-.29,left*.84,.026,.031,Color("b77b46"))
		form.block(left*.98,Vector3(.42,.046,.136),FLEET[hull])
		form.block(left*1.158,Vector3(.065,.049,.142),GOLD)
		var blade:MeshInstance3D=form.place(boat,"Oar")
		blade.position=Vector3(side*BEAM[hull],.435+hull*.055,-.26)
		sweeps.append(blade)

func dock():
	course=Vector2.ZERO
	steering=0.
	heel=0.
	force=0.

func motion(dt:float,running:bool,pos:=Vector2.ZERO,forward:=Vector2.UP)->Transform3D:
	time+=dt
	force=move_toward(force,1. if running else 0.,dt*3.)
	sweep+=dt*4.82*force
	var helm_input:=0.
	if dt<=0. or course.is_zero_approx():
		steering=0.
		heel=0.
	elif running:
		# Read the actual heading rather than the stick, so route following
		# and blocked turns get the same physical response as manual input.
		helm_input=clampf(-course.angle_to(forward)/(dt*2.55),-1.,1.)
	course=forward
	steering=lerpf(steering,helm_input,1.-exp(-dt*11.))
	var bank:float=BANK[hull]
	heel=lerpf(heel,-steering*bank*force,1.-exp(-dt*6.7))
	# Two crossing swells are anchored in sea coordinates. Long hulls are less
	# sensitive to chop. Their translation stays entirely in the navigation code.
	var swell:=Vector2(.57,.82)
	var across:=swell.orthogonal()
	var wave:=time*1.83+pos.dot(swell)*.45
	var chop:=time*2.7+pos.dot(across)*.71
	var response:=1.-.13*hull
	var heave:float=response*(.025*sin(wave)+.009*sin(chop))
	var slope:=swell*(.025*cos(wave))+across*(.013*cos(chop))
	var pitch:float=slope.dot(forward)*response+.011*force
	roll=slope.dot(forward.orthogonal())*response+heel
	var rocking:=Basis.from_euler(Vector3(pitch,0,roll))
	helm.rotation.z=.28*steering
	for i in sweeps.size():
		var side:=1. if i else -1.
		var pull:=1.+.27*side*steering
		sweeps[i].rotation=Vector3(.48*(1.-force),side*(1.07*(1.-force)+.65*force*pull*cos(sweep)),-side*(.035+force*(.40+.25*sin(sweep))))
	for f in flags:f.rotation.y=.28*sin(time*4.)-.13*steering
	return Transform3D(rocking,Vector3.UP*heave)

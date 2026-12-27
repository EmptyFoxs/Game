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
var deck_edge:=PackedVector3Array()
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
var trim:=0.
var way:=0.
var canvas:ShaderMaterial
const SWELL:=Vector2(.57,.82)
const CHOP:=Vector2(.82,-.57)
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
	deck_edge.clear()
	for i in 10:deck_edge.append(_at(i/9.,1,.51))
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
			# Bevel the boards into their tarred seams and pick out the
			# ends. All three bands share the existing planking surface.
			var seam:=p1.lerp(p2,.052)
			var mid:=axis1.lerp(axis2,.052)
			var plank:=Color("a66c42") if i%2 else Color("b67d53")
			form.quad(axis1,p1,seam,mid,Color("593a2b"),Vector3.UP)
			var end1:=seam.lerp(mid,.24)
			var end2:=p2.lerp(axis2,.24)
			form.quad(mid,end1,end2,axis2,plank,Vector3.UP)
			form.quad(end1,seam,p2,end2,plank.darkened(.17),Vector3.UP)
			if i%2==0 and i>1 and i<17:
				var head:=p1.lerp(axis1,.18)
				form.rod(head,head+Vector3.UP*.024,.022,.018,BRASS,5)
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
					for j in [-1,1]:
						var boss:=a+Vector3(side*.024,.092*j,0)
						form.rod(boss,boss+Vector3.RIGHT*.022*side,.018,.014,GOLD,5)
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
		var sail:=Form.new()
		var drop:=1.12+hull*.16
		# Cut the canvas into stripe panels with a contrasting woven hem.
		for j in 9:
			var a:float=j/4.5-1.
			var b:float=(j+1)/4.5-1.
			var tint2:Color=tint if j%2==0 else LINEN
			for i in 12:
				var s1:=i/12.
				var s2:=(i+1)/12.
				var p:=top+Vector3(0,-s1*drop,-.17*sin(s1*PI))
				var q:=top+Vector3(0,-s2*drop,-.17*sin(s2*PI))
				var dye:=GOLD if i==11 or i==0 else tint2
				sail.quad(p+spar*a*(1.+s1*.20),q+spar*a*(1.+s2*.20),q+spar*b*(1.+s2*.20),p+spar*b*(1.+s1*.20),dye,Vector3.FORWARD)
		var fabric:=sail.place(boat,"Canvas")
		canvas=ShaderMaterial.new()
		canvas.shader=preload("res://mounts/canvas.gdshader")
		canvas.set_shader_parameter("yard",top.y)
		canvas.set_shader_parameter("drop",drop)
		fabric.material_override=canvas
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
		form.tri(Vector3.ZERO,Vector3(0,-.22,0),Vector3(.13,-.11,.69),GOLD)
		form.tri(Vector3(.016,-.022,.005),Vector3(.018,-.198,.005),Vector3(.115,-.11,.53),FLEET[hull])
		var f:MeshInstance3D=form.place(boat,"Pennant")
		f.position=p
		flags=[f]
	for side in [-1,1]:
		var left:=Vector3(side,0.,0.)
		form.rod(left*-.29,left*.84,.026,.031,Color("b77b46"))
		form.rod(left*-.31,left*-.14,.033,.029,LEATHER)
		form.rod(left*-.06,left*.06,.038,.038,BRASS)
		# A tapered shoulder and brass shoe replace the rectangular blade.
		form.profile([left*.76,left*.88,left*1.10,left*1.15],[.026,.026,.022,.022],[.029,.068,.087,.083],FLEET[hull],8)
		form.profile([left*1.15,left*1.178,left*1.19],[.023,.022,.016],[.084,.077,.052],GOLD,8)
		var blade:MeshInstance3D=form.place(boat,"Oar")
		blade.position=Vector3(side*BEAM[hull],.435+hull*.055,-.26)
		sweeps.append(blade)

func dock():
	course=Vector2.ZERO
	steering=0.
	heel=0.
	force=0.
	way=0.
	trim=0.

# Two travelling wave trains and the short wind chop riding on top. Sample
# both ends of each axis so a short crest lifts one side of a dinghy while
# a long keel spans the same wave. The sea clock continues between trips.
func _level(at:Vector2,storm:float)->float:
	var a:=at.dot(SWELL)
	var b:=at.dot(CHOP)
	var swell:=.058*sin(a*.52+1.83*time)
	var ripple:=.021*sin(b*1.12-2.71*time+.32*sin(a*.2))
	var crest:=.011*sin(a*1.37-b*.66+3.63*time)
	return swell*(1.+.34*storm)+(ripple+crest)*(.72+.91*storm)

func motion(dt:float,running:bool,pos:=Vector2.ZERO,forward:=Vector2.UP,storm:=0.,clock:=-1.,speed:=-1.)->Transform3D:
	time=clock if clock>=0. else time+dt
	var pace:=maxf(0.,speed) if speed>=0. else (7.2 if running else 0.)
	var power:=smoothstep(.25,5.5,pace)
	force=move_toward(force,power,dt*(3.7 if force<power else 5.4))
	var accel:=clampf((pace-way)*.3,-1.,1.)
	way=lerpf(way,pace,1.-exp(-dt*8.))
	trim=lerpf(trim,accel,1.-exp(-dt*7.))
	sweep=fposmod(sweep+dt*(2.9+.25*way)*force,TAU)
	var helm_input:=0.
	if dt<=0. or course.is_zero_approx():
		steering=0.
		heel=0.
		trim=0.
	elif running:
		helm_input=clampf(-course.angle_to(forward)/(dt*2.55),-1.,1.)
	course=forward
	steering=lerpf(steering,helm_input,1.-exp(-dt*11.))
	heel=lerpf(heel,-steering*BANK[hull]*force,1.-exp(-dt*6.7))
	var reach:float=LENGTH[hull]*.8
	var width:float=BEAM[hull]*.94
	var bow:=_level(pos+forward*reach,storm)
	var stern:=_level(pos-forward*reach,storm)
	var right:=Vector2(-forward.y,forward.x)
	var starboard:=_level(pos+right*width,storm)
	var port:=_level(pos-right*width,storm)
	var heave:float=(bow+stern+starboard+port)*.25
	var pitch:=atan2(bow-stern,2.*reach)+.014*force+.029*trim
	roll=atan2(starboard-port,2.*width)*(.88-.08*hull)+heel
	helm.rotation.z=.28*steering
	for i in sweeps.size():
		var side:=1. if i else -1.
		var pull:=1.+.28*side*steering
		# The submerged blade sweeps aft, then feathers and clears the
		# surface for its return. The outside oar takes the longer stroke.
		var dip:=smoothstep(-.22,.57,sin(sweep))
		var depth:float=.16+(.46+.041*hull)*dip
		sweeps[i].rotation=Vector3(.97*(1.-dip*force),side*(1.07*(1.-force)+.69*force*pull*cos(sweep)),-side*lerpf(.035,depth,force))
	for f in flags:f.rotation.y=(.25+.17*storm)*sin(time*4.)-.19*steering
	if canvas:
		canvas.set_shader_parameter("wind",.7*force+.3*storm)
		canvas.set_shader_parameter("helm",steering)
	var tilt:=Basis.from_euler(Vector3(pitch,0,roll))
	# Deck vertices are symmetric about X and Z. Project the lowest of
	# each quartet. The seam vertices are linear interpolations. Keep a
	# small dry margin above the highest coastal shelf, even at full heel.
	var down:=Vector3(-absf(tilt.x.y),tilt.y.y,-absf(tilt.z.y))
	for edge in deck_edge:heave=maxf(heave,-.042-down.dot(edge))
	return Transform3D(tilt,Vector3.UP*heave)

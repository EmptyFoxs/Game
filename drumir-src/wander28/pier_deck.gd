extends RefCounted

# The footprint never reaches the northern launch channel. Keep the same
# piles and collision after repairs so a saved boat can always leave again.
const OFFSET=Vector3(0.,0.,4.2)
const STAGE=["Driftwood","SwallowSail","CopperDogs","Hawser"]
static var _models:={}
var _base:MeshInstance3D
var _span:MeshInstance3D
var _shirt:MeshInstance3D
var _phase:=0.
var _repair:=-1
var _quality:=-1

func _piece(w,parent:Node3D,label:String)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.name=label
	item.position=OFFSET
	item.material_override=w.places._material
	item.visibility_range_end=52.
	parent.add_child(item)
	return item

func build(w,parent:Node3D,solid:Array,quality:int,repair:int):
	for node in [_base,_span,_shirt]:
		if is_instance_valid(node):node.queue_free()
	_base=_piece(w,parent,"TidePier")
	_span=_piece(w,parent,"Gangway")
	_shirt=_piece(w,parent,"FourthShirt")
	_shirt.hide()
	_repair=-1
	_quality=-1
	set_state(quality,repair)
	for i in 9:
		var p:=parent.global_position+OFFSET+Vector3(-2.83+.708*i,0.,0.)
		solid.append(Vector3(p.x,p.z,1.02))

func fourth(raised:bool):
	if is_instance_valid(_shirt):_shirt.visible=raised

func _model(kind:int,fine:bool)->Mesh:
	if not _models.has(kind):_models[kind]=Timber.new().make(kind)
	if not fine:return _models[kind]
	if not _models.has(kind+6):_models[kind+6]=Timber.new().make(kind,_models[kind])
	return _models[kind+6]

func set_state(quality:int,repair:int):
	if not is_instance_valid(_base):return
	repair=clampi(repair,0,3)
	if quality==_quality and repair==_repair:return
	if _quality!=quality:
		_base.mesh=_model(4,quality>=2)
		_shirt.mesh=_model(5,quality>=2)
	_quality=quality
	_repair=repair
	_span.mesh=_model(repair,quality>=2)
	_span.name=STAGE[repair]
	_span.position=OFFSET
	_span.rotation=Vector3.ZERO
	tick(0.)

func tick(dt:float):
	if _repair not in [0,3] or not is_instance_valid(_span):return
	_phase=fposmod(_phase+dt*1.37,TAU)
	var loose:=_repair==0
	_span.position.y=sin(_phase)*(.038 if loose else .014)
	_span.rotation.x=cos(_phase)*(.082 if loose else .021)
	_span.rotation.z=sin(_phase*2.)*(.053 if loose else .012)

class Timber extends "res://wander28/log_yard_form.gd":
	const RED=Color("c83f30")
	const TEAL=Color("166073")
	const FLAX=Color("e6bf7f")
	const WEST=-2.96
	const EAST=2.54
	const BACK=-.80

	func make(kind:int,far:Mesh=null)->ArrayMesh:
		rich=far!=null
		rng.seed=28261+kind
		match kind:
			0:_wreck()
			1,2,3:
				_span(kind)
				if kind==1:_wing()
				if kind==3:_lifelines()
			4:_pier()
			5:_garment(3)
		return with_lod(far,.047) if rich else finish()

	func _timber(at:Vector3,size:Vector3,c:Color):
		if rich:ashlar(at,size*.5,.026,c,WOOD)
		else:box(at.x,at.y,at.z,size.x,size.y,size.z,c,WOOD)

	func _cord(a:Vector3,b:Vector3,sag:float,r:float,c:=HEMP):
		var path:=PackedVector3Array()
		var radii:=PackedFloat32Array()
		var n:=10 if rich else 5
		for i in n+1:
			var t:=float(i)/n
			path.append(a.lerp(b,t)-U*4.*sag*t*(1.-t))
			radii.append(r)
		stem(path,radii,c,WOOD,6 if rich else 4)

	func _pier():
		for s:float in S:
			for d:float in S:
				_timber(Vector3(2.106*s,.163,.714*d),Vector3(2.59,.193,.158),BEAM)
				_beam(Vector3(2.90*s,-.36,.724*d),Vector3(1.90*s,.18,.724*d),.073,OAK)
			for i in 8:
				var x:=s*(1.005+.328*i)
				var y:=.30+.014*cos(1.8*i)
				var z:=.046*sin(i*4.+s)
				_timber(Vector3(x,y,z),Vector3(.304,.134,1.93+.086*sin(i*2.4)),vary(OAK))
				if rich:
					for d:float in S:band(x,d*.7,y+.067,.031,.011,IRON,METAL,6)
		# Salt lines on the old pilings, brass caps and painted draft marks.
		for x:float in [WEST,-1.07,1.07,EAST]:
			for d:float in S:
				var z:=.80*d
				var high:=1.21 if absf(x)<2. else .88
				band(x,z,-.67,.148,1.,Color("34534b"),WOOD,9)
				band(x,z,.31,.136,high-.31,BEAM,WOOD,9)
				band(x,z,high-.202,.148,.116,TEAL,METAL,9)
				band(x,z,high-.066,.146,.078,COPPER,METAL,9)
				if rich:
					for j in 3:band(x,z,.507+.043*j,.152,.029,HEMP,WOOD,8)
		# The foot of the ramp meets the sand above the tide line.
		for i in 3:
			_timber(Vector3(3.354+.185*i,.243-.103*i,0.),Vector3(.21,.13,1.62-.113*i),BEAM)
		for x:float in [WEST,EAST]:
			var h:=5.16 if x==WEST else 4.63
			_beam(Vector3(x,.52,BACK),Vector3(x,h,BACK),.118,OAK)
			_beam(Vector3(x,.41,.27),Vector3(x,1.47,BACK),.068,BEAM)
			for y:float in [1.44,h-.35,h-.19]:band(x,BACK,y,.132,.084,TEAL,METAL,8)
			jewel(x,h,BACK,.155,GILT)
		var p:=_thread(0.)
		for i in 12:
			var q:=_thread((i+1)/12.)
			rod(p,q,.024,FLAX,WOOD)
			p=q
		for i in 3:_garment(i)
		# Lantern facing the water. Guard below the glass, hat shaped like
		# a little roof so its outline reads even when the sun is up.
		var arm:=Vector3(WEST,2.96,BACK)
		var hook:=arm+Vector3(-.53,0.,1.17)
		_beam(arm,hook,.069,BEAM)
		_beam(arm-U*.67,arm.lerp(hook,.74),.048,OAK)
		rod(hook,hook-U*.343,.024,IRON,METAL)
		band(hook.x,hook.z,2.03,.222,.094,TEAL,METAL,8)
		band(hook.x,hook.z,2.11,.154,.344,Color("ffae51"),LIGHT,8)
		ring(hook.x,hook.z,2.446,.278,2.665,.037,COPPER,METAL,8)
		for i in 4:
			var bar:=polar(hook.x,2.11,hook.z,.166,PI*.5*i)
			rod(bar,bar+U*.34,.021,TEAL,METAL)
		for x:float in [WEST,EAST]:
			_cord(Vector3(x,.84,.8),Vector3(signf(x)*1.07,1.13,.8),.226,.036)
		# A two-tone winding drum and rope coil at the shore end.
		var hub:=Vector3(2.11,.79,-.035)
		for s:float in S:
			_timber(hub+Z*s*.364-U*.215,Vector3(.19,.53,.115),BEAM)
			var q:=hub+Z*s*.26
			rod(q,q+Z*s*.065,.265,TEAL,METAL,10)
			rod(q+Z*s*.063,q+Z*s*.089,.264,COPPER,METAL,10,.049)
		rod(hub-Z*.55,hub+Z*.49,.052,IRON,METAL,6)
		rod(hub+Z*.481,hub+Z*.481+X*.30,.04,COPPER,METAL)
		rod(hub+Z*.467+X*.30,hub+Z*.682+X*.30,.046,BRASS,METAL,6)
		for j in 7:
			var q:=hub+Z*(j*.074-.258)
			rod(q,q+Z*.071,.18+.013*sin(j*2.7),FLAX,WOOD,8)
		if rich:
			for j in 3:
				var at:=Vector3(-2.2,.404+j*.048,.036)
				var path:=PackedVector3Array()
				var radii:=PackedFloat32Array()
				for i in 17:
					var a:=i*TAU/16.
					path.append(at+Vector3(.33*cos(a),0.,.24*sin(a)))
					radii.append(.035)
				stem(path,radii,HEMP,WOOD,5)

	func _thread(t:float)->Vector3:
		return Vector3(lerpf(WEST,EAST,t),4.88-.54*t-1.79*t*(1.-t),BACK)

	func _garment(i:int):
		var t:=.14+.238*i
		var base:=_thread(t)
		var scale_t:float=[.89,1.04,.80,.68][i]
		var tone:Color=[BLUE,RED,TEAL,COPPER][i]
		# Separate sleeve hems, pleated panel and tucked-in neck. The shader
		# carries the cloth and the stitching together in the sea breeze.
		var old:=start(base,0.,scale_t)
		for s:float in S:
			var a:=Vector3(.231*s,-.062,0.)
			var b:=Vector3(.215*s,-.312,.041)
			var c:=Vector3(.405*s,-.448,.058)
			var d:=Vector3(.533*s,-.204,.019)
			face([a,b,c,d] if s>0. else [a,d,c,b],SNOW,CLOTH)
			rod(c,d,.034,tone,CLOTH)
			var peg:=(_thread(t+a.x*scale_t/(EAST-WEST))-base)/scale_t
			rod(a-U*.051,peg+U*.031,.022,HEMP,WOOD)
			if i==3 and s>0. and rich:_name_stitch(a,b,c,d)
		var n:=8 if rich else 4
		for j in n:
			var points:=[]
			for k in [j,j+1]:
				var u:float=float(k)*2./n-1.
				var top:=Vector3(.248*u,-.06-.086*maxf(0.,1.-absf(u)*2.),.015)
				var hem:=Vector3(.301*u+.068,-.91+.038*sin(u*4.),.132+.063*cos(u*7.))
				points.append([top,top.lerp(hem,.914),hem])
			for k in 2:
				var left:Array=points[0]
				var right:Array=points[1]
				face([left[k],left[k+1],right[k+1],right[k]],SNOW if k==0 else tone,CLOTH)
			if j>=n/4 and j<3*n/4:rod(points[0][0],points[1][0],.017,tone,CLOTH)
		frame=old

	# ЛЁНЬКА, sewn along the right sleeve of the little shirt.
	func _name_stitch(a:Vector3,b:Vector3,c:Vector3,d:Vector3):
		var letters:=[
			[Vector2(0,2),Vector2(.4,0),Vector2(1,0),Vector2(1,2)],
			[Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(.85,1),Vector2(0,1),Vector2(0,2),Vector2(1,2)],
			[Vector2(0,0),Vector2(0,2),Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(1,2)],
			[Vector2(0,0),Vector2(0,2),Vector2(1,2),Vector2(1,1),Vector2(0,1)],
			[Vector2(0,0),Vector2(0,2),Vector2(0,1),Vector2(1,0),Vector2(0,1),Vector2(1,2)],
			[Vector2(0,2),Vector2(.45,0),Vector2(1,2),Vector2(.71,1),Vector2(.25,1)]]
		for i in letters.size():
			var last:=Vector3.ZERO
			for p:Vector2 in letters[i]:
				var u:=.064+.146*i+p.x*.093
				var v:=.291+.143*p.y
				var dot_pos:=a.lerp(d,u).lerp(b.lerp(c,u),v)+Z*.008
				if last!=Vector3.ZERO:rod(last,dot_pos,.006,TEAL,CLOTH)
				last=dot_pos
			if i==1:
				for j in 2:
					var u:=.216+j*.077
					var dot_pos:=a.lerp(d,u).lerp(b.lerp(c,u),.207)+Z*.008
					rod(dot_pos,dot_pos+X*.005,.008,TEAL,CLOTH)

	func _wreck():
		# The broken middle section rocks at the water line independently.
		for i in 3:
			var old:=start(Vector3((i-1)*.406,.058+.029*i,.093*cos(4.*i)),.21*sin(i*2.8+1.4))
			_timber(Vector3.ZERO,Vector3(.31,.116,1.17+.26*sin(i*3.8)),vary(BEAM))
			frame=old
		_beam(Vector3(-.658,.085,-.32),Vector3(.672,.096,-.25),.087,BEAM)

	func _span(kind:int):
		var y:=.23 if kind==3 else .305
		for s:float in S:
			_beam(Vector3(-.93,y-.142,.627*s),Vector3(.93,y-.142,.627*s),.107,BEAM)
		for i in 5:
			var x:=(i-2)*.331
			_timber(Vector3(x,y,0.),Vector3(.312,.122,1.80),vary(HEMP))
		if kind!=2:return
		for x:float in [-.644,0.,.644]:
			_timber(Vector3(x,y+.073,0.),Vector3(.15,.042,1.816),TEAL)
			for s:float in S:
				var z:=s*.619
				band(x,z,y+.075,.121,.068,COPPER,METAL,8)
				if x!=.0:
					band(x,z,y+.143,.084,.026,GILT,METAL,7)
					continue
				band(x,z,y+.137,.061,.17,IRON,METAL,7)
				jewel(x,y+.31,z,.089,COPPER)
				var p:=Vector3(x,y+.29,z)
				for i in 10:
					var angle:=TAU*(i+1)/10.
					var q:=Vector3(x+.12*sin(angle),y+.41-.12*cos(angle),z)
					rod(p,q,.025,BRASS,METAL)
					p=q

	func _lifelines():
		for s:float in S:
			for i in 2:
				var p:=Vector3(1.07,1.12-i*.366,s*.80)
				_cord(p,Vector3(-p.x,p.y,p.z),.102,.057,BRASS)
			for j in 5:
				var a:=Vector3((j-2)*.419,.662+.057*absf(j-2),s*.8)
				rod(a,a+U*.365,.031,FLAX,WOOD)
			# Red and ochre bobbers distinguish this rescue line at a distance.
			for i in 5:
				var x:=(i-2)*.349
				var h:=1.12-.102*(1.-pow(x/1.07,2.))
				band(x,s*.8,h-.069,.092,.145,RED if i%2==0 else IVORY,CLOTH,7)

	func _cloth(t:float,v:float)->Vector3:
		var x:=lerpf(-2.91,1.68,t)+.29*v
		var h:=lerpf(3.36,3.01,t)-v*(2.17-.39*t-.56*sin(t*PI))
		var z:=-.79+.498*sin(t*PI)*sin(v*PI)+.043*sin(t*TAU*3.)*v
		return Vector3(x,h,z)

	func _wing():
		var p:=_cloth(0.,0.)
		var q:=_cloth(1.,0.)
		_beam(p-X*.17,q+X*.16,.079,OAK)
		_cord(q,_thread(.97),.048,.023)
		_cord(_cloth(0.,1.),Vector3(WEST,.71,BACK),.072,.027)
		_cord(_cloth(1.,1.),Vector3(EAST,.83,BACK),.054,.031)
		var n:=24 if rich else 12
		var rows:=[0.,.077,.154,.29,.43,.56,.722,.86,.928,1.]
		for i in n:
			var a:=float(i)/n
			var b:=float(i+1)/n
			for j in rows.size()-1:
				var u:float=rows[j]
				var v:float=rows[j+1]
				var c:=TEAL if j in [0,8] else (IVORY if j in [1,7] else BLUE)
				face([_cloth(a,u),_cloth(a,v),_cloth(b,v),_cloth(b,u)],c,CLOTH)
			if i%(n/6)==0:
				rod(_cloth(a,0.),_cloth(a,0.)+U*.104,.021,FLAX,CLOTH)
				rod(_cloth(a,1.),_cloth(a,1.)-U*.157,.02,FLAX,CLOTH,4,.009)
		# Two swept wings. The emblem follows the billow on both sides.
		for side:float in S:
			for back:float in S:
				var knots:=[0.,.044,.096,.161,.217,.28]
				var ys:=[.58,.531,.446,.388,.393,.49]
				var widths:=[.109,.104,.083,.061,.034,0.]
				var lift:=Z*back*(.044 if rich else .076)
				for i in knots.size()-1:
					var a:float=.502+side*knots[i]
					var b:float=.502+side*knots[i+1]
					var v:=_cloth(a,ys[i]-widths[i])+lift
					var w:=_cloth(a,ys[i]+widths[i])+lift
					var u:=_cloth(b,ys[i+1]+widths[i+1])+lift
					var z:=_cloth(b,ys[i+1]-widths[i+1])+lift
					if i==knots.size()-2:face([v,w,u] if side>0. else [v,u,w],SNOW,CLOTH)
					else:face([v,w,u,z] if side>0. else [v,z,u,w],SNOW,CLOTH)

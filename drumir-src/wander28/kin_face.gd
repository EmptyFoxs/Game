extends Node3D

# Portrait space is centred between the eyes. All four expressions share the
# same opaque surface and are driven independently for mother and daughter.
const Finish=preload("res://wander28/kin_face.gdshader")
const Atelier=preload("res://sculpt24/atelier.gd")
static var portraits:={}
var _material:ShaderMaterial
var _head:MeshInstance3D
var _state:=Vector4.ZERO

func build(mother:bool,fine:bool):
	var key:=int(mother)*2+int(fine)
	if not portraits.has(key):
		portraits[key]=Carver.new().portrait(mother,fine)
	if not _head:
		_head=MeshInstance3D.new()
		_head.name="Portrait"
		_material=ShaderMaterial.new()
		_material.shader=Finish
		_head.material_override=_material
		add_child(_head)
	_head.mesh=portraits[key]
	_material.set_shader_parameter("mother",mother)
	_material.set_shader_parameter("fine",fine)

func pose(blink:float,mouth:float,glance:float,joy:float):
	var state:=Vector4(clampf(blink,0.,1.),clampf(mouth,0.,1.),clampf(glance,-1.,1.),clampf(joy,0.,1.))
	if not _material or _state.is_equal_approx(state):return
	_state=state
	_material.set_shader_parameter("gesture",state)

class Carver extends Atelier:
	const LASH=6
	const BROW=7
	const LIP=8
	const LID=9
	var elder:bool
	var skin_tone:Color
	var hair_tone:Color
	var edge:Color
	var cue:=0.
	# Chin, mandible, cheekbone, temples and the base of the scalp.
	# Each slice gives height, half width, front and back in millimetres.
	const SKULL=[
		Vector4(-155,3,71,65),Vector4(-152,24,88,40),Vector4(-143,44,99,2),
		Vector4(-131,60,104,-33),Vector4(-115,74,105,-60),Vector4(-103,82,106,-81),
		Vector4(-86,93,109,-94),Vector4(-69,102,111,-107),Vector4(-57,106.7,112,-117),Vector4(-53,108,112.4,-120),Vector4(-50,109,112.7,-122),
		Vector4(-47,110,113,-124),Vector4(-43,111.32,113.42,-126),Vector4(-38,113,114,-129),Vector4(-31,115,113,-132),
		Vector4(-21,117,111,-138),Vector4(-12,117,110,-141),Vector4(0,116,109,-142),
		Vector4(12,115,111,-143),Vector4(25,116,113,-144),Vector4(39,117,114,-144),
		Vector4(56,116,111,-141),Vector4(74,111,106,-135),Vector4(95,102,96,-126),
		Vector4(116,88,80,-111),Vector4(135,64,56,-84),Vector4(147,34,27,-50),Vector4(151,2,-6,-11)]

	func _v(p:Vector3,n:Vector3,col:Color,slot:int,uv:Vector2):
		pos.append(p*.001)
		normal.append(n)
		colors.append(col)
		finish.append(uv)
		aux.append(Vector2(slot,cue))

	func portrait(mother:bool,detailed:bool)->ArrayMesh:
		fine=detailed
		elder=mother
		skin_tone=Color("c98e6b") if elder else Color("e2a582")
		hair_tone=Color("9c9186") if elder else Color("713720")
		edge=Color("533735") if elder else Color("48231e")
		_shape()
		for side:float in S:
			_eye(side)
			_ear(side)
		_lips()
		_hair()
		if elder:_kerchief()
		else:_plaits()
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=pos
		arrays[Mesh.ARRAY_NORMAL]=normal
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_TEX_UV]=finish
		arrays[Mesh.ARRAY_TEX_UV2]=aux
		arrays[Mesh.ARRAY_INDEX]=index
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		return mesh

	func _bell(x:float,width:float)->float:
		return exp(-x*x/(width*width))

	func _shape():
		var n:=60 if fine else 40
		for k in SKULL.size():
			var row:Vector4=SKULL[k]
			var y:=row.x
			var near:=_bell(y+77.,55.)
			var width:=row.y*(1.+(.090 if elder else -.039)*near)
			for j in n+1:
				var theta:=TAU*j/n
				theta-=.53*sin(theta)
				var x:=sin(theta)*width
				var d:=absf(x)
				var f:=cos(theta)
				var z:=lerpf(row.w,row.z,.5+.5*f)
				var color:=skin_tone
				if f>0.:
					var eye:=_bell(d-46.,33.)*_bell(y,20.)
					var cheek:=_bell(d-68.,31.)*_bell(y+34.,31.)
					var wing:=_bell(d-31.+(y+66.)*.39,7.)*_bell(y+72.,23.)
					z+=(cheek*(9. if elder else 12.)-eye*9.+_bell(d-47.,51.)*_bell(y-24.,14.)*7.)*f
					z+=f*(5.*_bell(y+91.,22.)*_bell(d,42.)-3.*wing)
					# Model the bridge in the face itself, avoiding a seam
					# between the brow and the root of the nose.
					var h:=y+(4. if elder else .0)
					var nose:=smoothstep(-55.,-40.,h)*(12.*_bell(h+40.,11.)+19.*_bell(h+29.,35.)+4.*_bell(h+3.,32.))
					z+=nose*_bell(d,13.+3.5*_bell(h+41.,12.))+10.*_bell(d-14.,8.)*_bell(h+46.,7.5)
					color=skin_tone.lerp(Color("bd5a48"),cheek*.45)
					color=color.darkened(.26*eye+(.15 if elder else .04)*wing)
				color=color.darkened(.17*(1.-smoothstep(-153.,-118.,y))+.12*smoothstep(52.,94.,y))
				_v(Vector3(x,y,z),Vector3.ZERO,color,SKIN,Vector2(float(j)/n,float(k)/(SKULL.size()-1)))
			if k:stitch(n+1)
		for k in SKULL.size():
			var base:=k*(n+1)
			for j in n+1:
				var across:=pos[base+(j+1)%n]-pos[base+(j+n-1)%n]
				var up:=pos[mini(k+1,SKULL.size()-1)*(n+1)+j]-pos[maxi(k-1,0)*(n+1)+j]
				normal[base+j]=across.cross(up).normalized()
		# Nostrils and flecks.
		var drop:=4. if elder else 0.
		for side:float in S:
			oval(Vector3(side*14,-47-drop,116),Vector3(8,6,9),skin_tone.darkened(.045),SKIN,10)
			oval(Vector3(side*11,-50-drop,124),Vector3(4.6,2.2,3.),Color("6a382c"),SKIN,9,side*.19)
			if fine and not elder:
				for j in 5:
					var d:=53.+j*6.
					oval(Vector3(d*side,-30.+sin(4.*j+side)*5.,120.-.0048*d*d),Vector3.ONE*(1.7-.14*j),Color("b46b49"),SKIN,6)

	func _ear(side:float):
		var ear:=Vector3(side*113,-28,-11)
		oval(ear,Vector3(16,34,19),skin_tone,SKIN,12,side*-.20)
		oval(ear+Vector3(side*8,3,11),Vector3(9,20,8),skin_tone.darkened(.21),SKIN,10)
		var tip:=ear+Vector3(side*6,-29,7)
		oval(tip,Vector3(6,7,6),BRASS,METAL24,10)
		oval(tip-Y*10.,Vector3(5,9,5),Color("dc8752") if elder else Color("2ca9b1"),METAL24,9)

	func _eye(side:float):
		# Almond patch and both lids use the same curved eye surface. On a
		# blink the aperture closes to the lash line, even at the corners.
		var n:=14 if fine else 8
		var h:=8.4 if elder else 9.3
		var rows:=[-1.6,-1.13,-1.,-.45,0.,.52,1.,1.20,1.5,2.1]
		for k in rows.size()-1:
			for j in n+1:
				var t:=2.*float(j)/n-1.
				var x:=side*(44.+23.5*t)
				var a:=1.-t*t
				var line:=t*(.6 if elder else 2.15)
				for row in [k,k+1]:
					var r:float=rows[row]
					var y:=line+r*h*a
					var z:=108.-.00482*x*x+(1.-r*r*.32)*a*6.
					var slot:=EYE
					var shade:=Color("eed8bd")
					if k in [1,6,7]:
						slot=LASH
						shade=edge if k!=1 else skin_tone.darkened(.38)
						z+=.6
					elif k==0 or k==8:
						slot=LID
						shade=skin_tone.darkened(.115 if k==0 else .06)
					if slot==EYE:
						cue=(line-2.)*.001
					else:
						cue=(-clampf(r,-1.,1.)*h*a-2.)*.001
					_v(Vector3(x,y,z),Vector3(x*.009,r*.31,1.).normalized(),shade,slot,Vector2(t*side,r*a))
				if j:stitch(2,side<0.)
		cue=0.
		for k in 3:
			for j in n+1:
				var t:=float(j)/n
				var x:=side*lerpf(17.,81.,t)
				var y:=23.+9.*sin(t*2.89)+t*(1. if elder else 4.)
				var half:=lerpf(5.2,1.35,t*t)*(.22+.78*smoothstep(0.,.15,t))
				var z:=120.9-.00557*x*x
				for v in [k,k+1]:
					var q:=float(v)/1.5-1.
					_v(Vector3(x,y+q*half,z+2.*(1.-q*q)),Vector3(x*.009,q*.42,1.).normalized(),hair_tone.darkened(.38 if elder else .22),BROW,Vector2(t,q))
				if j:stitch(2,side<0.)
		if fine and elder:
			for k in 2:
				tube(Vector3(side*71,-4,84),Vector3(side*77,-7-7*k,82),Vector3(side*83,-9-13*k,79),1.25,.5,skin_tone.darkened(.23),SKIN,4)

	func _lips():
		var n:=22 if fine else 12
		var cols:=[skin_tone,Color("b46051"),Color("95453d"),Color("482728"),Color("572d2d"),Color("ad564c"),Color("c17b69"),skin_tone]
		for j in n+1:
			var t:=2.*j/n-1.
			var x:=t*(36. if elder else 34.)
			var a:=1.-t*t
			var line:=-87.+t*t*(.9 if elder else 1.9)
			var arch:=2.4*_bell(absf(t)-.27,.19)
			var lip:=[Vector3(-14.,-2.,-1.),Vector3(-9.,5.,-1.),Vector3(-2.,7.,-1.),
				Vector3(-.75,7.,-1.),Vector3(.9,7.,0.),Vector3(4.+arch,9.,0.),Vector3(7.+arch,5.,0.),Vector3(10.+arch,-1.,0.)]
			for k in lip.size():
				var p:Vector3=lip[k]
				cue=p.z*a*.012
				var c:Color=cols[k]
				_v(Vector3(x,line+p.x*a,113.-x*x*.005+p.y*a*.69),Vector3(x*.009,-.58+k*.16,1.).normalized(),c,LIP,Vector2(t,float(k)/7.))
			if j:stitch(lip.size(),false)
		cue=0.

	# A layered crown, cut higher at the temples than at the nape. Follow
	# the direction of the comb with the highlight along each lock.
	func _hair():
		var n:=40 if fine else 24
		for k in 10:
			var u:=float(k)/9.
			for j in n+1:
				var theta:=TAU*j/n
				var x:=sin(theta)
				var z:=cos(theta)
				var hem:=-.19+.72*z+.058*cos(theta*4.)-.10*_bell(x,.17)
				var t:=lerpf(hem,PI*.5,u)
				var wave:=3.*sin(17.*theta-2.*u)+1.2*cos(theta*9.+4.*u)
				var p:=Vector3(x*(132.+wave)*cos(t),174.*sin(t)-4.,z*(150.+wave)*cos(t)-13.)
				var shade:=hair_tone.lightened((wave+5.)*.018).darkened(.30*(1.-smoothstep(-98.,51.,p.y)))
				_v(p,Vector3(p.x,p.y*.75,p.z+15.).normalized(),shade,HAIR,Vector2(float(j)/n,u))
			if k:stitch(n+1)
		for s:float in S:
			var brow:=Vector3(0,87,103)
			for j in (5 if fine else 3):
				var a:=brow+Vector3(-3*s,j*11,3.-j*9)
				var b:=Vector3(s*(83.+5*j),97.+j*4.,122.-j*12.)
				var c:=Vector3(s*(117.-1.5*j),19.-j*10.,20.-j*6.)
				var strand:=hair_tone.lightened(.08+.054*(j%3))
				tube(a,b,c,16.,17.,strand,HAIR,10,.79)
				if fine:
					var d:=Vector3(s*3.,4.,12.)
					tube(a+d+Vector3(10*s,0,-1),b+d,c+d,1.9,.8,strand.lightened(.15),HAIR,9)
			tube(Vector3(s*95.,61.,61.),Vector3(s*124.,15.,32.),Vector3(s*116.,-35.,13.),13.,2.4,hair_tone,HAIR,9)
			if fine:
				tube(Vector3(s*113.,49.,51.),Vector3(s*135.,-4.,29.),Vector3(s*109.,-42.,22.),3.2,.4,hair_tone.lightened(.19),HAIR,10)

	func _kerchief():
		# Reverse folds around the ear and a knotted tail at the nape.
		var cloth:=Color("983c30")
		var hem:=Color("ecad59")
		var n:=48 if fine else 24
		var spans:=[.0,.024,.044,.072,.112,.155,.24,.37,.52,.67,.82,.94,1.]
		var dyes:=[cloth,hem,cloth,Color("ba5637"),Color("d88041"),hem,cloth,cloth,cloth,cloth,cloth,cloth,cloth]
		for k in spans.size():
			var u:float=spans[k]
			for j in n+1:
				var theta:=TAU*j/n
				var x:=sin(theta)
				var z:=cos(theta)
				var t:=lerpf(.76*z-.065,PI*.5,u)
				var pleat:=(sin(theta*9.-u*3.)+cos(theta*5.+u*4.))*4.+3.*sin(u*16.)
				var p:=Vector3(x*(147.+pleat)*cos(t),192.*sin(t)-4.,z*(175.+pleat)*cos(t)-19.)
				var norm:=Vector3(p.x,p.y*.75,p.z+22.).normalized()
				var shade:Color=dyes[k]
				_v(p,norm,shade.darkened(.11-.012*pleat),WEAVE,Vector2(float(j)/n,u))
			if k:stitch(n+1)
		oval(Vector3(0,-96,-138),Vector3(42,24,32),cloth,WEAVE,14)
		for s:float in S:
			tube(Vector3(0,-95,-141),Vector3(44*s,-110,-171),Vector3(51*s,-145,-156),27.,16.,cloth.darkened(.09),WEAVE,7,.48)
		# Brass and turquoise brooch.
		oval(Vector3(-60,110,106),Vector3(18,17,9),BRASS,METAL24,12)
		oval(Vector3(-60,110,113),Vector3(11,11,7),Color("307e89"),METAL24,10)

	func _plaits():
		var blue:=Color("12618b")
		var ribbon:=Color("44b3c0")
		for s:float in S:
			# Three locks pass alternately over and under the centre.
			var crown:=Vector3(s*115,-5,-56)
			var tail:=Vector3(s*133,-160,-50)
			tube(Vector3(s*63,70,-70),Vector3(s*119,32,-73),crown,37.,25.,hair_tone,HAIR,7)
			tube(crown,crown.lerp(tail,.5),tail,26.,15.,hair_tone.darkened(.16),HAIR,6)
			for i in 3:
				var n:=25 if fine else 15
				for k in n+1:
					var u:=float(k)/n
					var a:=u*TAU*1.35+i*TAU/3.
					var width:=lerpf(1.,.61,u)
					var center:=crown.lerp(tail,u)+Vector3(s*sin(a)*21.,0.,14.*sin(a*2.))*width
					var shade:=hair_tone.lightened(.06*i+.06)
					var count:=7 if fine else 5
					for j in count+1:
						var theta:=float(j)*TAU/count
						var norm:=Vector3(sin(theta),0.,cos(theta))
						_v(center+norm*(12.8*width),norm,shade,HAIR,Vector2(float(j)/count,u))
					if k:stitch(count+1,false)
			tube(tail+Y*17.,tail,tail-Y*33.,14.,7.,hair_tone,HAIR,7)
			oval(tail+Y*10.,Vector3(24,13,23),blue,WEAVE,10)
			oval(tail+Y*6.,Vector3(25,5,24),ribbon,WEAVE,10)
			tube(tail+Z*17.,tail+Vector3(s*27,-4,30),tail+Vector3(s*21,-33,31),9.,6.,blue,WEAVE,6,.45)
		# Woven indigo band and a little amber clasp.
		for k in 4:
			var radius:=132.+k*1.45
			var n:=28 if fine else 18
			for j in n+1:
				var t:=PI*j/n
				var p:=Vector3(radius*cos(t),169.*sin(t)+k*1.78,19.-7.*k)
				var norm:=Vector3(cos(t),sin(t),0.)
				_v(p,norm,ribbon if k in [0,3] else blue,WEAVE,Vector2(float(j)/n,float(k)/3.))
			if k:stitch(n+1,false)
		oval(Vector3(128,52,16),Vector3(11,16,16),BRASS,METAL24,11)
		oval(Vector3(134,52,19),Vector3(9,11,10),Color("bb5827"),METAL24,10)

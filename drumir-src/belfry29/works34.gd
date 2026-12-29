extends "res://craft24/geometry.gd"

# Geometry bound to the existing stations and blockers. The river and
# the boss arena remain empty beyond their two banks / perimeter piles.
const BRINE=Color("457e81")
const CHALK=Color("d2ceb1")
const STRAND=Color("c29f69")
const BLUE=Color("396778")
const RIPPLE=Color("80b1b3")
const ROT=Color("493b36")
const PATINA=Color("488277")
const RUST=Color("873f2c")
const SALT=Color("b9c8ba")
const MOSS=Color("507153")
var grade:=0
var sides:=0
var floor_id:=0
var low:=false
var layer:MeshInstance3D
var wheel:MeshInstance3D
var boards:MeshInstance3D
var pointer:MeshInstance3D
var plate_marks:MeshInstance3D
var hub:=Vector3.ZERO
var action:=""
var opened:=false
var progress:=1.
var origin:=0.
var target:=0.
var tune:=0.
var echo:=0.
var active_mark:=-1
var triangles:=0

func _reset():
	frame=Transform3D.IDENTITY
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()

func _piece(l,title:String)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=title
	part.material_override=l.data.focus_material
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.root.add_child(part)
	return part

func _at(pos:Vector2)->Vector3:return Vector3(pos.x,0.,pos.y)
func _prop(l,key:String)->Vector3:return _at(l.sites[key].pos)-Z*1.32

func attach(l):
	floor_id=l.level
	low=l.bell.has(l,"drain")
	if floor_id in [2,6,7]:
		action={2:"gate",6:"seal",7:"outlet"}[floor_id]
		opened=low if floor_id==2 else l.bell.has(l,"sea")
		hub=_prop(l,action)+U+Z*.212
		wheel=_piece(l,"Flywheel34")
		wheel.position=hub
		_turner()
		wheel.mesh=finish()
		_reset()
		if floor_id==2:
			boards=_piece(l,"Floodgates34")
			_floodgates(l)
			boards.mesh=finish()
			_reset()
		origin=1. if opened else .0
		target=origin
		_apply(origin)
	if floor_id==6:
		rng.seed=3469
		pointer=_piece(l,"Clapper34")
		pointer.position=_prop(l,"hymn")+U*1.516
		rod(Vector3.ZERO,-U*.951,.051,IRON,METAL,9)
		stone(-U*.962,Vector3(.132,.149,.134),BRASS,METAL,9,.029)
		pointer.mesh=finish()
		_reset()
	if floor_id==5:
		plate_marks=_piece(l,"Plate34")
		plate_marks.position=_at(l.sites.trap.pos)
		ring(0,0,.077,1.029,.077,.92,RUST,METAL,32)
		ring(0,0,.081,1.011,.081,.972,STRAND,METAL,32)
		for i in 6:
			var p:=polar(0,.082,0,.937,i*TAU/6.)
			face([p-X*.084,p+X*.084,p*.833],STRAND,STONE)
		plate_marks.mesh=finish()
		_reset()
	layer=_piece(l,"Saltwork34")
	refresh(l)

func refresh(l):
	var quality:int=l.g.detail_quality()
	var mark:=quality
	if floor_id==5:
		var safe:bool=l.marks.has("bell29/safe") or l.marks.has("bell29/sprung")
		plate_marks.visible=not safe
		if safe:mark|=4
	elif floor_id==6 and l.marks.has("bell29/tuned"):mark|=4
	elif floor_id==7 and l.marks.has("bell29/slain"):mark|=4
	if mark==active_mark:return
	active_mark=mark
	grade=quality
	l.data.focus_material.set_shader_parameter("craft24",grade)
	rich=quality==3
	sides=[4,6,9,12][grade]
	layer.visible=grade>0
	if not layer.visible:return
	_reset()
	rng.seed=34450+floor_id
	for entry in l.bell.halls.LAYOUT[floor_id]:
		var p:=Vector2(entry[0],entry[1])
		var extent:=Vector2(entry[2],entry[3])*.5
		frame=Transform3D(Basis.IDENTITY,_at(p))
		_detail(entry[4],extent,signf(p.y))
	frame=Transform3D.IDENTITY
	_stations(l)
	triangles=_idx.size()/3
	layer.mesh=finish()
	_reset()

func _apply(t:float):
	wheel.rotation.z=-t*PI*1.425-.139
	if boards:boards.position.y=-t*.681

func fraction()->float:
	return lerpf(origin,target,smoothstep(0.,1.,progress))

func wind(from:float):
	origin=from
	progress=.0
	_apply(from)

func strike(strength:float):
	echo=strength
	tune=1.69

func tick(l,dt:float):
	refresh(l)
	if wheel and progress<1.:
		progress=minf(1.,progress+dt/1.11)
		_apply(fraction())
	if pointer and tune>0.:
		tune=maxf(0.,tune-dt)
		pointer.rotation.z=sin((1.69-tune)*10.41)*echo*pow(tune/1.69,1.33)

func _turner():
	for i in 32:
		var a:=TAU*i/32.
		var b:=TAU*(i+1)/32.
		var d:=Vector3(cos(a),sin(a),0)
		var v:=d*.609
		rod(v,Vector3(cos(b),sin(b),0)*.609,.071,BRASS,METAL,7)
		if i%4==0:
			rod(Vector3.ZERO,v*1.197,.046,PATINA,METAL,6)
			jewel(v.x,v.y,.024,.074,BRONZE)
		if i==0:
			rod(v,v+Z*.206,.059,OAK,WOOD,8)
			jewel(v.x,v.y,.206,.099,CHALK)
	rod(-Z*.278,Z*.103,.16,BRONZE,METAL,12)
	jewel(0,0,.112,.111,PATINA)

func _floodgates(l):
	for entry in l.bell.halls.LAYOUT[2]:
		if entry[4]!="flow":continue
		var w:=float(entry[2])
		for j in 5:
			var p:=Vector3(entry[0],0,entry[1]+(j-2)*1.63)
			box(p.x,.622,p.z,w-.23,1.227,.182,BEAM,WOOD)
			box(p.x,1.231,p.z,w-.127,.117,.235,BRASS,METAL)
			for s:float in S:
				box(p.x+s*.612,.791,p.z,.096,.864,.221,IRON,METAL)
				jewel(p.x+s*.612,1.108,p.z+.119,.047,CHALK)

func _crust(p:Vector3,r:float,count:int):
	for j in count:
		var d:=polar(0,0,0,r*.81,TAU*j/count)
		var v:=p+d
		rod(v,v+d*.23+U*r*(.35+.313*cos(j*1.794)),r*.167,vary(SALT),STONE,5,r*.049)

func _spills(p:Vector3,w:float,h:float,slots:int):
	for j in slots:
		var q:=p+X*(w*(j+.5)/slots-w*.5)
		var width:=w/slots*.36
		var t:=q-U*h*(.574+.264*sin(j*1.848))
		face([q-X*width,t-X*width*.247,t+X*width*.154,q+X*width],BRINE if j%3 else CHALK,STONE)

func _line(p:Vector3,q:Vector3,dip:float,col:Color,r:float):
	var a:=p
	for i in 6:
		var t:=(i+1.)/6.
		var b:=p.lerp(q,t)-U*dip*sin(t*PI)
		rod(a,b,r,col,WOOD,4)
		a=b

func _kelp(p:Vector3,count:int):
	for j in count:
		var v:=p+X*(j-.5*count)*.101
		var h:=.144+.218*absf(sin(1.376*j))
		var a:=v+Vector3(.097*cos(j),h*.556,.071)
		var b:=v+Vector3(.101*sin(j),h,.143)
		face([v,a-X*.049,a+X*.044],MOSS,CLOTH)
		face([a-X*.049,b,a+X*.044],PATINA,CLOTH)

func _detail(key:String,r:Vector2,sign_in:float):
	match key:
		"vat":
			for i in 3:
				var y:=.174+.353*i
				var rad:=r.x*.92*(.793+y*.179)
				ring(0,0,y,rad+.031,y+.071,rad+.054,PATINA,METAL,sides*2)
			for j in 8:
				var p:=polar(0,1.117,0,r.x*.851,j*.7854)
				_crust(p,.226,5)
			for i in 4:
				var t:=.274+.149*i
				ring(0,0,.881,t,.881,t+.022,RIPPLE,WATER,sides*2)
			for s:float in S:
				var v:=X*s*r.x*.862+U*1.361
				rod(v,v+U*.731,.102,ROT,WOOD,sides)
				rod(v+U*.702,U*2.117,.081,OAK,WOOD,sides)
			rod(U*2.109,U*1.347,.024,STRAND,WOOD,6)
			stem([U*1.319,U*1.063,U*1.047,U*1.252],[.246,.203,.154,.198],PATINA,METAL,sides*2)
		"salt":
			for j in 4:
				var p:=Vector3((j-1.5)*.961,.393,.207)
				_crust(p,.432,8)
				rod(p-X*.437+Z*.451,p+X*.437+Z*.451,.048,STRAND,WOOD,sides)
		"roof":
			var v:=Z*(r.y-.121)
			for s:float in S:
				for j in 6:
					var t:=j/6.
					var q:=U*(1.693-.96*t)+X*s*r.x*t
					rod(q-Z*r.y,q+Z*r.y,.038,BLUE if j%2 else RIPPLE,TILE,6)
				var edge:=v+X*s*(r.x-.212)
				rod(edge,edge+U*.754,.066,BEAM,WOOD,sides)
				rod(edge+U*.7,U*1.641+v,.065,BEAM,WOOD,sides)
				_kelp(edge-X*s*.189,4)
			box(0,.539,r.y-.122,2.*r.x-.37,.052,.041,SALT,STONE)
			_spills(v+U*.533,r.x*1.788,.381,19)
			for j in 7:
				var p:=v+Vector3(1.252,.244+j*.063,.031)
				rod(p,p-X*(.062 if j%3 else .149),.012,CHALK,STONE,4)
		"flow":
			for s:float in S:
				for i in 6:
					var p:=Vector3((r.x-.141)*s,.148,(i-2.5)*1.613)
					rod(p,p+U*1.212,.071,PATINA,METAL,sides)
					band(p.x,p.z,1.191,.083,.091,CHALK,STONE,7)
				for i in 12:
					var p:=Vector3((r.x+.037)*s,.027,(i-5.5)*.697)
					var e:=X*s*(.131+(.433 if low else .149)*absf(sin(i*2.155)))
					face([p,p+Z*.489,p+Z*.611+e,p+e*.767],BLUE if low else BRINE,WATER if not low else STONE)
					if low:rod(p+e*.769,p+e+Z*.322,.014,SALT,STONE,4)
		"pipe":
			for j in 4:
				var q:=X*(j-1.5)*.94+U*.521+Z*.448
				rod(q,q+Z*.12,.054,BRONZE,METAL,sides)
				if low:rod(q+Z*.119,q+Z*.12-U*.456,.024,BRINE,WATER,5)
		"cliff":
			# Highest and darkest shelf goes at the back. Preserve the
			# fairway and avoid a blind near bank at the isometric angle.
			for j in (12 if grade==1 else 19):
				var k:=12 if grade==1 else 19
				var x:=(j+.5)*2.*r.x/k-r.x
				var p:=Vector3(x,.428,-sign_in*(r.y-.284))
				var h:=.246+.134*sin(j*1.334)
				stone(p,Vector3(.429,h+.211,.209),BLUE if j%2 else ROT,STONE,sides)
				if j%2==0:
					_kelp(p-U*.343,4)
					_crust(p+U*h,.212,5)
		"nets":
			for s:float in S:
				var q:=Vector3(s*(r.x-.217),0,-r.y*.721)
				rod(q,q+U*2.121,.072,ROT,WOOD,sides)
				rod(q+U*1.929,Vector3(s*1.36,1.814,0),.058,STRAND,WOOD,6)
			for j in 5:
				var v:=Vector3(-1.198,1.642-j*.196,-r.y*.699)
				_line(v,v+X*2.391,.175,STRAND,.019)
			for j in 8:
				var p:=Vector3((j-3.5)*.354,.523,-r.y*.706)
				rod(p,p+U*1.072,.018,PATINA,WOOD,4)
				jewel(p.x,.573,p.z,.069,BRONZE)
		"camp":
			for s:float in S:
				_line(Vector3(0,2.506,1.613),Vector3(s*1.34,1.841,1.611),.137,STRAND,.017)
				for j in 5:
					var v:=Vector3(s*(.134+j*.268),2.462-.131*j,1.63)
					face([v-X*.107,v+X*.113,v-U*.271],CHALK if j%2 else PATINA,CLOTH)
		"bars":
			for s:float in S:
				for j in 4:
					var v:=Vector3(s*.491,0,(j-1.5)*1.91)
					ashlar(v+U*.113,Vector3(.116,.117,.259),.043,ROT,STONE)
					rod(v+U*.176,Z*v.z+U*.907,.029,IRON,METAL,5)
			for j in 8:
				var v:=Vector3(.111,.291,(j-3.5)*.737)
				jewel(v.x,v.y,v.z,.064,CHALK)
		"pillar":
			for i in 8:
				var a:=i*.7854
				var q:=polar(0,.598,0,.716,a)
				var v:=polar(0,2.345,0,.551,a)
				rod(q,v,.024,PATINA,METAL,5)
			for j in 2:
				band(0,0,2.73+.118*j,.762-.118*j,.127,BRONZE if j else PATINA,METAL,sides*2)
		"shell":
			# Cast-off carapaces, distinct from the fighting creature.
			for j in 7:
				var q:=Vector3((j-3)*r.x*.231,.132,.561)
				var h:=.71+.162*cos(j*.847)
				rod(q,q+U*h+Z*.284,.088,CHALK,STONE,sides,.012)
			for s:float in S:
				var p:=X*.657*s+U*.182
				stem([p,p+Z*.351+U*.334,p+X*.28*s+Z*.387+U*.519],[.098,.139,.012],RUST,STONE,sides)
		"pool":
			for j in 4:_kelp(Vector3(r.x*.651*(1 if j%2 else -1),.112,(j-1.5)*r.y*.46),4)

func _stations(l):
	match floor_id:
		0:
			var bag:=_prop(l,"log")+Vector3(-.143,.91,.041)
			for i in 3:_line(bag-X*.299,bag+X*.299,.164+i*.054,STRAND,.024)
			for key in ["rope","hatch"]:
				var p:=_prop(l,key)
				var a:=Vector3(4.163,.021,.171)
				var b:=Vector3(p.x-.473,.022,p.z+.39)
				var n:=12 if grade>1 else 8
				for j in n:
					var q:=a.lerp(b,j/float(n))
					var t:=a.lerp(b,(j+.673)/float(n))
					rod(q,t,.036,STRAND if key=="rope" else (SALT if low else BLUE),WOOD,5)
		1:
			var v:=_prop(l,"wall")
			for j in 7:
				var p:=v+Vector3(-.638,.734+.121*j,.362)
				rod(p,p+X*.183,.018,CHALK,STONE,4)
			if l.bell.has(l,"breach"):
				for j in 5:
					var p:=v+Vector3((j-2)*.193,.075,.203+.143*sin(j*2.724))
					stone(p,Vector3(.091,.079,.128),CHALK,STONE,sides)
		2:
			for s:float in S:
				var p:=hub-X*s*.824-Z*.168-U*.936
				rod(p,p+U*1.827,.072,ROT,WOOD,sides)
				rod(p+U*1.871,hub+U*.964-Z*.158,.073,STRAND,METAL,sides)
				for j in 5:
					var v:=p+U*(.233+.287*j)+Z*.053
					rod(v,v+X*s*.113,.029,SALT,STONE,4)
		3:
			for key in ["boat","bank"]:
				var p:=_prop(l,key)
				for j in 3:band(p.x,p.z,.112+.229*j,.177,.082,CHALK if low and not j else PATINA,METAL,sides)
				_kelp(p,5)
		4:
			var p:=_prop(l,"crawl")
			for s:float in S:
				var q:=p+X*.811*s
				rod(q,q+U*2.011,.087,ROT,WOOD,sides)
				_line(q+U*1.944,p+U*2.173,.192,STRAND,.032)
				_kelp(q+Z*.309,5)
			var lift:=_prop(l,"lift")
			for i in 5:
				var v:=lift+Z*.147+U*(.583+i*.237)+X*.646
				rod(v,v+X*.128,.048,BRONZE,METAL,5)
		5:
			var p:=_prop(l,"cells")-Z*.57
			for j in 7:
				var x:=(j-3)*.496
				rod(p+X*x+U*2.196-Z*.891,p+X*x+U*2.196+Z*.941,.061,ROT,WOOD,6)
				var q:=p+X*x+U*2.144+Z*1.093
				jewel(q.x,q.y,q.z,.091,CHALK if l.bell.has(l,"hoisted") or l.bell.has(l,"rescue") else BRONZE)
			var q:=_at(l.sites.trap.pos)
			if l.bell.has(l,"safe"):
				box(q.x,.082,q.z,1.046,.033,.079,PATINA,METAL)
				for i in 7:jewel(q.x+(i-3)*.141,.127,q.z,.041,SALT)
			else:
				for s:float in S:rod(q+X*s*.738-Z*.89,q+X*s*.738+Z*.89,.034,CHALK,STONE,5)
		6:
			var b:=_prop(l,"hymn")
			for j in 3:band(b.x,b.z,.82+.117*j,.623-.079*j,.041,PATINA,METAL,sides*2)
			if l.bell.has(l,"tuned"):
				for s:float in S:
					var q:=b+X*.718*s+U*1.77
					face([q-X*.081,q+X*.095,q+X*.066-U*.731,q-X*.081-U*.694],BRINE,CLOTH)
			var relic:=_prop(l,"relic")
			for j in 7:
				var p:=relic+polar(0,.919,0,.32,j*.898)
				jewel(p.x,p.y,p.z,.054,PATINA)
		7:
			var b:=_prop(l,"skiff")
			for s:float in S:
				for j in 3:
					var p:=b+Z*s*(.283+.061*j)+U*(.162+.079*j)
					rod(p,p+X*.827*s-Z*s*.298,.045,BEAM,WOOD,5)
				_line(b+X*.753*s+U*.484,b+U*.292+Z*.399*s,.073,STRAND,.029)
			if l.bell.has(l,"slain"):
				var c:=_at(l.sites.boss.pos)
				for j in 7:
					var p:=c+polar(0,.044,0,1.224,j*.881)
					stone(p,Vector3(.141,.068,.122),RUST,STONE,6)

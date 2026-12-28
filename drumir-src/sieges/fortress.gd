extends RefCounted

# A continuous approach, gatehouse and courtyard. Only the leaves, engine,
# standard and missiles move. The rest of the fort is one indexed surface.
const GROUND=preload("res://city/district.gdshader")
const HERALDRY=preload("res://wild/places/models.gd").HERALDRY
const RELIEF=preload("res://abbey/stone/castle_brick_01_nor_gl.webp")
const TEXTURES=[
	preload("res://abbey/stone/castle_brick_01_diff.webp"),
	preload("res://abbey/stone/monastery_stone_floor_diff.webp"),
	preload("res://abbey/wild/weathered_planks_diff.webp")]
const PATRONS=[2,7,13,10,0,5,16,15,18]
const STYLES=[
	"keep","wood","bones","spire","wood","wood","spire","wood","wood","port","fire","ice",
	"keep","spire","port","fire","spire","bones","spire","bones","clock","port","port","spire",
	"wood","ice","fire","keep","keep","wood","fire","keep","wood","spire","bones","clock"]
const WIDTHS=[2.45,3.04,2.77]
const ALLY=Color("4fdecd")
const HOSTILE=Color("ed583f")
var root:Node3D
var style:String
var stone:Color
var trim_color:Color
var cloth:Color
var accent:Color
var defending:bool
var width:float
var quality:=1
var gate:Rect2
var rampart:Array[Rect2]=[]
var flag:Vector2
var engine:Vector2
var control:Vector2
var exit:Vector2
var bounds:=Rect2(-15.,-16.,30.,29.)
var material:=ShaderMaterial.new()
var panels:Array[MeshInstance3D]=[]
var bands:Array[MeshInstance3D]=[]
var banner:MeshInstance3D
var new_banner:MeshInstance3D
var machine:MeshInstance3D
var siege_tower:MeshInstance3D
var beam:MeshInstance3D
var core:MeshInstance3D
var veil:MeshInstance3D
var camp:MeshInstance3D
var shell:ArrayMesh
var explosion:ArrayMesh
var crack_time:=0.
var breach_time:=-1.
var stroke:=-1.
var recoil:=-1.

func build(holder:Node3D,area:int,defend:bool,owner:Color,enemy:Color,rank:int)->Dictionary:
	root=holder
	defending=defend
	style=STYLES[area]
	quality=rank
	var palette:Array=HERALDRY[area if area<27 else PATRONS[area-27]]
	stone=Color(palette[0])
	trim_color=Color(palette[2])
	accent=Color(palette[3])
	cloth=owner
	width=WIDTHS[(area+int(area/5.))%3]
	gate=Rect2(-width,-.63,width*2.,1.26)
	var side:=1. if area%2==0 else -1.
	flag=Vector2((area%3-1)*3.1,-10.65)
	engine=Vector2(4.5*side,-5.7 if defend else 7.7)
	control=Vector2(0,-2.14 if defend else 3.19)
	exit=Vector2(-10.8*side,-13.54 if defend else 10.77)
	material.shader=GROUND
	material.set_shader_parameter("stone",TEXTURES[0])
	material.set_shader_parameter("pores",TEXTURES[1])
	material.set_shader_parameter("plank",TEXTURES[2])
	material.set_shader_parameter("relief",RELIEF)
	var f:=Form.new()
	f.rng.seed=1219+area*719
	f.field(self,side,enemy,area)
	camp=_piece(f.finish(),Vector2.ZERO,"Крепость")
	for i in 6:
		var board:=Form.new()
		board.leaf(self,i)
		panels.append(_piece(board.finish(),Vector2(-width+(i+.5)*width/3.,0),"Створка"+str(i)))
	for i in 3:
		var band:=Form.new()
		band.bars(self,.58+i*1.16)
		bands.append(_piece(band.finish(),Vector2.ZERO,"Засов"+str(i)))
	var sash:=Form.new()
	sash.flag(.0,4.14,.0,1.58,2.37,owner)
	banner=_piece(sash.finish(),flag,"Штандарт")
	var captured:=Form.new()
	captured.flag(.0,4.14,.0,1.58,2.37,enemy)
	new_banner=_piece(captured.finish(),flag,"Вымпел")
	new_banner.hide()
	var siege:=Form.new()
	siege.ballista(defend)
	machine=_piece(siege.finish(),engine,"Баллиста")
	machine.rotation.y=atan2(-engine.x,-engine.y)
	var log_head:=Form.new()
	log_head.ram()
	beam=_piece(log_head.finish(),Vector2(1.34,2.11),"Таран")
	beam.visible=not defend
	var orb:=Form.new()
	orb.jewel(.0,.0,.0,.296,Color("ff7429"),orb.LIGHT)
	orb.band(.0,.0,-.071,.254,.142,orb.IRON,orb.METAL,7)
	shell=orb.finish()
	var marker:=Form.new()
	for i in 24:
		var a:=i*TAU/24.
		marker.rod(marker.polar(0,.098,0,1.,a),marker.polar(0,.098,0,1.,a+.187),.04,HOSTILE,marker.LIGHT)
	explosion=marker.finish()
	var source:=Form.new()
	source.jewel(0,0,0,.27,accent,source.LIGHT)
	core=_piece(source.finish(),flag,"Огонь знамени")
	core.position.y=4.49
	var ward:=Form.new()
	for i in 22:
		var v:=i*PI/22.
		var w:=(i+1)*PI/22.
		ward.rod(Vector3(width*cos(v),.32+sin(v)*3.74,.56),Vector3(width*cos(w),.32+sin(w)*3.74,.56),.031,accent,ward.LIGHT)
	veil=_piece(ward.finish(),Vector2.ZERO,"Оберег")
	var walls:Array[Rect2]=rampart.duplicate()
	walls.append(gate)
	var sites:Array[Dictionary]=[]
	for site in [["exit","Отступить",exit],["ram","Укрепить ворота" if defend else "Ударить тараном",control],
			["engine","Выстрелить",engine+Vector2(0,1.59 if defend else -1.59)],["flag","Удержать знамя" if defend else "Поднять знамя",flag]]:
		sites.append({"key":site[0],"title":site[1],"pos":site[2]})
	return {"start":Vector2(.0,-4.76 if defend else 7.17),"walls":walls,"bounds":bounds,"sites":sites,
		"title":("Оборона" if defend else "Штурм")+" · "+preload("res://wild/geo.gd").NAMES[area]}

func _piece(model:ArrayMesh,p:Vector2,label:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=label
	node.mesh=model
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	node.position=Vector3(p.x,0,p.y)
	return node
func fire(aim:Vector2):
	machine.rotation.y=atan2(aim.x-engine.x,aim.y-engine.y)
	recoil=.47

func fit_catapult():
	var form:=Form.new()
	form.catapult()
	machine.mesh=form.finish()
	machine.name="Катапульта"

func add_siege_tower():
	var form:=Form.new()
	form.assault_tower()
	siege_tower=_piece(form.finish(),Vector2(-signf(engine.x)*6.8,6.25),"Осадная башня")
func hit(fraction:float):
	crack_time=.31
	if fraction<.74:veil.hide()
	var count:=clampi(ceili(fraction*3.),0,3)
	for n in bands.size():bands[n].visible=n<count
	if fraction<=0:
		breach_time=.0
		beam.hide()
func tick(dt:float,p:Vector2,claim:float,time:float):
	material.set_shader_parameter("focus",p)
	core.rotation.y=time*1.56
	core.position.y=4.49+.079*sin(time*2.7)
	banner.position.y=-minf(1.,claim*1.5)*1.84
	new_banner.visible=claim>.58
	new_banner.position.y=-maxf(0.,1.-claim)*4.41
	if stroke>=0.:
		stroke-=dt
		beam.position.z=2.11-.74*sin(clampf(stroke/.62,.0,1.)*PI)
	if recoil>=0.:
		recoil-=dt
		machine.rotation.x=-.24*sin(clampf(recoil/.47,.0,1.)*PI)
	if breach_time>=0.:
		breach_time+=dt
		if breach_time<1.6:
			for i in panels.size():
				var shard:=panels[i]
				var side:=1. if i>2 else -1.
				shard.position.z=-breach_time*(2.3+.5*(i%3))
				shard.position.x+=side*dt*(1.71+i*.038)
				shard.position.y=breach_time*(3.25-6.64*breach_time)
				shard.rotation.x=-minf(1.63,breach_time*(1.5+i*.32))
				shard.rotation.z=-side*breach_time*1.3
		else:
			for shard in panels:shard.hide()
	elif crack_time>0.:
		crack_time=maxf(.0,crack_time-dt)
		for i in panels.size():panels[i].position.z=sin(crack_time*44.+i)*crack_time*.4

class Form extends "res://wild/places/atelier.gd":
	func catapult():
		for side in S:
			box(side*.76,.36,.0,.29,.4,2.54,BEAM,WOOD)
			rod(Vector3(side*.76,.38,-1.0),Vector3(side*.52,1.82,.2),.17,OAK)
			rod(Vector3(side*.52,1.82,.2),Vector3(side*.76,.38,1.1),.17,OAK)
		rod(Vector3(-.67,1.3,.2),Vector3(.67,1.3,.2),.14,IRON,METAL)
		rod(Vector3(0,.53,.85),Vector3(0,2.65,-.7),.14,OAK)
		box(0,2.64,-.73,.76,.16,.72,IRON,METAL)
		jewel(0,2.86,-.73,.29,STONE_GREY,STONE)

	func assault_tower():
		box(0,.43,0,2.46,.33,2.55,BEAM,WOOD)
		for side in S:
			for z in S:
				rod(Vector3(side*1.02,.36,z*1.03),Vector3(side*.8,4.77,z*.87),.18,OAK)
				rod(Vector3(side*1.28,.29,z*.83),Vector3(side*.96,.29,z*.83),.49,BEAM,WOOD,12)
			for floor_level in [1.45,2.65,3.85]:
				box(side*.95,float(floor_level),0,.16,.97,2.18,BEAM,WOOD)
		box(0,4.31,0,2.1,.22,2.1,OAK,WOOD)
		box(0,3.94,-1.57,1.39,.23,1.58,BEAM,WOOD)
		for j in 5:box(0,4.04,-1.04-.27*j,1.42,.055,.081,IRON,METAL)

	func field(m,side:float,foe:Color,area:int):
		var earth:=Color("ad947b")
		match m.style:
			"ice":earth=Color("d4e5e9")
			"fire":earth=Color("78534c")
			"wood":earth=Color("909766")
			"bones":earth=Color("9d8b7b")
			"spire":earth=Color("766484")
			"port":earth=Color("729492")
		box(0,-.22,.0,144,.29,144,earth.darkened(.29))
		# Roads, cobbles, scree and scorch marks are shallow inlays.
		for ix in range(-9,9):
			for iz in range(-10,9):
				var color:=vary(earth,.88,1.07) if iz>=0 else vary(m.stone.lerp(earth,.55),.91,1.1)
				if absf(ix+.5)<1.9:color=color.lightened(.11)
				var p:=Vector3(ix*1.8,-.012,iz*1.8)
				face([p,p+Vector3.BACK*1.8,p+Vector3(1.8,0,1.8),p+Vector3.RIGHT*1.8],color,WOOD if m.style=="port" and iz>0 else STONE)
				if rng.randf()<.33:
					for k in 4:
						var x:=p.x+rng.randf_range(.0,1.24)
						var z:=p.z+rng.randf_range(.0,1.21)
						ring(x,z,.0,rng.randf_range(.05,.13),.04,.0,color.darkened(.36),STONE,4)
		# The two towers leave a real gap. A raised arch never blocks the path.
		for v in S:
			var width:float=15.-m.width
			var x:float=v*(m.width+width*.5)
			m.rampart.append(Rect2(x-width*.5,-.87,width,1.74))
			_wall(m,x,.0,width,4.08)
			_tower(m,v*(m.width+1.55),.0,1.59,6.36)
			_insignia(m,v*(m.width+1.55),area)
			m.rampart.append(Rect2(v*(m.width+1.55)-1.51,-1.62,3.02,3.24))
			_tower(m,14.4*v,-15.5,2.41,7.36)
			for k in 4:
				var old:=start(Vector3(v*15.61,0,-13.+k*4.02),PI*.5)
				_wall(m,0,0,4.06,3.28)
				frame=old
			for i in 5:
				var at:=Vector3(15.15*v,0,2.8+2.42*i)
				rod(at,at+Vector3.UP*2.27,.14,BEAM,WOOD,6,.089)
				rod(at+Vector3.UP*2.27,at+Vector3.UP*2.71,.12,IRON,METAL,5,.0)
				flag(at.x,2.23,at.z,.88,1.18,foe)
			for j in 3:
				var a:=Vector3(15.28*v,.0,3.1+3.1*j)
				var b:=a+Vector3.BACK*3.1
				for y in [.24,.76,1.3]:rod(a+Vector3.UP*y,b+Vector3.UP*y,.119,BEAM)
		_wall(m,.0,-16.52,30.5,4.64)
		for i in 5:
			_tower(m,-10.+5.*i,-17.94,1.31,5.1+1.82*(1.-absf(i-2)*.5))
		for y in [4.06,4.49]:
			box(0,y,0,m.width*2+.31,.43,1.78,m.stone)
		for i in range(-2,3):box(i*m.width*.37,4.94,.0,.52,.52,1.2,m.stone)
		for v in S:
			box(v*(m.width-.026),2.02,.0,.18,4.04,1.36,BEAM,WOOD)
			for z in [-.81,.81]:lantern(v*(m.width-.25),z,.0,1.13)
		jewel(0,4.57,.96,.46,BRASS)
		jewel(0,4.57,1.25,.236,m.accent,GLASS)
		var prev:=start(Vector3(m.flag.x,0,m.flag.y))
		_standard(m)
		frame=prev
		_works(m,side,area)
		for i in 9:
			var x:=i*3.55-14.
			if absf(x-m.exit.x)<2.41 and m.exit.y>0:continue
			var at:=start(Vector3(x,.0,14.36),PI,.88)
			_tent(foe)
			frame=at
		var place:=start(Vector3(m.exit.x,0,m.exit.y))
		band(0,0,.0,.47,.12,BRONZE,METAL,8)
		rod(Vector3.ZERO,Vector3.UP*2.74,.066,BEAM)
		flag(0,2.52,0,.97,1.21,IVORY)
		frame=place

	func _works(m,side:float,area:int):
		# No obstacles along the centre causeway. Flank routes change with
		# the site. Water, lava, stockades and supply yards have real cover.
		for v in S:
			var x:float=v*9.39
			if m.style in ["port","fire","ice","spire"]:
				var fluid:Color=Color("1d8599") if m.style=="port" else (Color("e95415") if m.style=="fire" else m.accent)
				box(x,-.026,4.61,6.8,.103,2.24,fluid,WATER)
				m.rampart.append(Rect2(x-3.4,3.49,6.8,2.24))
				for i in 7:
					var f:float=x+i-3.
					for z in [3.41,5.84]:box(f,.112,z,.97,.31,.26,vary(m.stone))
			else:
				var prior:=start(Vector3(x,0,4.56))
				for i in range(-3,4):
					var base:=Vector3(.69*i,.0,-.24)
					rod(base,base+Vector3(.143,1.46,.56),.124,OAK,WOOD,6)
					rod(base+Vector3(.143,1.46,.56),base+Vector3(.196,1.93,.74),.124,IVORY,WOOD,6,0.)
				for y in [.24,.89]:box(.0,y,.0,4.89,.23,.18,BEAM,WOOD)
				frame=prior
				m.rampart.append(Rect2(x-2.44,4.18,4.88,.84))
			var row:float=-7.76 if v==side else -5.85
			if area%3==0:row-=1.1
			var ox:float=9.6*v
			m.rampart.append(Rect2(ox-1.71,row-.68,3.42,1.36))
			if m.style in ["wood","port"]:
				for k in range(-2,3):barrel(ox+.69*k,row,.0,.95)
			elif area%2==1:
				box(ox,.69,row,3.41,1.38,1.28,m.stone)
				for k in range(-1,2):box(ox+1.24*k,1.61,row,.62,.47,1.14,m.stone)
			else:
				for k in range(-2,3):
					var b:=Vector3(ox+k*.64,.0,row)
					var e:=b+Vector3(.06,rng.randf_range(.48,2.22),.15)
					rod(b,e,.43,m.stone,STONE,6,.27)
					rod(e,e+Vector3.UP*.43,.27,m.accent,GLASS,6,.0)
		m.rampart.append(Rect2(m.engine-Vector2(1.09,.77),Vector2(2.18,1.54)))
		if not m.defending:
			var old:=start(Vector3(1.34,0,2.16))
			for v in S:
				box(.53*v,1.04,0,.12,2.06,1.56,OAK,WOOD)
				box(.53*v,.21,.0,.28,.31,1.99,IRON,METAL)
				rod(Vector3(.58*v,2.01,.0),Vector3(.0,2.43,.0),.11,OAK)
			box(0,1.97,0,1.31,.16,2.17,BEAM,WOOD)
			frame=old
			m.rampart.append(Rect2(.74,1.19,1.24,1.94))
		else:
			for v in S:
				band(v*1.57,-1.81,.0,.48,.56,SOOT,METAL)
				band(v*1.57,-1.81,.56,.47,.076,Color("eb7024"),LIGHT)
		for v in S:
			var end:Vector2=Vector2(v*12.7,-10.9)
			var old:=start(Vector3(end.x,0,end.y))
			ring(.0,.0,.023,1.16,.024,.98,m.accent,GLASS,16)
			for j in 8:
				var a:=j*TAU/8.
				jewel(sin(a),.068,cos(a),.112,m.accent,GLASS)
			frame=old

	func _standard(m):
		ring(.0,.0,.021,3.25,.022,.0,m.stone.darkened(.39),STONE,24)
		for r in [1.01,2.75,3.2]:ring(.0,.0,.046,r,.046,r-.078,BRASS,METAL,24)
		for i in 12:
			var t:=TAU*i/12.
			var a:=polar(.0,.057,.0,2.93,t)
			var b:=polar(.0,.057,.0,2.93,t+.25)
			rod(a,b,.044,m.accent,GLASS)
			if i%3==0:
				face([a,polar(0,.056,0,1.15,t+.12),b],BRASS,METAL)
		for j in 8:
			var t:=TAU*j/8.
			var a:=polar(.0,.0,.0,2.14,t)
			var old:=start(a,t)
			trim(.0,.13,.0,.45,.21,BRASS)
			frame=old
		for r in [.74,.56,.35]:band(.0,.0,.0,r,1.-r,m.stone,STONE,8)
		rod(Vector3.ZERO,Vector3.UP*4.52,.083,BRASS,METAL,8,.066)
		box(.0,4.11,.0,1.98,.11,.14,BRASS,METAL)
		for v in S:jewel(.98*v,4.11,.0,.126,BRASS)
	func _wall(m,x:float,z:float,w:float,h:float):
		var wood:bool=m.style=="wood"
		box(x,h*.5,z,w,h,1.56,m.stone if not wood else OAK,STONE if not wood else WOOD)
		for y in [.22,h-.34,h-.13]:box(x,y,z,w,.18,1.72,m.stone.lightened(.11))
		var n:=ceili(w/1.26)
		for j in n:
			var dx:float=x-w*.5+w*(j+.5)/n
			if wood:
				rod(Vector3(dx,.0,z+.73),Vector3(dx,h+.36,z+.73),.16,BEAM)
				rod(Vector3(dx,h+.36,z+.73),Vector3(dx,h+.84,z+.73),.163,OAK,WOOD,5,.0)
			else:box(dx,h+.31,z,.678,.62,1.42,vary(m.stone))
			if j%4==0:
				box(dx,h*.46,z,.38,h*.92,1.87,m.stone.lightened(.18))
				flag(dx,h-.43,z+.99,.93,1.64,m.cloth)
			elif j%4==2:
				box(dx,h*.63,z+.798,.13,.82,.072,SOOT)

	func _tower(m,x:float,z:float,r:float,h:float):
		var old:=start(Vector3(x,0,z))
		var count:=8 if m.style in ["spire","clock","ice","port"] else 4
		var rotation:=PI/count
		var radius:=r/cos(rotation)
		var wood:bool=m.style=="wood"
		var body:Color=m.stone if not wood else BEAM
		ring(.0,.0,.0,radius,h,radius,body,WOOD if wood else STONE,count,rotation)
		for y in [.22,1.,h-1.44,h-.44,h-.11]:
			var edge:=radius+.13
			ring(.0,.0,y,edge,y+.19,edge,body.lightened(.22),STONE,count,rotation)
		for i in count:
			var face_old:=start(Vector3.ZERO,i*TAU/count)
			box(.0,h-2.34,r+.029,.24,1.25,.064,SOOT)
			box(.0,h-2.34,r+.078,.09,.97,.041,m.accent,GLASS)
			if i%2==0 and (z!=.0 or i not in [0,count/2]):flag(.0,h-2.86,r+.175,1.38,1.69,m.cloth)
			frame=face_old
		if m.style in ["spire","clock","wood","port","ice"]:
			var top:=h+2.1 if m.style!="spire" else h+3.81
			var color:Color=SNOW if m.style=="ice" else m.trim_color
			ring(.0,.0,h,radius+.46,top,.09,color,TILE,count,rotation)
			jewel(.0,top,.0,.23,BRASS)
		else:
			band(0,0,h-.051,r,.09,body,STONE,12)
			for j in 8:
				var a:=j*TAU/8.
				var p:=polar(0,h,0,r*.91,a)
				if m.style in ["bones","fire"]:
					rod(p,p+Vector3(p.x*.22,1.66,p.z*.22),.3,IVORY if m.style=="bones" else SOOT,STONE,5,.0)
				else:box(p.x,h+.39,p.z,.61,.8,.62,m.stone)
			band(.0,.0,h,.73,.29,IRON,METAL,8)
			for j in 7:
				var p:=polar(.0,h+.25,.0,.32,TAU*j/7.)
				rod(p,p+Vector3(.0,rng.randf_range(.67,1.43),.16),.32,Color("fa6627"),LIGHT,5,.0)
		frame=old

	func _tent(c:Color):
		box(.0,.61,.0,2.95,1.22,2.69,c,CLOTH)
		for v in S:
			var a:=Vector3(.0,2.84,-1.51)
			var b:=Vector3(.0,2.84,1.51)
			var d:=Vector3(v*1.68,1.17,-1.51)
			var e:=Vector3(v*1.68,1.17,1.51)
			face([a,b,e,d],c,CLOTH)
			face([Vector3(.0,.0,1.46),b,e],c.darkened(.26),CLOTH)
			rod(Vector3(v*1.59,0,1.65),b,.054,OAK)
		box(.0,.7,1.37,.91,1.42,.041,SOOT)
	func leaf(m,i:int):
		box(0,2.01,0,m.width/3.-.017,4.02,1.05,BEAM if i%2 else OAK,WOOD)
		for v in S:
			box(.0,2.01,.54*v,.132,3.88,.084,BRONZE,METAL)
			for y in [.6,1.76,2.95]:jewel(.0,y,.62*v,.095,BRASS)
	func bars(m,y:float):
		for v in S:
			box(.0,y,.59*v,m.width*2.,.22,.122,IRON,METAL)
			for p in S:jewel(p*m.width*.85,y,.69*v,.139,BRASS)
	func ram():
		rod(Vector3(.0,1.04,-1.05),Vector3(.0,1.04,1.18),.34,BEAM,WOOD,8)
		for z in [-.97,.0,1.12]:
			rod(Vector3(.0,1.04,z-.12),Vector3(.0,1.04,z+.12),.36,IRON,METAL,8)
			rod(Vector3(.0,1.04,z),Vector3(.0,1.92,z*.87),.044,BRONZE,METAL)
		jewel(.0,1.04,-1.04,.38,BRASS)
	func ballista(defend:bool):
		for v in S:
			box(v*.56,.31,.0,.22,.21,1.66,OAK,WOOD)
			for z in [-.63,.66]:
				rod(Vector3(v*.61,.32,z),Vector3(v*.81,.32,z),.32,BEAM,WOOD,8)
				jewel(v*.82,.32,z,.156,IRON)
			rod(Vector3(v*.49,.26,.54),Vector3(0,1.29,-.06),.122,OAK)
			var mid:=Vector3(v*1.03,1.44,.48)
			var end:=Vector3(v*1.64,1.4,.09)
			rod(Vector3(0,1.48,.61),mid,.122,OAK)
			rod(mid,end,.096,OAK,WOOD,6,.062)
			rod(end,Vector3(.0,1.24,-.91),.023,IVORY,CLOTH)
		box(.0,1.18,.0,.38,.32,2.36,OAK,WOOD)
		rod(Vector3(.0,1.34,-1.14),Vector3(.0,1.56,1.26),.072,BEAM)
		rod(Vector3(.0,1.56,1.26),Vector3(.0,1.61,1.69),.23,BRASS,METAL,5,.0)
		jewel(0,1.46,.31,.19,ALLY if defend else FIRE,GLASS)


	# The main wall is seen from both sides. Faction colours and the local
	# insignia remain visible at ground level, even on a narrow phone.
	func _insignia(m,x:float,region:int):
		for direction in [0.,PI]:
			var old:=start(Vector3(x,.0,.0),direction)
			var hue:Color=m.cloth
			flag(.0,3.54,1.84,1.67,2.14,hue)
			for k in m.quality:
				var pos:float=(k-(m.quality-1)*.5)*.24
				jewel(pos,3.26,1.99,.092,BRASS)
			match m.style:
				"fire":
					band(.0,1.65,.0,.42,.49,SOOT,STONE,7)
					ring(.0,1.65,.41,.27,.87,.61,IRON,METAL,8)
					band(.0,1.65,.87,.62,.094,BRONZE,METAL,8)
					for i in 6:
						var p:=polar(.0,.92,1.71,.26,i*TAU/6.)
						rod(p,p+Vector3(.0,rng.randf_range(.43,1.04),.12),.23,Color("ff630d") if i%2 else FIRE,LIGHT,5,.0)
					for v in S:
						var q:=Vector3(v*.88,.04,1.44)
						var r:=Vector3(v*1.14,1.58,1.76)
						rod(q,r,.31,SOOT,STONE,5,.19)
						rod(r,r+Vector3(-v*.44,1.31,.27),.19,Color("d8b381"),STONE,5,.0)
				"bones":
					jewel(.0,2.46,2.14,.42,IVORY)
					box(.0,2.17,2.17,.54,.24,.31,IVORY)
					for v in S:
						jewel(v*.14,2.48,2.45,.102,SOOT)
						for k in 6:
							var p:=Vector3(v*.94,.0,1.2-.27*k)
							var q:=Vector3(v*1.42,.97,1.59-.32*k)
							rod(p,q,.14,IVORY,STONE,5)
							rod(q,q+Vector3(v*-.44,.95,.1),.13,IVORY,STONE,5,.0)
				"wood","port":
					for v in S:
						var a:=Vector3(-.72*v,.11,1.66)
						var b:=Vector3(.85*v,2.64,2.01)
						rod(a,b,.072,OAK)
						rod(b,b+Vector3(v*.27,.42,.05),.193,IVORY,METAL,5,.0)
					barrel(.0,1.61,.0,.89)
				"clock":
					var c:=Vector3(.0,2.24,2.06)
					for j in 16:
						var a:=j*TAU/16.
						var b:=(j+1)*TAU/16.
						var p:=Vector3(.74*sin(a),.74*cos(a),.0)
						var q:=Vector3(.74*sin(b),.74*cos(b),.0)
						rod(c+p,c+q,.059,BRASS,METAL)
						rod(c+p*.85,c+p*(.54 if j%4==0 else .7),.028,IVORY,GLASS)
						face([c-Vector3.BACK*.125,c+q,c+p],SOOT,METAL)
					rod(c,c+Vector3(-.53,.06,.02),.041,BRASS,METAL)
					rod(c,c+Vector3(.23,.41,.02),.043,BRASS,METAL)
					jewel(.0,2.24,2.11,.079,m.accent,LIGHT)
				"ice","spire":
					for i in 7:
						var v:=i-3.
						var p:=Vector3(v*.32,.0,1.69)
						var q:=p+Vector3(v*.091,rng.randf_range(.52,1.38),.14)
						var color:=Color("82ddff") if m.style=="ice" else Color("b18ae9")
						rod(p,q,.176,color,GLASS,5,.136)
						rod(q,q+Vector3.UP*.47,.136,color,LIGHT,5,.0)
				_:
					if region==28:
						jewel(.0,2.14,2.05,.31,BRASS)
						for i in 4:
							var a:=(i-1.5)*.71
							jewel(.51*sin(a),2.3+.44*cos(a),2.08,.14,IVORY)
					else:
						for v in S:
							var p:=Vector3(.47*v,1.86,2.02)
							var q:=Vector3(-.59*v,2.95,2.02)
							rod(p,q,.073,IVORY,METAL)
							rod(p,p-(q-p)*.33,.062,BRONZE,METAL)
							rod(p-Vector3(.18,.18*v,.0),p+Vector3(.18,.18*v,.0),.049,BRASS,METAL)
			frame=old

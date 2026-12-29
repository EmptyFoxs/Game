extends Node3D

# The sites and narrative keys are those of the existing monument and inn.
# Only the artwork and the street witness respond to the council.
const VOICES={
	1:["Гарт велел слушать барабан у корзин. Один удар — землекоп. Два — сборщики. А сегодня я услышал третий.",
		"Барабан бьёт без передышки. Малышей спрятали под прилавком. Тише, они думают, что это гроза."],
	4:["Травница сушит семь побегов. Один пахнет солью. Возьми его в ладони и услышишь, как под липами бежит вода.",
		"Все семь лип зацвели разом. Уже второй раз на моей памяти. В первый раз тоже осаждали посёлок."],
	7:["Тирса узлом на ремне помечает каждый привал. На карте у неё шесть остановок. На моей упряжи семь узлов.",
		"Караван стоит за стеной. В таверне мы оставили лампы у карты. Если прорвутся, дорогу домой увидят."],
	10:["Хорст запечатал жар в кувшине. Приложи ладонь к глине у трактирщика. Тёплая? А печь погасили неделю назад.",
		"Горшки из последнего обжига отнесли на стену. По ночам стража греет руки прямо о глину."],
	15:["Шаэль с утра ищет пропавшую печать. Я видел её оттиск в книге Портоса. Чернила ещё блестели.",
		"Посмотри на воск у переписчика. Красный оттиск ставят тем, кто во время осады возвращается за родными."]
}

var district:int
var indoor:bool
var siege:=false
var material:ShaderMaterial
var batch:MeshInstance3D
var witness:Dictionary

func install(parent:Node3D,region:int,surface:ShaderMaterial,room:bool,sites:Array):
	name="Signs34"
	district=region
	indoor=room
	material=surface
	for site in sites:
		if site.key=="citizen2":
			witness=site
			witness.say=VOICES[district][0]
	parent.add_child(self)

func _ready():
	add_to_group(&"sculpt24")
	refit_sculpt24()

func present(state:Dictionary):
	var alarm:=bool(state.get("siege",false))
	if siege==alarm:return
	siege=alarm
	if not witness.is_empty():witness.say=VOICES[district][int(alarm)]
	if batch:batch.mesh=null
	if is_inside_tree():refit_sculpt24()

func refit_sculpt24():
	visible=int(get_tree().get_meta(&"sculpt24",1))>=2
	if not visible:return
	if not batch:
		batch=MeshInstance3D.new()
		batch.name="Trade"
		batch.material_override=material
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	if not batch.mesh:batch.mesh=Craft.new().make(get_parent(),district,indoor,siege)

class Craft extends "res://wild/places/atelier.gd":
	const U=Vector3.UP
	const X=Vector3.RIGHT
	const Z=Vector3.BACK
	const BONE=Color("e9c996")
	const RUBY=Color("992333")
	const HONEY=Color("eaa83b")
	const LEAF=Color("7caa40")
	const LAKE=Color("249293")
	const CLAY=Color("ac442a")
	const INK=Color("282443")
	const AMETHYST=Color("9f72d9")
	var light:Color
	var alarm:bool

	func make(parent:Node3D,id:int,inside:bool,danger:bool)->Mesh:
		rng.seed=34701+31*id+int(inside)
		alarm=danger
		light=Color("c8361e") if alarm else {1:Color("b07431"),4:Color("b69a31"),7:Color("42aab4"),10:Color("d5722a"),15:Color("8450ca")}[id]
		if inside:
			_room(id)
		else:
			frame=parent.get_node("Landmark").transform
			frame.origin+=U*.29
			_square(id)
			frame=parent.get_node("Front_inn").transform
			_facade(id)
		return finish()

	# XY plane in the current frame. Adjacent faces share their edges even on
	# the inside of the crescent; the city shader draws both sides.
	func _arc(o:Vector3,r:float,w:float,a:float,b:float,c:Color,n:=22):
		for i in n:
			var t:=lerpf(a,b,i/float(n))
			var f:=lerpf(a,b,(i+1.)/n)
			var l:=X*cos(t)+U*sin(t)
			var h:=X*cos(f)+U*sin(f)
			face([o+l*(r-w),o+l*r,o+h*r,o+h*(r-w)],vary(c,.93,1.05),METAL)

	func _stud(o:Vector3,r:float,c:Color,m:=METAL):
		for i in 12:
			var a:=i*TAU/12.
			var b:=a+TAU/12.
			face([o+Z*r*.33,o+(X*cos(a)+U*sin(a))*r,o+(X*cos(b)+U*sin(b))*r],c,m)

	# Regional emblems are repeated near the feet on both sides of the
	# entrance. Keep this below the lowest walking silhouette and off the arrows.
	func _threshold(id:int,o:Vector3,inside:bool):
		var old:=start(o,0.,.79 if inside else 1.)
		frame.basis*=Basis(X,-PI*.5)
		var c:Color={1:BONE,4:LEAF,7:LAKE,10:CLAY,15:AMETHYST}[id]
		for s:float in S:
			var p:=X*s*.827
			_arc(p,.372,.029,.25,TAU-.25,BRASS,18)
			_arc(p,.309,.062,.71,TAU-.71,c,14)
			match id:
				1:
					_stud(p-U*.064,.119,BRONZE)
					for j in 4:
						var t:=j*.66+.58
						_stud(p+(X*cos(t)+U*sin(t))*.171,.051,BONE)
				4:
					for j in 7:
						var t:=j*TAU/7.
						var l:=X*cos(t)+U*sin(t)
						var d:=l.cross(Z)
						face([p,p+l*.117+d*.049,p+l*.236,p+l*.117-d*.049],LEAF if j%2 else HONEY,METAL)
				7:
					for j in 8:
						var t:=j*TAU/8.
						var l:=X*cos(t)+U*sin(t)
						var d:=l.cross(Z)*.039
						face([p-d,p+l*(.172 if j%2 else .25),p+d],BRASS if j%2 else LAKE,METAL)
				10:
					for j in 3:
						var q:=p+X*(j-1)*.122
						face([q-U*.159,q+X*.054,q+U*(.238 if j==1 else .105),q-X*.054],HONEY if j==1 else CLAY,METAL)
				15:
					_arc(p,.217,.097,1.03,TAU-1.03,AMETHYST)
					_stud(p+X*.081,.068,RUBY)
			if alarm:
				rod(p-X*.302-U*.302,p+X*.302+U*.302,.034,RUBY,WOOD)
		frame=old

	# Stretched drum skin, criss-cross thongs and a curved tusk on each end.
	func _drum(o:Vector3,r:float):
		var old:=start(o,0.,r)
		rod(-Z*.287,Z*.05,1.,RUBY if alarm else BRONZE,WOOD,16)
		_stud(-Z*.019,.918,BONE,WOOD)
		_arc(Z*.084,1.066,.146,0,TAU,BEAM)
		_arc(Z*.103,.959,.047,0,TAU,HONEY)
		for j in 14:
			var a:=j*TAU/14.
			var p:=X*cos(a)+U*sin(a)
			var q:=X*cos(a+.224)+U*sin(a+.224)
			jewel(p.x,p.y,.122,.062,BRASS)
			rod(p+Z*.103,q-Z*.334,.035,BONE,WOOD,4)
		for s:float in S:
			var last:=X*s*.911-U*.38
			for i in 7:
				var t:=(i+1.)/7.
				var pt:=X*s*(.911+.455*sin(t*2.17))+U*(-.38+1.74*t)+Z*.044*t
				rod(last,pt,.166-i*.022,BONE,WOOD,7,.144-i*.022)
				last=pt
		for i in 3:
			var p:=X*(i-1.)*.316+Z*.311
			rod(p-U*.271,p+U*(.478 if i==1 else .257),.071,light,LIGHT,5,.01)
		frame=old

	func _shoot(p:Vector3,q:Vector3,w:float):
		var d:=q-p
		var v:=Vector3(-d.y,d.x,0).normalized()*w
		var m:=p+d*.47+Z*w*.37
		for s:float in S:
			var a:=p+d*.178+v*s*.83
			var b:=p+d*.468+v*s
			var c:=p+d*.673+v*s*.692
			face([p,a,b,m],vary(PINE),CLOTH)
			face([m,b,c,q],vary(LEAF),CLOTH)
		rod(p,m,.013,BONE,CLOTH,3,.006)

	# Seven distinct flowering shoots grow from a common trunk.
	func _linden(at:Vector3,size:float):
		var old:=start(at,0.,size)
		for side:float in S:
			var last:=X*side*1.1
			for k in 10:
				var t:=(k+1.)*.1
				var q:=X*side*(1.1*cos(t*PI*.5)+.146*sin(PI*t))+U*(1.641*sin(t*PI*.5))+Z*.122*sin(PI*t)
				rod(last,q,.112-k*.009,vary(BEAM),WOOD,7,.103-k*.009)
				var w:=last.lerp(q,.487)
				_shoot(w,w+X*side*.333+U*.298,.148)
				_shoot(w,w-X*side*.261-U*.259,.114)
				last=q
		for k in 7:
			var a:=(k-3)*.424
			var t:=1.-absf(a)/(PI*.5)
			var p:=Vector3(signf(a)*(1.1*cos(t*PI*.5)+.146*sin(PI*t)),1.641*sin(t*PI*.5),.122*sin(PI*t))
			var q:=p-U*(.126+.231*absf(sin(a*3.)))
			rod(p,q,.014,PINE,WOOD,4)
			for j in 5:
				var petal:=j*TAU/5.
				var l:=X*cos(petal)+U*sin(petal)
				var d:=l.cross(Z)
				face([q,q+l*.076+d*.059,q+l*.156,q+l*.076-d*.059],HONEY if alarm else IVORY,CLOTH)
			jewel(q.x,q.y,q.z+.046,.068,light,LIGHT)
		frame=old

	# Sight rings sit on different axes. The horizon band is edge-on
	# when seen from the front of the caravan navigation instrument.
	func _orrery(p:Vector3,r:float):
		var old:=start(p,0.,r)
		for j in 3:
			var saved:=frame
			frame.basis*=Basis(U,[.0,.956,-.783][j])*Basis(X,[.0,.398,1.287][j])
			_arc(Vector3.ZERO,1.-.067*j,.072,0,TAU,BRASS if j!=1 else LAKE,26)
			for k in 8:
				var t:=k*TAU/8.
				var l:=X*cos(t)+U*sin(t)
				rod(l*(.829-.067*j),l*(1.05-.067*j),.023,HONEY,METAL)
			frame=saved
		jewel(0,0,0,.268,light,LIGHT)
		for side:float in S:
			rod(X*side*.936,X*side*1.178,.066,BRONZE,METAL,6)
			jewel(side*1.179,0,0,.099,LAKE)
			rod(X*side*1.178,X*side*.721-U*1.22,.048,BRASS,METAL,6)
		band(0,0,-1.273,.785,.078,BEAM,WOOD,14)
		frame=old

	# Coil-built terracotta with a flaring lip, paired ear handles and slip.
	func _urn(o:Vector3,s:float):
		var old:=start(o,0.,s)
		var profile:=[Vector2(.269,0),Vector2(.286,.084),Vector2(.434,.412),Vector2(.446,.493),
			Vector2(.438,.542),Vector2(.394,.687),Vector2(.221,.849),Vector2(.213,.937),
			Vector2(.271,.978),Vector2(.269,1.035),Vector2(.191,1.035),Vector2(.194,.894)]
		for j in profile.size()-1:
			var p:Vector2=profile[j]
			var q:Vector2=profile[j+1]
			var color:=BONE if j in [3,7,9] else (LAKE if j in [2,6] else vary(CLAY))
			ring(0,0,p.y,p.x,q.y,q.x,color,WOOD,16)
		ring(0,0,.912,.194,.912,0.,light,LIGHT,16)
		for side:float in S:
			var last:=X*side*.222+U*.899
			for j in 8:
				var t:=(j+1.)/8.
				var q:=X*side*(.222+.2*t+.188*sin(PI*t))+U*(.899-.38*t+.145*sin(PI*t))
				rod(last,q,.042,CLAY,WOOD,6)
				last=q
		for j in 12:
			var a:=j*TAU/12.
			var p:=polar(0,.551,0,.443,a)
			var q:=polar(0,.676,0,.411,a+.26)
			var t:=polar(0,.551,0,.443,a+.522)
			face([p,t,q],HONEY,METAL)
		if alarm:
			ring(0,0,1.034,.194,1.145,.059,light,LIGHT)
			jewel(0,1.154,0,.065,HONEY)
		frame=old

	func _seal(o:Vector3,r:float):
		var old:=start(o,0.,r)
		for j in 2:
			var z:=.044*j
			_arc(Z*z,1.-.22*j,.106,.897,TAU-.897,AMETHYST if j else BRASS,26)
		for s:float in S:
			var p:=X*.554+U*.744*s
			rod(p,p+X*.196+U*.366*s,.104,BRASS,METAL,6,.003)
			for j in 5:
				var a:=PI+s*(j+1)*.382
				var q:=X*cos(a)+U*sin(a)
				rod(q*.92,q*(1.172+.162*(j%2)),.078,INK,METAL,5,.011)
				jewel(q.x*.964,q.y*.964,.072,.055,IVORY)
		for side:float in S:
			rod(X*(-.767)+U*side*.431,X*.054+U*side*.286,.045,BRONZE,METAL)
		_stud(X*.126,.469,INK)
		_arc(X*.126+Z*.082,.448,.073,0,TAU,RUBY if alarm else AMETHYST)
		_stud(X*.126+Z*.168,.126,light,LIGHT)
		for j in 6:
			var a:=j*TAU/6.
			var q:=X*cos(a)+U*sin(a)
			rod(X*.126+Z*.166+q*.134,X*.126+Z*.124+q*.322,.057,BONE,METAL,4,.013)
		frame=old

	func _square(id:int):
		match id:
			1:
				# Bind the basket ribs to the actual three rims of the sculpture.
				for i in 3:
					var p:=polar(0,0,0,.622,i*TAU/3+.21)
					var h:=.802+.222*i
					for j in 12:
						var a:=j*TAU/12.
						var q:=polar(p.x,.047,p.z,.348,a)
						var t:=polar(p.x,h,p.z,.544,a+.227)
						rod(q,t,.026,vary(BONE),WOOD,5)
						if j%2==0:
							var u:=polar(p.x,h*.533,p.z,.45,a+.698)
							rod(t,u,.027,ROSE,WOOD,4)
					ring(p.x,p.z,h-.032,.551,h+.036,.553,HONEY,WOOD,16)
				for s:float in S:
					var end:=X*s*.594+U*2.693-Z*.506
					rod(X*s*.776-Z*.547,end,.068,BEAM,WOOD,6)
					rod(end,end+U*.329,.113,BONE,WOOD,7,.008)
					rod(end,X*s*.25+U*2.368-Z*.419,.032,BRONZE)
				_drum(Vector3(0,2.38,-.438),.49)
			4:
				_linden(Vector3(0,1.618,-.151),.986)
				for s:float in S:
					rod(X*s*.754-Z*.114,X*s*1.083+U*1.624-Z*.151,.118,BEAM,WOOD,7,.081)
					rod(X*s*1.083+U*1.624-Z*.151,U*2.315,.051,OAK,WOOD,6)
					for j in 5:
						var p:=X*s*(.114+j*.17)+Z*(.605-.054*j)
						rod(U*1.285,p+U*.146,.104,vary(OAK),WOOD,7,.066)
						_shoot(p+U*.14,p+U*(.39+.204*cos(j))+X*s*.264,.173)
						jewel(p.x,.213,p.z,.094,light,LIGHT)
			7:
				# Astrolabe and laced reins hang from the portal stone.
				_orrery(U*2.656,.862)
				for s:float in S:
					var p:=X*s*.628+U*1.669
					_rein(p,.89)
					rod(U*1.681,p,.047,BRASS,METAL,7)
				for i in 12:
					var a:=i*TAU/12.
					var p:=polar(0,.019,0,1.04,a)
					var q:=polar(0,.019,0,.817,a)
					rod(p,q,.036,LAKE,METAL)
					jewel(p.x,.066,p.z,.052,light,LIGHT)
			10:
				# Lamellar plates and a segmented, high collar on the clay guard.
				for j in 4:
					for k in 6:
						var x:=(k-2.5)*.157
						var p:=Vector3(x,1.16+.184*j,.351)
						var q:=p-U*.116+Z*.039
						var c:=vary(CLAY if k%2 else BRONZE)
						face([p-X*.074,q-X*.071,q+X*.071,p+X*.074],c,METAL)
						jewel(x,p.y-.037,.383,.022,BRASS)
				for s:float in S:
					for j in 4:
						var o:=X*s*(.391+j*.097)+U*(1.927-j*.03)+Z*.124
						var a:=o-Z*.364
						var b:=o+Z*.226
						rod(a,b,.117,vary(CLAY),WOOD,7,.088)
						rod(b,b+Z*.055,.081,BRASS,METAL,7)
					_urn(X*s*.656-Z*.48,.691)
				band(0,0,2.396,.431,.077,BRASS,METAL,16)
				var o:=Vector3(.717,1.332,.596)
				_arc(o,.497,.049,0,TAU,HONEY)
				for j in 8:
					var l:=X*cos(j*PI/4)+U*sin(j*PI/4)
					var d:=l.cross(Z)*.074
					face([o+l*.191,o+l*.301+d,o+l*.435,o+l*.301-d],LAKE,METAL)
			15:
				# Gothic archivolt behind the manuscript. Keep its leaves legible.
				for s:float in S:
					var prev:=X*s*.854-Z*.497
					for j in 11:
						var t:=(j+1.)/11.
						var p:=X*s*(.854-.854*pow(t,5.))+U*3.142*t-Z*.497
						rod(prev,p,.061,INK,METAL,6)
						if j%2:
							var q:=p+X*s*.142+U*.217
							rod(p,q,.081,IRON,METAL,6,.009)
							jewel(p.x,p.y,p.z+.054,.064,AMETHYST)
						prev=p
					for i in 3:
						var top:=X*s*(.672+.164*i)+Z*.374
						rod(top,top+U*(.899-.177*i),.074,BRONZE,METAL,6)
						jewel(top.x,.943-.177*i,top.z,.074,light,LIGHT)
				_seal(U*2.46-Z*.379,.592)
				rod(U*3.146-Z*.497,U*2.99-Z*.379,.031,BRASS,METAL,6)

	func _rein(hook:Vector3,k:float):
		var old:=start(hook,0.,k)
		var previous:=Vector3.ZERO
		for i in 18:
			var a:=(i+1.)*TAU/18.
			var p:=Vector3(.241*sin(a)*(1.-.47*cos(a)),.618*(cos(a)-1.),.134*sin(a*.5))
			rod(previous,p,.042,vary(BRONZE),WOOD,6)
			if i==9:_arc(p+Z*.025,.131,.026,0,TAU,BRASS,12)
			previous=p
		jewel(0,0,0,.078,BRASS)
		frame=old

	func _facade(id:int):
		var base:=Vector3(0,4.053,2.746)
		_threshold(id,Vector3(0,.018,3.34),false)
		match id:
			1:
				for side:float in S:
					var p:=base+X*side*.632
					rod(p-Z*.777,p,.048,BEAM,WOOD,6)
					rod(p,p-X*side*.489-U*.326,.026,BONE)
				_drum(base,.596)
				for side:float in S:
					var a:=base+X*side*.913+U*.431
					var b:=base+X*side*1.748+U*.212
					rod(a-Z*.791,a,.039,BEAM)
					rod(b-Z*.791,b,.039,BEAM)
					rod(a,b,.035,OAK)
					for i in 5:
						var p:=a.lerp(b,(i+.5)*.2)
						rod(p,p-U*(.353+.163*sin(i)),.066,BONE,WOOD,6,.004)
			4:
				# This inn faces away from the main approach. Continue the bough
				# around its two side walls, above the high windows.
				_linden(Vector3(0,3.234,2.558),1.014)
				for s:float in S:
					rod(Vector3(1.09*s,3.235,1.941),Vector3(1.09*s,3.235,2.612),.081,BEAM)
					var old:=start(X*s*2.063+U*2.859,s*PI*.5)
					_linden(Vector3.ZERO,1.16)
					frame=old
			7:
				_orrery(base,.631)
				for s:float in S:
					var p:=base+X*s*1.312+U*.38
					rod(p-Z*.86,p,.057,BEAM)
					_rein(p,.82)
					_rein(p+X*s*.301,.624)
					rod(p,p+X*s*.337,.044,OAK)
				rod(base-X*1.461-U*.788,base+X*1.461-U*.788,.067,BEAM,WOOD,6)
				for s:float in S:
					var p:=base+X*s*1.385-U*.788
					rod(p,p-Z*.855,.063,BEAM)
			10:
				# A kiln bank over the raised porch.
				var sill:=Vector3(0,3.571,2.688)
				box(0,3.487,2.437,3.231,.138,.79,BEAM,WOOD)
				for i in 5:
					var p:=sill+X*(i-2.)*.671
					_urn(p,.507+.343*cos((i-2)*.725))
					if i%2==0:rod(p-Z*.584-U*.479,p-U*.04,.061,OAK)
			15:
				_seal(base,.717)
				rod(base-Z*.815-X*.617,base-X*.617,.081,INK,METAL,6)
				for s:float in S:
					var p:=base+X*s*1.394+U*.547
					rod(p-Z*.779,p,.061,IRON,METAL)
					rod(p,base+U*.41,.041,BRASS,METAL)
					rod(p,p-U*.464,.023,IRON,METAL)
					_seal(p-U*.663,.253)

	func _room(id:int):
		_threshold(id,Vector3(0,.016,3.726),true)
		var shelf:=Vector3(-4.668,2.234,-5.983)
		var west:=Vector3(-5.76,.849,.392)
		var east:=Vector3(3.645,.849,4.416)
		var bar:=Vector3(1.779,1.174,-2.426)
		match id:
			1:
				# Pairs of beaters on crossed braces. A warning drum hangs above.
				for side:float in S:
					var p:=shelf+X*side*.861-U*.64
					var q:=shelf-X*side*.732+U*.701
					rod(p-Z*.284,q-Z*.284,.058,BEAM,WOOD,6)
					rod(q-Z*.284,q-Z*.517,.041,BRASS,METAL)
					rod(p-Z*.284,p-Z*.517,.041,BRASS,METAL)
					var drum:=Vector3(side*1.679,.571,-2.095)
					_drum(drum,.303)
				_drum(shelf,.741)
				rod(shelf-Z*.53,shelf-Z*.119,.13,BRONZE,METAL,8)
				for p:Vector3 in [west,east,bar]:
					_drum(p+U*.194,.201)
					rod(p+X*.178,p+X*.068+U*.588,.022,BEAM,WOOD,6)
					jewel(p.x+.068,p.y+.588,p.z,.061,BONE)
			4:
				_linden(Vector3(-4.673,1.421,-6.194),1.037)
				for s:float in S:
					var post:=Vector3(-4.673+s*1.141,1.421,-6.194)
					rod(post-Z*.462,post,.086,BRONZE,METAL,6)
				for j in 7:
					var p:=Vector3((j-3.)*.651,1.021,-2.164)
					var q:=p-U*(.483+.223*sin(j))+Z*.059
					rod(p-Z*.126,p,.03,BEAM)
					rod(p,q,.033,PINE)
					_shoot(q,p.lerp(q,.387)+X*.193,.127)
					_shoot(q,q-X*.26+U*.218,.127)
					jewel(q.x,q.y,q.z,.096,light,LIGHT)
				for p:Vector3 in [west,east,bar]:
					ring(p.x,p.z,p.y,.1,p.y+.201,.154,BRONZE,METAL,9)
					for k in 5:
						var t:=k*TAU/5.
						_shoot(p+U*.163,p+Vector3(.285*cos(t),.555+.139*sin(t),.203*sin(t)),.125)
			7:
				for side:float in S:
					var hook:=Vector3(-7.286,2.793,.44+side*2.422)
					rod(hook-X*.464,hook,.054,BRASS,METAL)
					var old:=start(hook,PI*.5)
					_rein(Vector3.ZERO,1.29)
					frame=old
				# The harness rail is fixed to the left wall with brass hooks.
				_orrery(west+U*.284,.224)
				_orrery(bar+U*.228,.178)
				# Route map and a chain of waystones across the counter.
				for i in 18:
					var a:=(i-9.)*.231
					var p:=Vector3(a,.556+.183*sin(a*3.),-2.129)
					var q:=Vector3(a+.231,.556+.183*sin((a+.231)*3.),-2.129)
					rod(p,q,.031,LAKE,WOOD,5)
					if i%3==0:
						jewel(p.x,p.y,p.z,.088,light,LIGHT)
						_arc(p,.176,.028,0,TAU,BRASS,14)
			10:
				box(shelf.x,shelf.y-.183,shelf.z,2.13,.14,.796,BRONZE,WOOD)
				for s:float in S:
					var brace:=shelf+X*s*.79-U*.218
					rod(brace-Z*.589-U*.368,brace+Z*.227,.071,BEAM,WOOD,7)
				for i in 3:_urn(shelf+X*.723*(i-1.)-U*.113,.931 if i==1 else .622)
				for p:Vector3 in [west,east,bar]:_urn(p,.363)
				for i in 6:
					var p:=Vector3((i-2.5)*.72,.53,-2.154)
					_arc(p,.261,.042,0,PI,CLAY,13)
					_stud(p+Z*.015,.109,light,LIGHT)
					for s:float in S:rod(p+X*s*.241,p+X*s*.241-U*.304,.027,BRONZE)
			15:
				_seal(shelf,.822)
				for s:float in S:
					var anchor:=shelf-X*.626+U*.413*s
					rod(anchor-Z*.538,anchor,.067,BRONZE,METAL,6)
				for i in 5:
					var p:=Vector3((i-2.)*.872,1.032,-2.149)
					rod(p-Z*.08,p,.047,IRON,METAL,6)
					rod(p,p-U*.219,.023,BRASS,METAL)
					_seal(p-U*.471,.278)
				for p:Vector3 in [west,east,bar]:
					var old:=start(p,.183,.32)
					band(0,0,0,.381,.157,RUBY,METAL,12)
					ring(0,0,.157,.334,.631,.167,BRASS,METAL,12)
					jewel(0,.713,0,.281,AMETHYST)
					frame=old

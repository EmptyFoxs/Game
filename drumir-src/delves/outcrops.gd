extends RefCounted

# Small local geology library. A hollow can have many levels but its surface
# landscape belongs to the region, including streamed cells outside its hub.
# The shared scatter shader routes UV.x through these texture slots.
const ROCK=1
const TIMBER=2
const VEIN=5
const ALLOY=6
const GLOW=9
const LANDSCAPES={
	1:"bone",2:"bone",6:"karst",9:"salt",10:"mesa",11:"frost",12:"gold",
	13:"karst",15:"rift",16:"rift",17:"rift",19:"bone",20:"clock",
	22:"copper",23:"salt",25:"frost",26:"ash",29:"forest",30:"ash",
	33:"jade",34:"rift",35:"guardian"}
# Soil tint, exposed stone, amount of village dust on the paths.
const SOIL={
	12:[Color(.88,.71,.49,.0),.83,.34],13:[Color(.58,.68,.85,.0),.93,.16],
	19:[Color(.69,.66,.68,.0),.81,.42],20:[Color(.74,.67,.85,.0),.91,.39],
	29:[Color(.71,.81,.76,.0),.68,.37],30:[Color(.69,.39,.33,.0),.25,.25],
	33:[Color(.56,.85,.74,.0),.65,.43]}
const STONE_TONE={
	"bone":Color("827674"),"karst":Color("5d6683"),"salt":Color("afb3bc"),
	"mesa":Color("cb7862"),"frost":Color("829eb6"),"gold":Color("755f52"),
	"rift":Color("534466"),"clock":Color("5a536d"),"copper":Color("786756"),
	"forest":Color("8b8476"),"ash":Color("694742"),"jade":Color("46796a"),
	"guardian":Color("bcb8ae")}

# Large features take the place of generic scatter. Keep roads, quest points,
# shores and the approach to both doors open, with the usual contact masks.
static func populate(s,area:int,entry:Vector2):
	if not LANDSCAPES.has(area):return
	var style:String=LANDSCAPES[area]
	var count:=6 if s._hub else 11
	if s._hub:
		var side:=signf(entry.x)
		_forecourt(s,style,entry)
		# The cave frontage spans |x|=9.7..12.3. Two overlapping talus cones
		# rise behind it in the gap between the existing back buildings.
		for i in 2:
			var p:=entry+Vector2(side*4.71,-1.11 if i==0 else .85)
			var radius:=1.26
			if not _behind_gate(s,p,radius):continue
			_install(s,style,i,p,side*(-1.16+.71*i),radius,1.25 if i==0 else .71)
		# Larger escarpments are outside the outer row of civic buildings.
		for q in [Vector2(12.88,-9.6),Vector2(-11.8,-10.78),Vector2(8.7,-14.1)]:
			if not _outside(s,q,1.72):continue
			_install(s,style,0,q,s._rand(-.58,.22),1.72,s._rand(1.13,1.47))
	elif style in ["karst","gold","copper","frost","ash","forest"]:
		_gallery(s,style)
	var made:=0
	for k in count*6:
		if made>=count:break
		var spread:=9. if not s._hub and k<7 else 21.3
		var point:=Vector2(s._rand(-spread,spread),s._rand(-spread,spread))
		var radius:float=s._rand(.93,1.74)
		if not s._open(point,radius):continue
		if s._zone not in [1,2,3,10,11] and absf(s._river(point.x)-point.y)<3.92:continue
		var variant:=made%3
		_install(s,style,variant,point,s._rand(-PI,PI),radius,s._rand(.64,1.18))
		made+=1

static func _forecourt(s,style:String,entry:Vector2):
	var key:="Approach_"+style
	if not s._meshes.has(key):s._meshes[key]=Form.new()._approach(style)
	s._piece(key,entry,PI if entry.x>.0 else .0)
	var rise:float=1.04 if style in ["karst","gold","frost","forest"] else .79
	for i in 2:
		var q:=entry+Vector2(-signf(entry.x)*1.57,-2.36 if i==0 else 2.26)
		var vacant:=true
		for site:Vector2 in s._specials:
			if q.distance_squared_to(site)<3.42:vacant=false
		if not vacant or not s._on_land(q):continue
		_install(s,style,2 if i==0 else 0,q,.5,.56,rise if i==0 else .33)

static func _gallery(s,style:String):
	for attempt in 8:
		var yaw:float=s._rand(-.61,.62)
		var direction:=Vector2(cos(yaw),-sin(yaw))
		var p:=Vector2(s._rand(-2.2,2.2),s._rand(-5.4,-2.5)) if attempt==0 else Vector2(s._rand(-14.,14.),s._rand(-14.,14.))
		var spread:=direction*3.35
		if not s._on_land(p) or not s._open(p-spread,1.16) or not s._open(p+spread,1.16):continue
		var key:="Vault_"+style
		if not s._meshes.has(key):s._meshes[key]=Form.new()._vault(style)
		s._register(p-spread,1.16)
		s._register(p+spread,1.16)
		s._piece(key,p,yaw,1.,s._rand(.87,1.12))
		return

static func _behind_gate(s,p:Vector2,r:float)->bool:
	for site:Vector2 in s._specials:
		if p.distance_to(site)<r+2.86:return false
	for v in [Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN,Vector2.UP]:
		if not s._on_land(p+v*r):return false
	return true

static func _outside(s,p:Vector2,r:float)->bool:
	if not _behind_gate(s,p,r):return false
	for block:Vector3 in s._blocked:
		if p.distance_to(Vector2(block.x,block.y))<r+block.z+1.6:return false
	return true

static func _install(s,style:String,variant:int,p:Vector2,yaw:float,r:float,h:float):
	var key:="Outcrop_"+style+str(variant)
	if not s._meshes.has(key):
		var form:=Form.new()
		s._meshes[key]=form._cache(style,variant)
	s._register(p,r)
	s._piece(key,p,yaw,r,h*r)
	for v in [-1,1]:
		var f:Vector2=Vector2(cos(yaw),-sin(yaw))*v
		s._place("Rubble",p+f*r*.89,r*.91)

class Form extends "res://wild/places/atelier.gd":
	func _cache(style:String,variant:int)->ArrayMesh:
		rng.seed=abs(style.hash())*601+variant*3191+914
		var tone:Color=STONE_TONE[style]
		match style:
			"karst":_karst(tone,variant)
			"gold","copper":_workings(tone,variant,style=="gold")
			"ash":_volcanic(tone,variant)
			"forest":_tree_stone(tone,variant)
			"mesa":_mesa(tone,variant)
			"clock":_gears(tone,variant)
			"guardian":_watch(tone,variant)
			"bone":_ribs(tone,variant)
			_:
				var gem:Color={"salt":Color("b5dbdc"),"frost":Color("7cd8ff"),
					"jade":Color("34df9e"),"rift":Color("b265ed")}[style]
				_fissure(tone,variant,gem)
		for n in 11:
			var az:=TAU*n/11.
			var r:=rng.randf_range(.68,1.13)
			var d:=rng.randf_range(.092,.34)
			_mound(sin(az)*r,cos(az)*r,.0,d,d*rng.randf_range(.56,1.49),vary(tone))
		return finish()

	func _mound(x:float,z:float,y:float,r:float,h:float,c:Color):
		var a:=rng.randf_range(.0,TAU)
		ring(x,z,y-r*.27,r,y+h*.63,r*.82,c,ROCK,6,a)
		ring(x,z,y+h*.63,r*.82,y+h,r*.31,c.lightened(.11),ROCK,6,a)
		ring(x,z,y+h,r*.31,y+h*.96,.0,c.lightened(.18),ROCK,6,a)

	# Each spur has a tilted crown, a fractured belt, strata and a trailing apron.
	func _crag(p:Vector3,r:float,h:float,tilt:Vector2,c:Color,vein:=Color.TRANSPARENT):
		var below:=PackedVector3Array()
		var phase:=rng.randf_range(.0,.44)
		for k in 6:
			var t:float=[-.04,.25,.58,.64,.92,1.][k]
			var width:float=[1.,.927,.76,.82,.62,.44][k]
			var row:=PackedVector3Array()
			for j in 7:
				var a:=j*TAU/7.+phase
				var d:=r*width*rng.randf_range(.87,1.14)
				var y:=h*t+(0. if k==0 else .052*h*cos(a*3.1+phase))
				row.append(p+Vector3(sin(a)*d+tilt.x*t,y,cos(a)*d+tilt.y*t))
			if k>0:
				for j in 7:
					var next:=(j+1)%7
					var hue:=vary(c,.87,1.17)
					if k==3 and vein.a>.0:
						face([below[j],below[next],row[next],row[j]],vary(vein),VEIN)
					else:
						face([below[j],below[next],row[j]],hue,ROCK)
						face([below[next],row[next],row[j]],vary(hue,.89,1.06),ROCK)
					if k==5:
						face([row[j],row[next],p+Vector3(tilt.x,h*1.04,tilt.y)],hue.lightened(.11),ROCK)
			below=row
	func _growth(at:Vector3,h:float,width:float,c:Color):
		var tip:=at+Vector3(rng.randf_range(-.24,.24),h,rng.randf_range(-.31,.31))
		rod(at,tip,width,c,ALLOY,5,width*.68)
		rod(tip,tip+(tip-at)*.29,width*.68,c,VEIN,5,.0)

	func _karst(c:Color,id:int):
		var gem:=Color("39cdc9")
		var h:float=[4.81,3.54,2.24][id]
		_crag(Vector3(-.26,.0,-.16),.84,h,Vector2(-.37,.04),c)
		_crag(Vector3(.46,.0,-.33),.53,h*.8,Vector2(-.17,.03),vary(c))
		_mound(.1,.24,0,.81,.65,c)
		# Dripstone curtains hang under the lip. Around them the same minerals
		# as in the first gallery grow from the scree.
		for k in 8:
			var x:=k*.16-.71
			var y:=h*(.69-.12*x)
			_mound(x,.37,y-.2,.41,.42,vary(c))
			rod(Vector3(x,y,.62),Vector3(x+.08,y-rng.randf_range(.52,1.44),.77),.154,c.lightened(.17),ROCK,5,.0)
		for n in 6:
			var x:=n*.23-.56
			_growth(Vector3(x,.0,.76),rng.randf_range(.34,1.24),.146,vary(gem))

	func _workings(c:Color,id:int,gold:bool):
		var ore:=Color("ffc047") if gold else Color("da7545")
		if id==1:
			# Trussed hoist with a cable drum and exposed ore bucket.
			for v in S:
				for k in S:
					var base:=Vector3(.66*v,0,.61*k)
					var top:=Vector3(.38*v,3.53,.39*k)
					rod(base,top,.11,BEAM,TIMBER)
					rod(base,Vector3(-.41*v,2.5,.44*k),.055,OAK,TIMBER)
				box(0,3.51,.42*v,1.21,.17,.19,OAK,TIMBER)
			rod(Vector3(.0,3.56,-.63),Vector3(.0,3.56,.64),.104,IRON,ALLOY,7)
			for n in 9:
				var a:=TAU*n/9.
				var p:=Vector3(cos(a)*.58,3.56+sin(a)*.58,.54)
				var q:=Vector3(cos(a+.698)*.58,3.56+sin(a+.698)*.58,.54)
				rod(p,q,.072,IRON,ALLOY)
				rod(Vector3(.0,3.56,.54),p,.031,BRONZE,ALLOY)
			rod(Vector3(.31,3.66,.25),Vector3(.31,1.07,.25),.027,IRON,ALLOY)
			band(.31,.25,.61,.34,.56,BEAM,TIMBER,8)
			for y in [.67,1.04]:band(.31,.25,y,.356,.049,IRON,ALLOY,8)
			jewel(.31,1.17,.25,.22,ore,VEIN)
			_mound(-.35,.17,.0,.59,.63,c)
			return
		var h:=3.92 if id==0 else 1.67
		_crag(Vector3(.0,.0,-.29),.91,h,Vector2(-.21,.16),c,ore)
		_mound(-.36,.41,.0,.64,.78,c)
		if id==0:
			for v in S:
				box(v*.67,.98,.69,.15,1.96,.14,BEAM,TIMBER)
				rod(Vector3(v*.69,1.31,.67),Vector3(v*.31,2.07,.67),.081,OAK,TIMBER)
				box(v*.67,1.71,.69,.18,.073,.19,IRON,ALLOY)
			box(.0,2.05,.69,1.93,.19,.22,OAK,TIMBER)
		for i in 11:
			var x:=rng.randf_range(-.61,.62)
			jewel(x,rng.randf_range(.29,.83),.54-.37*x*x,.143,ore,VEIN)

	func _volcanic(c:Color,id:int):
		for j in 8:
			var a:=j*TAU/7.
			var r:=.57 if j>0 else .0
			var pos:=Vector3(sin(a)*r,.0,cos(a)*r)
			var h:=rng.randf_range(.81,3.14)*(1. if id==0 else .62)
			if j==0:h=4.37 if id==0 else 2.45
			var w:=.29 if j>0 else .41
			band(pos.x,pos.z,.0,w,h*.67,vary(c),ROCK,6)
			band(pos.x,pos.z,h*.67,w,.089,Color("ed5313"),GLOW,6)
			band(pos.x,pos.z,h*.67+.086,w,h*.33,vary(c),ROCK,6)
			band(pos.x,pos.z,h+.086,w*.91,.032,Color("ff7326"),VEIN,6)
			if j%2==0:
				var q:=pos+Vector3.UP*(h+.12)
				rod(q,q+Vector3(.071,.49,.0),w*.73,FIRE,GLOW,5,.0)

	func _tree_stone(c:Color,id:int):
		var h:float=[5.62,3.94,3.3][id]
		_crag(Vector3.ZERO,.76,h,Vector2(.24,-.11),c)
		for j in 5:
			var a:=j*TAU/5.
			var tip:=polar(0,h*rng.randf_range(.55,1.),0,rng.randf_range(.91,1.42),a)
			var mid:=tip*.91-Vector3.UP*.43
			rod(Vector3(.0,tip.y*.52,.0),mid,.21,vary(c),ROCK,5,.137)
			rod(mid,tip,.142,c.lightened(.17),ROCK,5,.066)
			rod(Vector3(.0,.78,.0),polar(0,-.06,0,1.14,a),.17,c.darkened(.21),ROCK,5,.072)
			if j%2==0:_mound(tip.x,tip.z,tip.y,.46,.32,c.lightened(.06))
		for k in 4:
			var p:=polar(.0,.0,.0,.73,k*PI*.5)
			_crag(p,.27,rng.randf_range(.83,2.39),Vector2(.0,.12),vary(c))

	func _mesa(c:Color,id:int):
		var h:float=[3.78,2.46,1.34][id]
		var strata:=[0.,.103,.229,.391,.478,.621,.733,.857,.957,1.]
		var crown:=[1.,.938,.912,.852,.87,.743,.797,.639,.661,.564]
		var layers:=[.74,.93,1.07,.87,.72,.98,1.055,.83,.97,1.08]
		var below:=PackedVector3Array()
		var phase:=rng.randf_range(0.,TAU)
		for k in strata.size():
			var t:float=strata[k]
			var row:=PackedVector3Array()
			for j in 11:
				var a:=j*TAU/11.+phase
				var r:float=crown[k]*(1.+.11*sin(a*3.+id)+.056*cos(a*5.))
				var split:=.024*sin(a*2.4+k*1.17)
				row.append(Vector3(sin(a)*r-.21*t,h*(t+split),cos(a)*r+.115*t))
			if k>0:
				var tone:=vary(c,.94,1.06)*float(layers[k])
				for j in 11:
					var n:=(j+1)%11
					face([below[j],below[n],row[n]],vary(tone,.91,1.09),ROCK)
					face([below[j],row[n],row[j]],vary(tone,.95,1.07),ROCK)
			below=row
		for j in 11:
			face([below[j],below[(j+1)%11],Vector3(-.21,h+.035,.115)],vary(c,.99,1.11),ROCK)
		_crag(Vector3(.56,.0,.31),.49,h*.51,Vector2(.14,.02),c)

	func _gears(c:Color,id:int):
		var h:float=[3.42,2.82,1.61][id]
		_crag(Vector3.ZERO,.81,h,Vector2(-.13,.0),c)
		var r:=h*.27
		var origin:=Vector3(-.12,h*.75,.59)
		for j in 16:
			var a:=TAU*j/16.
			var p:=Vector3(sin(a),cos(a),.0)
			var q:=Vector3(sin(a+PI/8.),cos(a+PI/8.),.0)
			rod(origin+p*r,origin+q*r,.069,BRASS,ALLOY)
			rod(origin+p*r,origin+p*(r+.18),.063,BRONZE,ALLOY)
			face([origin,origin+p*r,origin+q*r],DARK,ALLOY)
			rod(origin+p*r*.86,origin+p*r*(.61 if j%4==0 else .74),.026,Color("68d5bf"),VEIN)
		rod(origin,origin+Vector3(-.69,.13,.04)*r,.044,IVORY,ALLOY)
		rod(origin,origin+Vector3(.26,.65,.04)*r,.036,BRASS,ALLOY)
		jewel(origin.x,origin.y,.72,.14,BRASS,ALLOY)
	func _watch(c:Color,id:int):
		band(.0,.0,.0,.92,.35,vary(c),ROCK,8)
		band(.0,.0,.35,.74,.27,c,STONE,8)
		ring(.0,.0,.62,.69,2.29,.34,c,ROCK,7)
		ring(.0,.0,2.29,.34,2.98,.61,c,ROCK,7)
		jewel(.0,3.27,.0,.44,c,STONE)
		for v in S:
			var tip:=Vector3(.56*v,1.95 if id==1 else 2.56,.58)
			rod(Vector3(.51*v,2.94,.0),tip,.18,c,ROCK,6)
			rod(tip,Vector3(.16*v,2.06,.53),.14,c,ROCK,6)
			jewel(.14*v,3.29,.34,.047,Color("67eff9"),VEIN)
		box(.0,1.34,.66,.13,1.42,.09,BRONZE,ALLOY)
		box(.0,2.02,.66,.86,.089,.094,BRASS,ALLOY)
		jewel(.0,2.29,.67,.15,BRONZE,ALLOY)
	func _ribs(c:Color,id:int):
		_mound(.0,.0,.0,.85,.66,c)
		for j in 5:
			for v in S:
				var z:=j*.32-.64
				var h:float=1.48+(.69 if id==0 else .24)*cos(z*2.7)
				var joint:=Vector3(.94*v,h*.46,z)
				rod(Vector3(.31*v,.0,z),joint,.121,IVORY,ROCK,6)
				rod(joint,Vector3(.32*v,h,z),.128,IVORY,ROCK,6,.019)
		jewel(.0,.59,.72,.45,IVORY,ROCK)
		for v in S:jewel(.18*v,.65,.99,.14,SOOT,ALLOY)
	func _fissure(c:Color,id:int,gem:Color):
		_crag(Vector3(.0,.0,-.17),.86,[3.79,2.93,1.38][id],Vector2(.12,-.11),c,gem)
		for i in 8:
			var p:=polar(.0,.0,.0,.72,i*TAU/8.)
			_growth(p,rng.randf_range(.93,2.72),.24,vary(gem))

	# The path meets the diagonal threshold, then straightens out.
	func _bend(x:float)->float:
		return .65*x*(1.-smoothstep(-.2,1.46,x))
	func _approach(style:String)->ArrayMesh:
		rng.seed=18021+style.hash()
		var tone:Color=STONE_TONE[style]
		var mine:=style=="gold" or style=="copper"
		if mine:
			# Worn sleepers go up to the mine mouth. The broken end is
			# deliberately flush with the ground in the village square.
			for n in 14:
				var x:=n*.47-.69
				var old:=start(Vector3(x,.0,_bend(x)),-atan((_bend(x+.1)-_bend(x-.1))*5.))
				box(.0,.021,.0,.157,.062,1.57,vary(BEAM),TIMBER)
				frame=old
			for v in S:
				for n in 21:
					var x:=n*.317-.95
					var p:=Vector3(x,.082,_bend(x)+.51*v)
					var q:=Vector3(x+.317,.082,_bend(x+.317)+.51*v)
					rod(p,q,.064,IRON,ALLOY)
					rod(p+Vector3.UP*.049,q+Vector3.UP*.049,.028,BRASS,ALLOY)
		else:
			for i in 8:
				for j in 3:
					if i>3 and rng.randf()<.33:continue
					var x:=i*.59-.61
					var p:=start(Vector3(x,.0,(j-1)*.52+_bend(x)),rng.randf_range(-.035,.035))
					box(.0,.017,.0,.56,.052,.49,vary(tone,.81,1.12),ROCK)
					frame=p
		for v in S:
			for i in 29:
				var x:=rng.randf_range(-.61,4.24)
				var z:float=v*rng.randf_range(1.05,1.69)
				var r:=rng.randf_range(.046,.174)
				_mound(x,z,.02,r,r*.75,vary(tone))
				if i%4==0:
					if mine:jewel(x,r,z,.076,BRASS,VEIN)
					elif style in ["karst","frost","salt","rift","jade"]:
						_growth(Vector3(x,.0,z),rng.randf_range(.14,.41),.064,Color("3eaba8") if style!="rift" else Color("8c3ad1"))
					elif style in ["ash","mesa"]:jewel(x,r,z,.082,Color("e95013"),VEIN)
			if not mine:
				for k in 6:
					var hue:=Color("d74518") if style in ["ash","mesa"] else Color("72bdb3")
					var x:=k*.54-.36
					box(x,.048,.83*v+_bend(x),.38,.032,.076,hue,VEIN)
		return finish()

	func _vault(style:String)->ArrayMesh:
		rng.seed=59491+style.hash()
		var hue:Color=STONE_TONE[style]
		for v in S:
			var x:float=v*3.35
			if style in ["gold","copper"]:
				for z in [-.48,.48]:
					box(x,2.1,z,.46,4.21,.39,BEAM,TIMBER)
					rod(Vector3(x,2.12,z),Vector3(x*.44,4.38,z),.19,OAK,TIMBER)
					for y in [.29,3.54,4.05]:box(x,y,z,.49,.16,.44,IRON,ALLOY)
					box(x*.51,4.33,z,3.39,.33,.41,OAK,TIMBER)
				box(x,4.06,.0,.41,.42,1.61,BEAM,TIMBER)
				for k in 3:box(x*(k+.5)/3.,4.51,0,.92,.16,1.69,vary(OAK),TIMBER)
				rod(Vector3(x*.4,4.24,.44),Vector3(x*.4,3.66,.44),.034,IRON,ALLOY)
				band(x*.4,.44,3.26,.135,.44,Color("f89029"),GLOW,6)
				_mound(x,.0,.0,1.01,1.16,hue)
			else:
				var tip:=Vector3(.0,5.21,.0)
				var bend:=Vector3(x*.93,3.61,.0)
				_crag(Vector3(x,.0,.0),1.08,4.38,Vector2(-v*.38,.0),hue)
				rod(bend,tip,.66,hue,ROCK,7,.55)
				for k in 6:
					var q:=bend.lerp(tip,k/5.)
					_mound(q.x,.0,q.y-.48,.84,1.37,vary(hue))
					var length:=rng.randf_range(.53,1.48)
					var tint:=Color("d74315") if style=="ash" else hue.lightened(.18)
					rod(q,q-Vector3.UP*length,.221,tint,VEIN if style=="ash" else ROCK,5,.0)
				if style in ["karst","frost"]:
					for j in 5:_growth(Vector3(x+.26*(j-2),.0,.72),rng.randf_range(.67,1.66),.194,Color("47e7f2"))
		return finish()

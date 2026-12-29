extends "res://craft24/geometry.gd"

# Side chambers. The origin is the midline of the wall, +Z points into
# the room. Never add a floor obstacle or touch the layout random stream.
const BACKS:=[Vector2i.UP,Vector2i.LEFT]
const LIMIT:=[0,3,6,9]
const MAX_EXTENT:=1.18
const LIP:=.336
const CORBEL:=.456
const HEADROOM:=2.22
var anchors:Array[Dictionary]=[]
var cache:={}
var _blocked:=PackedVector2Array()
var _clearance:=PackedFloat64Array()
var selected:=false
var _ink:Color
var _trim:Color
var _stone:Color
var _style:=""
var _tier:=0

func _reserve(q:Vector2,clearance:float):
	_blocked.append(q)
	_clearance.append(clearance*clearance)

func _clash(q:Vector2)->bool:
	for i in _blocked.size():
		if q.distance_squared_to(_blocked[i])<_clearance[i]:return true
	return false

func _protect(p,pins:Array,lamps:Array):
	_reserve(p.result.start,5.85)
	_reserve(p.result.gate.get_center(),4.7)
	for item in p.result.sites:
		_reserve(item.pos,4.23 if item.key in ["secret","exit","down","relic","boss"] else 2.55)
	for pos in p.result.traps+p.result.enemies:_reserve(pos,2.36)
	# Preserve the real one-tile prop footprints added by Mason._decorate.
	for wall:Rect2 in p.result.walls:
		if wall.size==Vector2.ONE and p.open(Vector2i(wall.get_center().round())):_reserve(wall.get_center(),2.18)
	if p.region_id==12 and p.floor_id==1:
		# Reserve even the last of the four sleepers on first use of q1.
		var supports=preload("res://delves/terraces34.gd").new()
		supports.grade=3
		supports.sides=6
		supports._tunnel_frames(p)
		for rail in supports.sleepers:_reserve(Vector2(rail),4.08)
	for fixture in pins:
		if fixture is Transform3D:
			if fixture!=Transform3D.IDENTITY:_reserve(Vector2(fixture.origin.x,fixture.origin.z),4.02)
	for lamp in lamps:
		if lamp[3]>.69:_reserve(lamp[0],1.59)
	for path in p.routes:
		if path.size()>=7:_reserve(Vector2(path[path.size()/2]),4.06)
	if p.result.layout==p.Vault.ID:_reserve(p.result.start+Vector2.UP*3.67,4.3)

func _candidate(p,tile:Vector2i,back:Vector2i,narrow:bool)->Dictionary:
	var side:=Vector2i(-back.y,back.x)
	var pocket:=tile+back
	var at:=Vector2(tile)+.5*Vector2(back)
	# Require three closed tiles, three open tiles and a clear approach
	# two cells deep. A one-cell pillar or a diagonal turn cannot qualify.
	if p.open(pocket) or p.open(pocket+side) or p.open(pocket-side):return {}
	if narrow:at+=Vector2(side)*.5
	for i in ([0,1] if narrow else [-1,0,1]):
		if not p.open(tile+side*i) or not p.open(tile+side*i-back):return {}
	if _clash(at):return {}
	var wet:bool=p.pools.has(pocket)
	var ridge:bool=(p.mine or p.natural) and not wet
	var rating:=0
	if p.pools.has(pocket+side)==wet and p.pools.has(pocket-side)==wet:rating+=8
	if not p.open(pocket+side*2) and not p.open(pocket-side*2):rating+=4
	var span:=.59 if narrow else 1.
	if not wet and not ridge:
		for offset in [-1,0,1]:
			var block:Vector2i=tile+side*offset
			if (block.x+block.y)%4!=0 and (block.x+block.y)%5!=0:continue
			if offset==0 or (narrow and offset==1):return {}
			span=.48
		rating+=3 if span>.6 else -6
	# Support more bays facing the open rooms than the darkest dead ends.
	if p.open(tile-back*3):rating+=3
	return {"wide":span,"narrow":narrow,"at":at,"tile":tile,"back":back,"wet":wet,"ridge":ridge,"rating":rating}

func select(p,pins:Array,lamps:Array):
	if selected:return
	selected=true
	_protect(p,pins,lamps)
	_style=p.theme
	var candidates:=_find(p,false)
	# Short, two-block recess only where a long gallery has no safe anchor.
	if candidates.is_empty():candidates=_find(p,true)
	candidates.sort_custom(func(a,b):return a.rank>b.rank)
	for spot in candidates:
		var far:=true
		for neighbor in anchors:
			if neighbor.at.distance_squared_to(spot.at)<5.22*5.22:
				far=false
				break
		if far:anchors.append(spot)
		if anchors.size()>=LIMIT[3]:break

func _find(p,narrow:bool)->Array:
	var candidates:=[]
	# Walk the same interior as Plan.open. Strata packs one byte per
	# tile. Row zero and column zero are the uncarvable border.
	var cells:PackedByteArray=p.cells
	var half:int=p.half
	var span:int=p.span
	for row in range(1,span):
		for col in range(1,span):
			var k:=row*span+col
			if cells[k]!=1 or (cells[k-1]==1 and cells[k-span]==1):continue
			var tile:=Vector2i(col-half,row-half)
			var x:=tile.x
			var z:=tile.y
			for back:Vector2i in BACKS:
				if cells[k-1 if back.x else k-span]==1:continue
				var spot:=_candidate(p,tile,back,narrow)
				if spot.is_empty():continue
				var d:float=spot.at.distance_to(p.result.start)
				spot.rank=float(spot.rating)+sin(float(x*31+z*43+p.seed_value))*3.-.119*d
				candidates.append(spot)
	return candidates

# One array mesh per enabled quality for this room. No extra material,
# depth pass or live render updates, no hidden collision layers.
func mesh_for(p,detail:int)->ArrayMesh:
	if detail<=0 or anchors.is_empty():return null
	if cache.has(detail):return cache[detail]
	_tier=detail
	rich=detail==3
	_ink=p.colors[2]
	_stone=p.colors[0]
	_trim=p.colors[1]
	for i in mini(anchors.size(),LIMIT[detail]):
		var a:=anchors[i]
		var q:Vector2=a.at
		var turn:=0. if a.back==Vector2i.UP else PI*.5
		# Local scale only along the wall. Restore unit normals afterwards.
		frame=Transform3D(Basis(U,turn),Vector3(q.x,0.,q.y))
		var first:=_vert.size()
		rng.seed=835117+p.seed_value*71+i*107
		var variant:int=(i+p.floor_id+p.region_id)%3
		var wall_frame:=frame
		# The mid-height rock face bulges .4 m past the masonry datum.
		# Put its artwork on a supported high shelf, clear of head height.
		if a.ridge:
			frame=wall_frame.translated_local(U*1.90+Z*CORBEL)
			box(0,.611,-.31,2.229,.182,.914,_stone,TILE)
			for s:float in S:
				rod(X*s*.726+U*.524-Z*.318,X*s*.726+U*.535+Z*.091,.048,_trim,TILE,5)
		_surround(a.wet,a.ridge,variant)
		_inset(variant)
		var scale_x:float=a.wide
		if a.ridge:
			# Compress only vertically. The top stays below the ceiling.
			for j in range(first,_vert.size()):
				_vert[j].y=frame.origin.y+(_vert[j].y-frame.origin.y)*.689
				_norm[j]=(_norm[j]*Vector3(1.,1./.689,1.)).normalized()
		if scale_x<1.:
			var along:=frame.basis.x
			for j in range(first,_vert.size()):
				var d:=_vert[j]-frame.origin
				_vert[j]+=along*along.dot(d)*(scale_x-1.)
				_norm[j]=(_norm[j]+along*along.dot(_norm[j])*(1./scale_x-1.)).normalized()
		var layer:=_vert.size()-first
		a["span"+str(detail)]=Vector2i(first,layer)
	cache[detail]=finish()
	_vert.clear()
	_tint.clear()
	_norm.clear()
	_uv.clear()
	_idx.clear()
	return cache[detail]

func _arc(c:Vector3,rx:float,ry:float,lo:float,hi:float,r:float,tint:Color,m:int,segments:int):
	var prev:=Vector3.ZERO
	for j in segments+1:
		var phi:=lerpf(lo,hi,j/float(segments))
		var v:=c+Vector3(rx*cos(phi),ry*sin(phi),.0)
		if j:rod(prev,v,r,tint,m,5)
		prev=v

func _surround(wet:bool,ridge:bool,variant:int):
	var timber:=_style in ["mine","wreck","gold"]
	var rim:=vary(OAK if timber else _trim)
	var skin:=WOOD if timber else TILE
	var height:=2.06+.16*variant
	var deep:=_stone.lerp(DARK,.61)
	if wet:
		# An open pool has no back wall. Carry the two lintel feet on
		# low submerged plinths instead of suspending a carving over water.
		box(0,.136,-.151,2.13,.833,.479,_stone.darkened(.25),TILE)
		for s:float in S:box(s*.93,1.046,-.091,.274,2.31,.32,_stone,skin)
	# Stepped mouldings catch the side light above the rock line.
	box(0,1.337,.005,1.81,1.74,.124,deep,skin)
	if ridge:
		for s:float in S:
			var a:=Vector3(s*.985,.641,.044)
			stem([a,a+U*.33,a+U*1.376-X*s*.107,a+U*1.69-X*s*.313],[.156,.128,.119,.043],rim,TILE,6,.077)
	else:
		for s:float in S:
			box(s*.961,height*.5,.021,.212,height,.189,rim,skin)
			for y in [.60,height-.092]:box(s*.961,y,.06,.29,.17,.23,BRONZE if timber else _stone.lightened(.21),skin)
	var apex:=U*(height+.367)+Z*.106
	var bench:=Vector3(0,.587,.066)
	if _tier==3:ashlar(bench,Vector3(1.126,.089,.157),.042,rim,skin)
	else:box(0,bench.y,bench.z,2.25,.178,.314,rim,skin)
	if timber:
		box(0,height+.029,.09,2.286,.217,.223,rim,WOOD)
		for s:float in S:
			rod(Vector3(s*.927,height-.512,.191),Vector3(s*.307,height,.191),.08,BEAM,WOOD)
			if _tier>1:box(s*.963,height+.021,.107,.138,.246,.246,IRON,METAL)
	elif variant==2 and not ridge:
		for s:float in S:rod(Vector3(.999*s,height,.09),apex,.139,rim,TILE,6,.097)
	else:
		_arc(Vector3(.0,height-.095,.112),.94,.462,0.,PI,.126,rim,skin,6 if rich else 4)
		jewel(0,apex.y,.158,.139,_ink,GLASS)
	if _tier>1:
		for s:float in S:
			rod(Vector3(.84*s,.652,.149),Vector3(s*.84,height-.11,.149),.038,BRONZE,METAL)
			if rich:
				for y in [.827,height-.291]:jewel(.846*s,y,.197,.063,BRASS,METAL)

func _rim(p:Vector3,r:float,h:float,c:Color,slot:int):
	var v:=p+U*h
	rod(p,v,r,c,slot,6,r*.75)
	rod(v,v+U*r*2.,r*.75,c.lightened(.26),slot,6,0.)

func _inset(variant:int):
	var c:=Vector3(.0,1.46,.184)
	var rim:=_trim.lightened(.146)
	var shift:=(variant-1)*.052
	match _style:
		"karst":
			# A weathered curtain of flowstone. Broken teeth never reach
			# the lower edge, so a dark seam runs through the relief.
			for i in range(-3,4):
				var x:=.218*i
				var tip:=Vector3(x,2.139+shift,.209)
				var high:=.37+.552*absf(cos(i*.72+variant))
				rod(tip,tip-U*high,.113,rim,TILE,6,.009)
				_rim(Vector3(x,.67,.209),.103,1.095-high,_stone.lightened(.37),TILE)
		"lake":
			var root:=Vector3(.0,.67,.16)
			for i in range(-3,4):
				var p:=root+Vector3(.128*i,.617,.051)
				var end:=p+Vector3(.105*i,.745-.155*absi(i)+shift,.006)
				rod(root,p,.063,BRONZE,TILE,5,.031)
				rod(p,end,.038,_ink,GLASS,5,.016)
				jewel(end.x,end.y,end.z,.08,_ink.lerp(IVORY,.24),GLASS)
				if _tier>1:rod(p+U*.12,end+X*.144-U*.217,.026,_ink,GLASS,4,.006)
		"crystal":
			for i in range(-2,3):
				var root:=Vector3(.169*i,.66,.191)
				var tip:=Vector3(.31*i,1.861-.365*absi(i)+.13*cos(i+variant),.20)
				rod(root,tip,.112,_ink,GLASS,6,.091)
				rod(tip,tip+U*.29+X*.05*i,.091,SNOW,GLASS,6,.0)
		"mine":
			# Miners' pegs with mismatched forged picks.
			box(.0,1.773,.109,1.581,.141,.143,OAK,WOOD)
			for i in range(-1,2):
				var top:=Vector3(.476*i,1.82+shift,.227)
				var tail:=top-U*(.946+.14*i)+X*(shift+.109)
				rod(tail,top,.042,OAK,WOOD,6)
				for s:float in S:
					rod(top,top+X*.223*s-U*(.076+.067*s),.086,IRON.lightened(.23),METAL,5,.015)
				if _tier>1:rod(tail,tail+U*.23,.063,BEAM,WOOD,6)
		"gold":
			var pivot:=c+U*.345
			rod(c-U*.785,pivot,.064,BRONZE,METAL)
			for s:float in S:
				var q:=pivot+X*.453*s+U*shift*s*3.
				var dish:=q-U*.587
				rod(pivot,q,.037,BRASS,METAL)
				for f:float in S:
					rod(q,dish+X*.177*f,.013,IVORY,METAL)
					rod(dish+X*.177*f,dish-U*.121,.039,BRONZE,METAL)
				for i in 2:jewel(dish.x+.061*(i*2-1),dish.y-.015,.19,.077,_ink,METAL)
			jewel(.0,pivot.y,.23,.081,BRASS,METAL)
		"crypt":
			for i in range(-2,3):
				var x:=.311*i
				var h:=1.594-.247*absi(i)+shift
				stem([Vector3(x,.669,.185),Vector3(x,.90,.185),Vector3(x,h,.185),Vector3(x,h+.141,.185)],[.082,.135,.14,.078],rim,TILE,6)
				band(x,.185,h+.124,.112,.057,BRONZE,METAL,6)
				jewel(x,h+.217,.185,.049,_ink,GLASS)
		"bone":
			for s:float in S:
				for j in 3:
					var a:=Vector3(s*(.32+j*.168),.662,.194)
					var b:=a+Vector3(s*.089,.263+j*.226,.023)
					var t:=Vector3(s*.071,1.307+.368*j+shift,.216)
					stem([a,b,b.lerp(t,.52)+U*.119,t],[.108,.085,.065,.008],IVORY,TILE,6)
			box(.0,1.37,.17,.096,1.456,.091,BEAM,WOOD)
		"grove":
			for s:float in S:
				var a:=Vector3(.14*s,.66,.17)
				var t:=Vector3(.632*s,2.06+shift,.20)
				stem([a,a-X*.242*s+U*.59,t-X*.119*s-U*.179,t],[.116,.097,.06,.01],OAK,WOOD,6)
				for j in 4:
					var foot:=Vector3(s*(.12*j-.07),1.238+j*.199,.205)
					var tip:=foot+Vector3(.389*s,-.151+.12*cos(j+variant),.021)
					var mid:=foot.lerp(tip,.5)+Z*.06
					face([foot,mid+U*.118,tip,mid],_ink,GLASS)
					face([foot,mid,tip,mid-U*.106],PINE.lightened(.13),CLOTH)
		"canal":
			for s:float in S:
				var q:=c+X*.384*s-U*(.213+shift)
				_arc(q,.345,.603,0.,PI,.056,rim,TILE,7)
				for i in range(-2,3):
					var end:=q+X*.132*i+U*(.59-.068*i*i)
					rod(Vector3(end.x,.67,end.z),end,.031,BRONZE,METAL,5)
				rod(q-X*.345,q+X*.345,.035,BRASS,METAL)
		"keep":
			for i in range(-1,2):
				var x:=.528*i
				box(x,1.438,.106,.402,1.476,.078,rim,TILE)
				box(x,1.45,.149,.103,1.13,.018,DARK,METAL)
				box(x,1.706,.158,.301,.095,.017,DARK,METAL)
				rod(Vector3(x-.188,2.16,.157),Vector3(x+.188,2.16,.157),.051,BRONZE,METAL)
		"vault":
			for s:float in S:
				var toe:=Vector3(s*.664,.67,.18)
				rod(toe,toe+U*.77,.094,rim,TILE,7)
				rod(toe+U*.77,c+U*.782,.102,rim,TILE,7)
				var p:=c+X*.39*s
				rod(c-U*.494,p,.059,BRASS,METAL,6)
				rod(p,c+U*.497,.059,BRONZE,METAL,6)
			_rim(c-U*.237,.128,.235,_ink,GLASS)
		"shrine":
			for i in range(-2,3):
				var x:=i*.284
				var h:=1.872-absf(i)*.291+shift
				band(x,.175,.674,.086,h-.674,IVORY,CLOTH,7)
				band(x,.175,.674,.133,.118,BRASS,METAL,7)
				rod(Vector3(x,h,.19),Vector3(x+.027,h+.222,.21),.065,_ink,GLASS,6,.0)
		"salt":
			for i in range(-3,4):
				var h:=1.444+.583*cos(i*1.296+variant)
				var x:=i*.219
				box(x,.333+.5*h,.159,.213,h-.666,.162,vary(rim),TILE)
				box(x,h+.043,.162,.219,.086,.201,SNOW,TILE)
				if _tier>1:box(x,h-.137,.244,.175,.036,.018,_ink,GLASS)
		"ember":
			for i in range(-3,4):
				var x:=i*.212
				var h:=1.49+.583*cos(i*.721+shift)
				var a:=Vector3(x,.659,.187)
				rod(a,Vector3(x,h,.187),.104,_stone.darkened(.313),TILE,6)
				rod(Vector3(x,h,.187),Vector3(x,h+.09,.187),.105,_ink,GLASS,6,.087)
				rod(a-X*.076,a-X*.076+U*(h-.657),.014,FIRE,GLASS)
		"rime":
			for i in range(-4,5):
				var x:=i*.177
				var a:=Vector3(x,2.143+shift,.189)
				var q:=a-U*(.875+.361*sin(i*2.68+variant))+X*.051
				rod(a,q,.112,SNOW,GLASS,5,.051)
				rod(q,q-U*.249,.051,_ink,GLASS,5,0.)
		"frost":
			for i in 6:
				var v:=X.rotated(Z,TAU*i/6.+shift)
				rod(c,c+v*.773,.052,rim,GLASS,6,.034)
				for s:float in S:rod(c+v*.399,c+v*.616+v.rotated(Z,PI*.5)*s*.185,.036,_ink,GLASS,5,.013)
			jewel(.0,c.y,.207,.113,SNOW,GLASS)
		"clock","drow","void","wreck":_wheel(c,variant)

func _wheel(c:Vector3,variant:int):
	var stem_count:=8 if _style in ["drow","wreck"] else 12
	var r:=.629
	var turn:=.201*variant
	match _style:
		"drow":
			for i in stem_count:
				var a:=turn+i*TAU/stem_count
				var dir:=X.rotated(Z,a)
				var next:=X.rotated(Z,a+TAU/stem_count)
				rod(c,c+dir*.79,.017,_trim.lerp(SNOW,.277),METAL)
				for j in range(1,4):
					var p:=c+dir*j*.224
					var q:=c+next*j*.224
					var middle:=p.lerp(q,.5)-U*.046
					rod(p,middle,.012,_ink,GLASS,3)
					rod(middle,q,.012,_ink,GLASS,3)
			jewel(0,c.y,.211,.113,_ink,GLASS)
		"wreck":
			_arc(c,r,r,.426,5.906,.078,OAK,WOOD,12)
			for i in stem_count:
				var dir:=X.rotated(Z,TAU*i/stem_count+turn)
				rod(c,c+dir*(.398 if i==0 else .753),.042,BEAM,WOOD,5)
				if rich and i:rod(c+dir*.692,c+dir*.778,.066,BRASS,METAL)
			jewel(.0,c.y,.21,.115,BRONZE,METAL)
		"clock":
			_arc(c,r,r,.0,TAU,.068,BRASS,METAL,12)
			for i in stem_count:
				var dir:=X.rotated(Z,TAU*i/stem_count)
				rod(c+dir*.585,c+dir*(.382 if i%3==0 else .47),.026,IVORY,METAL)
			rod(c,c+U.rotated(Z,turn+.865)*.436,.033,_ink,GLASS)
			rod(c,c-U.rotated(Z,turn-.348)*.363,.038,BRASS,METAL)
			jewel(.0,c.y,.209,.083,BRASS,METAL)
		"void":
			for j in 3:
				var pos:=c+X*.137*(j-1)
				_arc(pos,r-j*.082,r-j*.12,turn+.11*j,TAU-.135+turn-.245*j,.043,_ink if j==2 else BRONZE,METAL,10)
			for s:float in S:rod(c+U*.308*s,c+X*.12,.037,IVORY,GLASS)
			jewel(.12,c.y,.201,.121,_ink,GLASS)

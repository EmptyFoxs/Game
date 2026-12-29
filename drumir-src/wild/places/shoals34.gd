extends "res://craft24/geometry.gd"

# Survey marks are walkable brass inlays. Use the first dry edge around each
# mapped islet, not the port centre nearest in sea coordinates. The north-west
# shoals actually join two harbour beaches. Keep each mark on its seaward side.
const Geo=preload("res://wild/geo.gd")
const Lights=preload("res://wild/places/lights34.gd")
const BEARING=[1,9,1,10,1,4,3,5,3,4]
const SLIP=Color("7ec7b6")
const TIDE=Color("3a746a")
const SAND=Color("e7c98d")
const WINE=Color("b35336")
const MOSS=Color("7c864d")
const WRACK=Color("796534")
const IVORY_BLUE=Color("b8ccd7")
var margins:=[]
var signs:=[]
var active_mark:=-1
var last_tile:=Vector2i(999,999)
var revision:=-1
var preset:=-1

func reset():
	last_tile=Vector2i(999,999)
	active_mark=-1

func _plot(data):
	for i in Geo.ISLETS.size():
		var rock:Vector3=Geo.ISLETS[i]
		var c:Vector2=data.world(Vector2(rock.x,rock.y))
		var d:=axis(i)
		var r:=rock.z*1.2
		while r<rock.z*1.2+7. and data.land(c+d*r):r+=.25
		while r>0. and not data.land(c+d*r):r-=.25
		margins.append(c+d*r)
		signs.append(c+d*(r-3.85))

static func axis(i:int)->Vector2:return Vector2.RIGHT.rotated(TAU*BEARING[i]/12.)

func _part(parent:Node3D,title:String,mat:Material)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=title
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func survey(g,p:Vector2,sailing:bool):
	var w=g.wild
	if signs.is_empty():_plot(w.data)
	var v=w.tales.voyage
	var tile:Vector2i=w.cell(p)
	var q:int=g.detail_quality()
	# During a cell transition the streamer instantiates one neighbour per
	# step. Revisit the perimeter until the last pending tile has arrived.
	if tile!=last_tile or preset!=q or revision!=w.tales.revision or not w.pending.is_empty():
		preset=q
		revision=w.tales.revision
		last_tile=tile if w.pending.is_empty() else Vector2i(999,999)
		for i in signs.size():
			var k:Vector2i=w.cell(signs[i])
			if not w.chunks.has(k):continue
			var parent:Node3D=w.chunks[k].root
			var label:="Islet34_"+str(i)
			var site:=parent.get_node_or_null(label) as MeshInstance3D
			if not site:
				site=_part(parent,label,w.places._material)
				var loc:Vector2=signs[i]
				site.position=g.floor_pos(loc)-parent.position
				site.mesh=get_stamp(i,v.found(i))
				site.set_meta("noted",v.found(i))
			var rim:=site.get_node_or_null("Tide34") as MeshInstance3D
			if q>0 and not rim:
				rim=_part(site,"Tide34",w.places._material)
			if rim:
				rim.visible=q>0
				if q>0 and rim.get_meta("q",-1)!=q:
					rim.mesh=_fringe(w,i,q)
					rim.set_meta("q",q)
		for id in range(21,27):
			var key:="t_beacon"+str(id)
			if not w.objs.has(key):continue
			var parent:Node3D=w.objs[key].node
			var lantern:=parent.get_node_or_null("Signal34") as MeshInstance3D
			if q>0 and not lantern:
				lantern=_part(parent,"Signal34",w.places._material)
				lantern.position.z=-w.places.STEP_BACK
			if lantern:
				lantern.visible=q>0
				var code:=q*1000+Lights.mark(v,id)
				if q>0 and lantern.get_meta("state",-1)!=code:
					lantern.mesh=Lights.new().make(id,v,q)
					lantern.set_meta("state",code)
		active_mark=-1
		for i in signs.size():
			if signs[i].distance_squared_to(Vector2(tile)*48.)<40.*40.:
				active_mark=i
				break
	if sailing or active_mark<0 or v.found(active_mark):return
	var loc:Vector2=signs[active_mark]
	if p.distance_squared_to(loc)>2.34*2.34 or g.hp<=0 or not w.clear(p,loc,.01):return
	var k:Vector2i=w.cell(loc)
	if not w.chunks.has(k):return
	var sign:=w.chunks[k].root.get_node_or_null("Islet34_"+str(active_mark)) as MeshInstance3D
	if not sign:return
	sign.mesh=get_stamp(active_mark,true)
	sign.set_meta("noted",true)
	v.record(active_mark)
	g.ring(loc,1.71,SLIP,.92)
	g.sound.play("rune")
	g.note("Лоция  ·  %d/10  ·  "%v.islets()+v.MARKS[active_mark],3.2)
	w.tales._stamp(false)

func _reset_mesh():
	frame=Transform3D.IDENTITY
	_vert=PackedVector3Array()
	_norm=PackedVector3Array()
	_tint=PackedColorArray()
	_uv=PackedVector2Array()
	_idx=PackedInt32Array()

func get_stamp(id:int,found:bool)->Mesh:
	_reset_mesh()
	var pigment:=SLIP if found else WINE
	# A rose cut from slate, successive petals numbered by brass studs.
	band(0,0,-.211,1.036,.224,DARK,STONE,22)
	ring(0,0,.013,1.036,.079,.892,BRONZE,METAL,22)
	band(0,0,.013,.896,.066,TIDE if found else IRON,METAL,22)
	for j in 10:
		var a:=j*TAU/10.
		var tip:=polar(0,.087,0,.854,a)
		var base:=polar(0,.088,0,.341,a)
		var ridge:=polar(0,.155,0,.522,a)
		for s in S:
			var edge:=polar(0,.087,0,.48,a+s*.225)
			face([tip,ridge,edge],SAND if s==1 else BRONZE,METAL)
			face([base,ridge,edge],IRON,METAL)
		var p:=polar(0,.094,0,.941,a)
		jewel(p.x,p.y,p.z,.068,pigment if j<=id else DARK,GLASS if j<=id else METAL)
	band(0,0,.09,.31,.024,BRASS,METAL,14)
	band(0,0,.114,.272,.023,pigment,GLASS,14)
	# Keep the silhouette etched in the rose itself, including Retro when
	# the entire fringe is absent. The old white pointer still faces water.
	_cameo(id,found)
	var towards:=axis(id)
	var north:=Vector3(towards.x,0,towards.y)
	var side:=north.cross(U)*.113
	var mid:=U*.163+north*.471
	face([mid-side,mid+north*.255,mid+side],IVORY,CLOTH)
	if found:
		ring(0,0,.041,1.128,.047,1.079,SLIP,GLASS,36)
		for i in 3:
			var p:=polar(0,.064,0,1.178,TAU*i/3.)
			jewel(p.x,p.y,p.z,.099,SLIP,GLASS)
	return finish()

func _cameo(id:int,found:bool):
	var hue:=IVORY if found else SAND
	var center:=U*.161
	match id:
		0:
			for j in 3:
				var p:=center+Z*(j-1)*.09
				rod(p-X*.169,p+X*.17,.037,hue,WOOD,5)
			for v in S:rod(center+X*v*.11-Z*.136+U*.032,center+X*v*.11+Z*.136+U*.032,.028,BRONZE,METAL)
		1:
			rod(center-X*.163,center+X*.151,.032,hue,METAL,8,.123)
			band(-.132,0,.15,.045,.037,BRASS,METAL,8)
			rod(center+X*.151,center+X*.17,.126,IVORY,METAL,10)
		2:
			for v in S:
				var tip:Vector3=center+Z*v*.205
				for u in S:
					var edge:Vector3=center+X*u*.133
					face([tip,edge,center+U*.094] if u*v>0 else [edge,tip,center+U*.094],hue if u>0 else SLIP,GLASS)
					rod(tip,edge,.017,BRASS,METAL)
		3:
			rod(center-Z*.117,center+Z*.179,.026,hue,METAL)
			ring(0,-.14,.173,.058,.194,.026,hue,METAL,9)
			rod(center-X*.09-Z*.057,center+X*.09-Z*.057,.019,hue,METAL)
			for v in S:rod(center+Z*.179,center+X*.15*v+Z*.027,.022,hue,METAL)
		4:
			for j in 7:
				var p:=polar(0,.16,0,.165,TAU*j/7.)
				jewel(p.x,p.y,p.z,.05,hue,STONE)
			jewel(0,.177,0,.082,FIRE,GLASS)
		5:
			for v in [-.13,-.044,.044,.13]:
				var n:=.126 if absf(v)>.09 else .176
				rod(center+X*v-Z*n,center+X*v+Z*n,.013,hue,CLOTH)
				rod(center+Z*v-X*n,center+Z*v+X*n,.013,hue,CLOTH)
		6:
			rod(center+Z*.171,center-Z*.184,.034,CORAL,STONE,5,.018)
			for v in S:
				var p:Vector3=center+X*v*.119+Z*.055*v
				rod(center+Z*.117,p,.031,hue,STONE,5,.021)
				rod(p,p-Z*.139,.021,CORAL,STONE,5,.009)
		7:
			for j in 5:
				var tip:=polar(0,.227,0,.201,TAU*j/5.)
				rod(center,tip,.058,hue,GLASS,6,.012)
		8:
			rod(center-Z*.193,center+Z*.193,.029,hue,STONE)
			for v in S:
				for j in 4:
					var p:=center+Z*(j-1.5)*.081
					rod(p,p+X*(.106+.041*sin(j))*v+Z*.047,.024,hue,STONE,5,.011)
		9:
			for j in 3:
				var r:=.198-.053*j
				ring(0,0,.154,r,.197,r-.037,hue,CLOTH,14)

func _fringe(w,i:int,q:int)->Mesh:
	_reset_mesh()
	rng.seed=340451+67*i
	rich=q==3
	var d:=axis(i)
	var tangent:=d.orthogonal()
	var origin:Vector2=signs[i]
	var floor_y:float=w.scenery.elevation(origin)
	var colour:Color=[STONE_GREY,COPPER_DUST,LENS_STONE,IVORY_BLUE,SOOT,SAND,CORAL,SALT,CREAM,BEAM][i]
	# Use actual land tests to track the break. If another beach merges into
	# an edge, omit that section rather than send reeds across the channel.
	for j in range(-9,10):
		var p:Vector2=margins[i]+tangent*j*1.15
		var n:=0
		while n<16 and w.data.land(p):p+=d*.25;n+=1
		while n<36 and not w.data.land(p):p-=d*.25;n+=1
		if n>=36 or not w.inside(p) or not w.data.land(p):continue
		var spot:Vector2=p-d*rng.randf_range(.44,1.05)
		if not w.data.land(spot) or abs(j)<2:continue
		frame=Transform3D(Basis(U,atan2(d.x,d.y)),Vector3(spot.x-origin.x,-floor_y,spot.y-origin.y))
		for k in (3 if rich else 2):
			var h:=rng.randf_range(.093,.284)
			var at:=Vector3(rng.randf_range(-.44,.44),-.031,-.56*k)
			stone(at,Vector3(rng.randf_range(.184,.413),h,.27),vary(colour),STONE,6)
			if q>1 and k==1:
				for t in 4:
					var z:=TAU*t/4.
					var leaf:=Vector3(.26*cos(z),rng.randf_range(.19,.62),.26*sin(z))
					var a:=at+X*.34
					var u:=leaf.cross(U).normalized()*.053
					face([a,a+leaf*.61+u+U*.123,a+leaf,a+leaf*.53-u+U*.109],vary(WRACK if i%2 else MOSS),CLOTH)
	# Ground the remains farther inland. Each shore preserves different
	# tools, cargo, or traces of marine life alongside the compass.
	frame=Transform3D(Basis(U,atan2(d.x,d.y)),Vector3.ZERO)
	for side in S:
		var old:=start(Vector3(side*1.83,0,-.37),side*.33)
		_trace(i,side)
		frame=old
	return finish()

const COPPER_DUST=Color("97513b")
const LENS_STONE=Color("568fa0")
const CORAL=Color("c35848")
const SALT=Color("bebdb1")
const CREAM=Color("e1c591")
func _trace(i:int,s:float):
	match i:
		0:
			for k in 6:
				var x:=(k-2.5)*.253
				box(x,.045,.0,.226,.135,1.38-.108*k,vary(BEAM),WOOD)
				jewel(x,.112,-.19,.042,BRONZE)
			rod(Vector3(-.67,.144,-.23),Vector3(.66,.153,-.196),.065,OAK)
		1:
			for j in 3:
				ring(j*.157-.14,j*.279-.22,.018,.399,.132,.249,COPPER_DUST,METAL,14)
				ring(j*.157-.14,j*.279-.22,.132,.249,.193,.239,BRASS,METAL,14)
		2:
			for j in 8:
				var p:=polar(0,.0,0,.488,j*TAU/8.)
				var top:=p+U*rng.randf_range(.22,.65)
				rod(p,top,.113,LENS_STONE,GLASS,6,.06)
				rod(top,top+U*.13,.06,IVORY_BLUE,GLASS,6,.0)
		3:
			rod(Vector3(.0,.151,-.76),Vector3(.0,.09,.69),.085,IRON,METAL)
			for v in S:
				rod(Vector3(0,.086,.62),Vector3(.47*v,.112,.267),.086,IRON,METAL)
				rod(Vector3(.47*v,.112,.267),Vector3(.397*v,.178,.06),.135,BRONZE,METAL,4,.0)
			ring(0,-.67,.174,.197,.174,.115,BRASS,METAL,14)
		4:
			for k in 5:
				var mid:=polar(0,.09,0,.55,k*TAU/5.)
				stone(mid,Vector3(.251,.211,.307),SOOT,STONE,7)
			for k in 7:jewel(.13*cos(k),.066,.136*sin(k),.127,WINE,GLASS)
		5:
			for j in 6:
				var x:=(j-2.5)*.219
				for signum in S:
					rod(Vector3(x,.074,-.65),Vector3(x+signum*.17,.156,.661),.013,CREAM,CLOTH)
				rod(Vector3(-.71,.074,x),Vector3(.71,.171,x+.099),.013,BEAM,CLOTH)
			for j in 3:jewel(j*.43-.43,.17,.65,.119,IVORY)
		6:
			for j in 6:
				var p:=polar(.0,.0,.0,.537,j*TAU/6.)
				var tip:=p+U*.372
				rod(p,tip,.059,CORAL,STONE,6,.035)
				for v in S:rod(tip-U*.19,tip+X*.147*v+U*rng.randf_range(.04,.25),.036,WINE,STONE,6,.014)
		7:
			for k in 6:
				var p:=polar(0,.03,0,.448,k*TAU/6.)
				var tip:=p+U*.219
				rod(p,tip,.151,SALT,STONE,7,.192)
				rod(tip,tip+U*.201,.192,IVORY_BLUE,GLASS,7,.01)
		8:
			for k in 6:
				var z:=(k-2.5)*.229
				var c:=Vector3(0,.118,z)
				rod(c,c+Vector3(.377*s,.1,.082),.065,CREAM,STONE,6,.043)
				rod(c+Vector3(.377*s,.1,.082),c+Vector3(.531*s,.426,.08),.043,CREAM,STONE,6,.009)
			rod(Vector3(0,.115,-.82),Vector3(0,.121,.73),.091,IVORY,STONE,7)
		9:
			for j in 7:
				var r:=.192+.072*j
				ring(0,0,.134-j*.014,r,.126-j*.014,r+.064,CREAM,CLOTH,16)
				ring(0,0,.126-j*.014,r+.064,.089-j*.014,r+.071,WRACK,CLOTH,16)
			rod(Vector3(.02,.165,.0),Vector3(.63*s,.043,.97),.047,CREAM,CLOTH)

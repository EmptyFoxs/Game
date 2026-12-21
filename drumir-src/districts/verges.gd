extends "res://wild/places/atelier.gd"

# Almost-flat scenery only. Avoid throats of doors, conversation spots and
# the central path so the walkable area stays readable on narrow screens.
const LEAF = 7 # soft vegetation lighting in district.gdshader
var style:String
var accent:Color

func build(region:int,roads:Dictionary)->ArrayMesh:
	var profile:Array=preload("res://districts/patterns.gd").STYLES[region]
	style=profile[0]
	accent=Color(profile[3])
	rng.seed=17758+region*153
	for i in 106:
		var r:=rng.randf_range(6.831,10.731) if i<24 else rng.randf_range(9.053,19.293)
		var a:=i*2.39996323
		var p:=Vector2(sin(a),cos(a))*r
		if not _open(p,roads):continue
		if roads.road==7 and absf(p.x)<1.53:continue
		if roads.road==6:
			if absf(p.y)<2.91 or absf(p.x)<2.11:continue
			if region==21:
				if absf(p.x)<7.32:continue
			elif region==14:
				if absf(absf(p.y)-5.37)>1.:continue
			elif region==24:
				if absf(p.length()-6.17)>2.4:continue
			elif absf(p.x)>4.26:continue
		if i<32 and absf(p.x)<1.569:continue
		var old:=start(Vector3(p.x,0,p.y),-a+rng.randf_range(-.91,.88),rng.randf_range(.653,1.159))
		if region==15:
			_nightcaps(i)
			frame=old
			continue
		if region==7:
			_agave(i)
			frame=old
			continue
		if roads.road==6:
			_rushes(i)
			frame=old
			continue
		match style:
			"grove","garden","pagoda","lodge":_garden(i)
			"spire","chapel","bone","gaol":_stones(i)
			"prism","infernal":_mineral(i)
			"stave":_snow()
			"court","pier","foundry":_deck()
			_:_sand(i)
		frame=old
	return ArrayMesh.new() if _vert.is_empty() else finish()

func _open(p:Vector2,roads:Dictionary)->bool:
	for wall:Rect2 in roads.walls:
		if wall.grow(.457).has_point(p):return false
	for site in roads.sites:
		if site.pos.distance_squared_to(p)<2.646:return false
	return true

func _garden(index:int):
	var flower:=Color("e4738d") if index%2==0 else Color("f5bd55")
	var grass:=Color("69953e").lightened(.041*(index%4))
	for i in 9:
		var p:=Vector3((i-4.)*.132,.009,rng.randf_range(-.136,.174))
		var h:=rng.randf_range(.113,.307)
		var q:=p+Vector3(.191*sin(i*1.918),h,.107*cos(i*1.33))
		face([p-Vector3.RIGHT*.084,q,p+Vector3.RIGHT*.083],grass,LEAF)
		face([p-Vector3.FORWARD*.099,p+Vector3.UP*h,p+Vector3.FORWARD*.074],grass.lightened(.171),LEAF)
		if i%4==2:
			jewel(q.x,q.y,q.z,.061,flower,CLOTH)
			jewel(q.x+.059,q.y+.057,q.z,.047,IVORY,CLOTH)

func _stones(index:int):
	for j in 3:
		var x:=(j-1.)*.407
		var y:=rng.randf_range(.036,.122)
		ring(x,0,-.013,.187,y,.153,STONE_GREY,STONE,5)
		ring(x,0,y,.153,y+.037,0.,SOOT,STONE,5)
	if index%3==0:
		rod(Vector3(-.311,.123,-.1),Vector3(.427,.173,.162),.063,IVORY,STONE,5)
		jewel(.427,.173,.162,.083,IVORY,STONE)

func _mineral(index:int):
	_stones(index)
	for j in 3:
		var p:=Vector3((j-1.)*.143,.047,.061)
		var q:=p+Vector3((j-1.)*.12,.213+(j%2)*.173,0)
		rod(p,q,.106,accent.darkened(.17),GLASS,5,.008)

func _snow():
	for j in 4:
		var x:=(j-1.5)*.352
		var y:=rng.randf_range(.033,.127)
		var z:=rng.randf_range(-.189,.161)
		ring(x,z,-.052,.423,y,.211,SNOW,LEAF,7)
		ring(x,z,y,.211,y+.035,0.,SNOW,LEAF,7)

func _deck():
	for j in 4:
		var p:=Vector3((j-1.5)*.282,.021,.111*sin(j))
		var q:=p+Vector3(.226,.013,.087)
		rod(p,q,.044,vary(OAK),WOOD)
	jewel(.114,.077,0,.068,BRONZE,METAL)

func _sand(index:int):
	for i in 7:
		var p:=Vector3((i-3.)*.126,.006,.034*sin(i))
		var q:=p+Vector3(.137*sin(i*2.1),.213+.093*cos(i*1.32),.157)
		face([p-Vector3.RIGHT*.061,q,p+Vector3.RIGHT*.057],vary(Color("b2965c")),LEAF)
	if index%2==0:jewel(0,.034,0,.187,vary(STONE_GREY),STONE)

func _rushes(index:int):
	for j in 7:
		var p:=Vector3((j-3.)*.081,.009,.111*sin(j))
		var q:=p+Vector3(.136*sin(index+j),.268+.119*sin(j*2.61),.17*sin(index))
		face([p-Vector3.RIGHT*.054,q,p+Vector3.RIGHT*.053],vary(PINE),LEAF)
		if j%3==0:
			rod(p,q,.019,Color("85aa53"),LEAF,4)
			rod(q,q+Vector3.UP*.148,.042,BRONZE,LEAF,4)

func _nightcaps(index:int):
	# Fallen twigs, little fans of indigo fern and lilac mushrooms.
	var p:=Vector3(-.423,.053,-.12)
	var q:=Vector3(.386,.088,.163)
	rod(p,q,.056,SOOT,WOOD,5,.021)
	rod(p.lerp(q,.39),Vector3(.151,.157,-.293),.039,SOOT,WOOD,4,.009)
	for j in 7:
		var a:=(j+.45)*TAU/7
		var tip:=q+Vector3(sin(a)*.289,.194+.116*sin(j*2.447),cos(a)*.289)
		var mid:=tip.lerp(q,.459)+Vector3.UP*.118
		var v:=Vector3(cos(a)*.066,0,-sin(a)*.066)
		face([q,mid+v,tip,mid-v],vary(Color("51458c")),LEAF)
	if index%3==0:return
	for j in 3:
		var x:=.132*j-.316
		var h:=.169-.039*j
		var z:=sin(j*2.64)*.171
		rod(Vector3(x,0,z),Vector3(x,h,z),.031,IVORY,STONE,4)
		ring(x,z,h,h*.786,h*1.533,.044,accent,GLASS,6)
		ring(x,z,h*1.533,.044,h*1.691,0.,IVORY,GLASS,6)

func _agave(index:int):
	# Fan-shaped succulents on low wind-blown banks.
	ring(0,0,-.062,.499,.079,.173,Color("d8a059"),CLOTH,7)
	ring(0,0,.079,.173,.113,0.,Color("eeb875"),CLOTH,7)
	if index%3!=0:return
	for j in 12:
		var a:=j*2.39
		var q:=polar(0,.217+j*.018,0,.416-.023*j,a)
		var mid:=q*.61+Vector3.UP*.049
		var w:=Vector3(cos(a),0,-sin(a))*.081
		face([Vector3.ZERO,mid+w,q,mid-w],vary(Color("62925e")),LEAF)

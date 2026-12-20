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
		var r:=rng.randf_range(5.16,6.261) if i<32 else rng.randf_range(8.053,19.293)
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
		var old:=start(Vector3(p.x,0,p.y),-a)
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

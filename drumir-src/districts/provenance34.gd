extends "res://wild/places/atelier.gd"

# Trade marks made with a local material. Both pieces sit flush in the
# threshold or runner. No new nodes, collision, emissive surfaces or textures.
const TYPES={
	"city":"rose","temple":"rose","ruins":"rose","jade":"lotus",
	"wood":"sprig","steppe":"sprig","dock":"wake","clay":"sun",
	"mine":"pick","ash":"pick","fort":"ward","bones":"ward",
	"ice":"facets","shade":"moon","crystal":"facets"}
const LIVERY={
	"forge":Color("665041"),"temple":Color("b79c76"),"castle":Color("958173"),
	"market":Color("b27643"),"cellar":Color("645954"),"house":Color("ab7141")}
const PATHS={
	"forge":Vector2(1.42,1.96),"temple":Vector2(.0,2.16),"castle":Vector2(.0,2.16),
	"cellar":Vector2(-1.41,1.83),"house":Vector2(0.,-.82),"market":Vector2(1.43,2.14)}

func _diamond(p:Vector3,d:Vector3,w:float,c:Color):
	var arm:=d.normalized().cross(Vector3.UP)*w
	var mid:=p+d*.47
	face([p,mid+arm,p+d,mid-arm],c,TILE)

func _stroke(a:Vector3,b:Vector3,r:float,c:Color):
	var v:=(b-a).normalized().cross(Vector3.UP)*r
	face([a+v,b+v,b-v,a-v],c,METAL)

func _curve(center:Vector3,r:float,a:float,b:float,w:float,c:Color,pieces:int=18):
	for i in pieces:
		var l:=lerpf(a,b,float(i)/pieces)
		var h:=lerpf(a,b,float(i+1)/pieces)
		face([center+polar(0,0,0,r-w,l),center+polar(0,0,0,r+w,l),
			center+polar(0,0,0,r+w,h),center+polar(0,0,0,r-w,h)],c,METAL)

func _inset(id:int,k:String,biome:String,ink:Color,border:Color,body:Color):
	var at:Vector2=PATHS[k]
	var base:=Vector3(at.x,.036 if k in ["castle","temple","house"] else .014,at.y)
	var old:=start(base,id*.088 if k!="forge" else -.35,.79 if k=="house" else 1.)
	var n:=12+2*(id%5)
	var ground:=body.lerp(SOOT,.52)
	var cream:=IVORY.lerp(border,.4)
	var brass:=BRASS.lerp(body,.29)
	var mark:=Vector3(0,.009,0)
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		face([Vector3.ZERO,polar(0,0,0,.59,a),polar(0,0,0,.59,b)],ground.lightened(.023*(i%3)),TILE)
		_diamond(polar(0,.005,0,.509,(b+a)*.5),polar(0,0,0,.065,(b+a)*.5),.057,cream if i%2 else ink)
	_curve(Vector3.UP*.003,.48,0,TAU,.013,brass,n)
	_curve(Vector3.UP*.003,.59,0,TAU,.021,brass,n)
	match TYPES[biome]:
		"wake":
			# The fishermen use a high stern and a single patched sail.
			face([Vector3(-.38,.008,.08),Vector3(-.18,.008,.21),Vector3(.24,.008,.21),Vector3(.37,.008,.08)],brass,WOOD)
			face([Vector3(-.27,.009,.04),Vector3(.065,.009,.04),Vector3(.065,.009,-.36)],cream,CLOTH)
			face([Vector3(.1,.009,.04),Vector3(.31,.009,.04),Vector3(.1,.009,-.26)],ink,CLOTH)
			_stroke(Vector3(-.21,.01,.28),Vector3(.21,.01,.28),.025,cream)
		"sprig":
			_stroke(Vector3(0,.007,.392),Vector3(0,.007,-.28),.016,brass)
			for j in 3:
				for s in S:
					_diamond(Vector3(.026*s,.009,.265-j*.154),Vector3((.26-j*.039)*s,0,-.18),.072,cream if j%2 else ink)
			_diamond(Vector3(0,.01,-.12),Vector3(0,0,-.29),.064,brass)
		"moon":
			_curve(mark,.302,.46,4.8,.046,cream)
			_curve(mark,.21,.53,3.45,.024,brass)
			_diamond(Vector3(-.04,.012,-.31),Vector3(0,0,.38),.099,ink)
		"pick":
			for s in S:
				var pivot:=start(mark+Vector3.UP*.004*s,.69*s)
				_stroke(Vector3(0,0,.399),Vector3(0,0,-.234),.032,brass)
				_curve(Vector3(0,0,.074),.342,2.22,4.06,.055,cream,9)
				frame=pivot
		"ward":
			for s in S:
				_stroke(Vector3(.255*s,.01,-.234),Vector3(.194*s,.01,.141),.036,brass)
				_stroke(Vector3(.194*s,.01,.141),Vector3(.0,.01,.369),.036,brass)
			_stroke(Vector3(-.256,.01,-.238),Vector3(.256,.01,-.238),.034,cream)
			_diamond(Vector3(0,.011,-.186),Vector3(0,0,.421),.092,ink)
		"lotus":
			for j in 5:
				_diamond(Vector3(0,.009+j*.002,.217),polar(0,0,0,.38+.11*sin(j*PI*.25),1.88+j*.631),.091,ink if j%2 else cream)
			_curve(mark,.31,-.89,.89,.025,brass)
		"sun","rose","facets":
			var rays:=6 if TYPES[biome]=="facets" else (10 if TYPES[biome]=="sun" else 8)
			_curve(mark,.109,0,TAU,.032,brass,12)
			for j in rays:
				var p:=polar(0,0,0,1.,j*TAU/rays)
				_diamond(mark+p*.155,p*(.27 if j%2 else .184),.052,cream if j%2 else ink)
	frame=old

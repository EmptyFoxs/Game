extends "res://hunt/animal_art.gd"

# Model -Z is forward. Contacts are sampled from the animated head, tongue,
# beak or hammer. Only the meshes are cached, never the skeleton or clocks.
const HEIGHT:={
	"moth":1.24,"drummer":.81,"lantern":1.21,"jelly":1.17,"blossom":.48,
	"lynx":.714,"bison":.91,"toad":.435,"cobra":.11,"tortoise":.51,
	"owl":1.19,"ray":1.05
}
var _pieces:=[]
var _neck:Node3D
var reach:=0.
var opened:=false

func _part(node:Node3D,slot:String,recipe:Callable)->Node3D:
	return part(node,"Field_"+kind+"_"+slot,recipe,slot=="core")

func setup(c,species:String):
	kind=species
	c._height=HEIGHT[kind]
	c._stride=1.28
	c._trunk=_part(c,"core",_body)
	c._base=Vector3.ZERO
	c._end=Vector3(0,0,-.43)
	if kind in ["lynx","bison","toad","tortoise","drummer"]:_legs(c)
	if kind in ["lynx","bison","toad","tortoise","owl","cobra"]:
		c._head=_part(c._trunk,"head",_head)
		c._strike=c._head
		if kind in ["lynx","cobra","toad"]:
			c._jaw=_part(c._head,"jaw",_jaw)
			c._jaw.position=Vector3(0,-.112,-.061)
		if kind=="cobra":
			_neck=_part(c._trunk,"neck",_neck_piece)
			for s in PAIR:
				var hood:=_part(c._head,"hood"+str(s),_hood.bind(s))
				hood.position=Vector3(.038*s,-.126,.138)
				_pieces.append([s,hood])
		match kind:
			"lynx":c._end=Vector3(.098,-.26,-.279)
			"bison":c._end=Vector3(.104,-.15,-.541)
			"owl":c._end=Vector3(0,-.181,-.478)
			"cobra":c._end=Vector3(.097,-.29,-.364)
	if kind in ["moth","owl","ray"]:
		for s in PAIR:
			_wing_pair(c,s,false)
			if kind=="moth":_wing_pair(c,s,true)
	if kind in ["lynx","bison","ray"]:
		c._tail=_part(c._trunk,"tail",_tail)
		c._tail.position=Vector3(0,.073,.534)
	if kind in ["toad","moth","lantern","blossom","jelly","ray"]:
		c._strike=_part(c._head if kind=="toad" else c._trunk,"sting",_sting)
		var depth:float={"toad":1.,"moth":.624,"lantern":.912,"blossom":.674,"jelly":.943,"ray":.571}[kind]
		c._end=Vector3(0,-.044,-depth)
	match kind:
		"lantern":
			for i in 2:
				_pieces.append(_part(c._trunk,"loop",_loop))
		"blossom","jelly":
			var n:=7 if kind=="blossom" else 8
			for i in n:
				var a:=TAU*i/n
				var leaf:=_part(c._trunk,"fringe",_petal if kind=="blossom" else _tendril)
				leaf.position=Vector3.BACK.rotated(Vector3.UP,a)*(.23 if kind=="blossom" else .36)
				leaf.position.y=.19 if kind=="blossom" else .02
				_pieces.append([a,leaf])
		"drummer":
			for s in PAIR:
				var mallet:=_part(c,"maul",_maul)
				_pieces.append([s,mallet,_part(c,"arm",_arm),_part(c,"arm",_arm)])
				c._strike=mallet
			c._end=Vector3(0,.095,-.566)

func _legs(c):
	var drum:=kind=="drummer"
	c._stride={"lynx":1.57,"bison":1.49,"toad":.91,"drummer":1.26,"tortoise":.84}[kind]
	var width:float={"lynx":.172,"bison":.264,"toad":.273,"drummer":.18,"tortoise":.381}[kind]
	for s in PAIR:
		for i in (1 if drum else 2):
			var z:=.0 if drum else (.365 if i>0 else -.356)
			var hip:=Vector3(width*s,-.027,z*.87)
			var spread:=.34 if kind=="toad" else (.211 if kind=="tortoise" else .049)
			var foot:=Vector3((width+spread)*s,.063 if kind=="toad" else .097,z*1.24)
			var pole:=Vector3(.33*s,.06,-1. if i>0 or drum else 1.)
			if kind in ["toad","tortoise"]:pole=Vector3(s,.24,.51 if i>0 else -.56)
			var thigh:=_part(c,"thigh",_limb.bind(false))
			var calf:=_part(c,"calf",_limb.bind(true))
			var stride:=.5*float((i+int(s>0.))%2)
			c._leg(hip,foot,pole,hip.distance_to(foot)*.548+c._height*.48,stride,thigh,calf,_part(c,"toe",_foot))

func _wing_pair(c,s:float,rear:bool):
	var piece:=_part(c._trunk,"sail"+str(s)+str(rear),_wing.bind(s,rear))
	piece.position=Vector3(s*(.12 if kind=="moth" else .161),.095 if kind!="ray" else .0,.118 if rear else -.073)
	_pieces.append([s,piece,rear])

func _loop():
	_annulus(Vector3.ZERO,Vector3.UP,.62,.035,GOLD,11,.41)
	for i in 4:
		var p:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/4.)
		fang(p*.589,p*.79,.059,GLOW,.61)

func _arm():
	shaft(Vector3.ZERO,Vector3.UP,.065,.092,COAL,.74)
	oval(Vector3.UP,Vector3.ONE*.122,BRASS,.88,.0,6)

func _neck_piece():
	shaft(Vector3.ZERO,Vector3.UP,.153,.132,FERN)
	for i in 5:
		var a:=Vector3(0,.105+.178*i,-.114)
		shaft(a,a+Vector3.UP*.15,.055,.048,GOLD,.5,.11,6)

func animate(c,wind:float,strike:float,sweep:float,walk:float,fall:float):
	var body:Node3D=c._trunk
	var t:float=c._clock
	var idle:=sin(3.49*t)
	var running:float=walk*c._motion
	var alive:=1.-fall
	var cut:=strike*(1.-sweep*2.)
	if kind in ["moth","owl","lantern","ray","jelly"]:
		body.position.y+=alive*(.12*idle+.163*wind-.161*strike)
		body.position.z-=strike*.117
	if kind in ["moth","owl","ray"]:
		var cycle:float=t*{"moth":10.48,"owl":5.28,"ray":3.24}[kind]
		for arm in _pieces:
			var s:float=arm[0]
			var rear:bool=arm[2]
			var angle:=sin(cycle-(.84 if rear else .0))
			if kind=="ray":angle*=.441
			arm[1].rotation=Vector3(.07*idle,.34*s*wind,s*((.127+.658*angle+.69*wind-.432*strike)*alive+.816*fall))
	if c._tail:
		c._tail.rotation=Vector3(.193*idle+.246*wind,.32*sin(4.4*t)+running*.27-.27*cut,.0)
	match kind:
		"lynx":
			body.position.y+=wind*.17+strike*.105
			c._head.position=Vector3(0,.229+.14*wind-.08*strike,-.609-.259*strike)
			c._head.rotation=Vector3(.197*wind+.12*strike,.12*idle+.336*cut,-.164*wind)
			c._jaw.rotation.x=-.021-.548*wind-.147*strike
			for i in [0,2]:
				var leg=c._legs[i]
				var foot:Vector3=leg[7].position+Vector3(.0,.244,-.517)*strike
				leg[7].position=foot
				c._joint(leg[5],leg[6],body.transform*leg[0],foot,leg[2],leg[3])
		"bison":
			c._head.position=Vector3(0,.186-.303*wind+.132*strike,-.566-.218*strike)
			c._head.rotation=Vector3(.071*idle-.424*wind+.182*strike,.189*cut,.18*running)
			if opened:c._head.position.y-=.277
		"tortoise":
			c._head.position=Vector3(0,.047-.096*wind+.11*strike,-.644+.295*wind-.396*strike-.108*float(opened))
			c._head.rotation=Vector3(.067*idle+.33*strike,.216*cut+.154*idle,.0)
			body.rotation.y+=TAU*smoothstep(.0,.31,sweep)
		"toad":
			body.position.y+=.193*strike+.058*absf(running)
			c._head.position=Vector3(0,.085+.049*idle,-.352-.136*strike)
			c._head.rotation.x=.386*wind-.024*strike
			c._jaw.rotation.x=-.044-.608*wind-.456*strike
			c._strike.position=Vector3(0,-.146,-.179)
			c._strike.scale.z=.029+maxf(.63,reach-.81)*strike
			c._strike.rotation=Vector3.ZERO
			if reach>0. and strike>.0:
				# Long-range tongue follows the fixed cast axis, not the bobbing snout.
				c._strike.rotation=(body.basis*c._head.basis).inverse().get_euler()
		"cobra":
			body.position.y=.124+.048*idle
			body.rotation.x*=.26
			c._head.position=Vector3(.146*idle,.988+.224*wind-.158*strike,-.142-.753*strike)
			c._head.rotation=Vector3(.067+.336*wind-.08*strike,.119*idle+.118*cut,-.138*idle)
			c._jaw.rotation.x=-.067-.633*wind-.272*strike
			c._span(_neck,Vector3(0,.42,.04),c._head.position+Vector3.BACK*.086)
			for arm in _pieces:arm[1].rotation.y=arm[0]*(.132+.124*idle+.436*wind-.702*strike)
		"owl":
			c._head.position=Vector3(0,.293+.03*idle-.074*strike,-.198-.49*strike)
			c._head.rotation=Vector3(.167*wind,.24*idle+.228*cut,.07*idle)
		"ray":
			c._strike.position=Vector3(0,.054,-.361-.367*strike)
			c._strike.scale.z=.46+.702*strike+.218*wind
		"moth":
			c._strike.position=Vector3(0,.007,-.416-.241*strike)
			c._strike.rotation=Vector3(-.378-.213*wind+.482*strike,.154*idle+.216*cut,.0)
		"lantern":
			for i in 2:
				var s:=1. if i else -1.
				_pieces[i].position.y=s*(.231+.096*idle+.15*wind)
				_pieces[i].rotation=Vector3(.189*idle,s*1.97*t,s*(.275+.579*wind))
			c._strike.position=Vector3(0,-.247,-.347-.219*strike)
			c._strike.scale.z=.1+.28*wind+.98*strike
		"blossom","jelly":
			var flower:=kind=="blossom"
			for arm in _pieces:
				var a:float=arm[0]
				var pulse:=sin(t*4.3+a*.7)
				var flap:float=(.962+.102*pulse+.46*wind-.71*strike) if flower else (-.319+.277*pulse-.43*wind+.29*strike-.46*float(opened))
				arm[1].basis=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,flap*alive+fall*1.18)
			c._strike.position=Vector3(0,.261 if flower else .0,-.264-.418*strike)
			c._strike.scale.z=.134+.271*wind+.915*strike
			c._strike.rotation.x=(.863 if flower else -1.08)*(1.-strike)
		"drummer":
			for arm in _pieces:
				var s:float=arm[0]
				var hit:=strike*(.944 if s>0. else .42)
				var work:=.084*sin(6.18*t)*s
				var shoulder:Vector3=body.transform*Vector3(.383*s,.328,.021)
				var hand:=Vector3((.439-.256*hit)*s,1.237+work+.44*wind-.181*hit,-.354+.16*wind-.578*hit)
				hand=hand.lerp(shoulder+Vector3(.212*s,-.124,.115),fall)
				c._joint(arm[2],arm[3],shoulder,hand,Vector3(s,.14,-.047),.326)
				arm[1].position=hand
				arm[1].rotation=Vector3(-.461+1.43*wind+.481*hit+work*2.,.479*s-.413*hit,.088*s)

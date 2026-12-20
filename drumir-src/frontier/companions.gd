extends "res://hunt/sculpt.gd"

# Field companions use the same vertex-lit material as the wild fauna. Keep the
# collar, coat, feathers and face in their joint's cached mesh, including in UI.
const Folk=preload("res://frontier/hireling.gd")
const TINT:=[Color("ffae53"),Color("94d7ff"),Color("b3ee8e"),Color("f5d075"),Color("6eebbb"),Color("c8adff"),Color("90d3ff"),Color("9ef5cc"),Color("ffab79")]
const FUR:=[Color("e5742f"),Color("8ca6bc"),Color("aa6443"),Color("d49a48"),Color("76b675"),Color("6b598f")]
const IVORY:=Color("fbe2b5")
const COAL:=Color("302136")
const GOLD:=Color("ffbe54")
var body
var skull
var tail
var limbs:=[]
var actor
var id:int
var clock:=0.
var stride:=0.
var pace:=0.
var burst:=0.
var aid=preload("res://frontier/aid.gd").new()

func _joint(title:String,recipe:Callable,parent=null):
	return part(parent if parent else actor,"Friend%d%s"%[id,title],recipe)

func make(parent:Node,id_:int,shadow=null):
	id=id_
	if id>=6:
		actor=Folk.new()
		parent.add_child(actor)
		actor.setup(["guard","priest","smith"][id-6])
		actor.scale=Vector3.ONE*.94
		actor.rotation.y=PI
	else:
		actor=Node3D.new()
		parent.add_child(actor)
		body=_joint("Coat",coat)
		skull=_joint("Head",head,body)
		tail=_joint("Tail",brush,body)
		skull.position=[Vector3(0,.18,-.37),Vector3(0,.2,-.385),Vector3(0,.45,-.42),Vector3(0,.19,-.345),Vector3(0,.025,-.45),Vector3(0,.205,-.065)][id]
		tail.position=Vector3(0,.055,.36) if id!=5 else Vector3(0,-.165,.08)
		for i in (2 if id==5 else 4):
			var s:float=1. if i%2==0 else -1.
			var leg=_joint("Limb%d"%i,limb.bind(s,i>1),body)
			if id==5:leg.position=Vector3(.138*s,.12,0.)
			else:leg.position=Vector3((.26 if id==4 else .125)*s,-.035,(-.226 if i<2 else .23))
			limbs.append(leg)
		actor.scale=Vector3.ONE*[.94,1.11,1.1,1.,1.04,1.08][id]
	actor.name="Companion%d"%id
	if shadow!=null:
		var contact:=MeshInstance3D.new()
		contact.mesh=shadow
		contact.position.y=.05
		contact.scale=Vector3.ONE*(.77 if id<6 else 1.)
		contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		actor.add_child(contact)
	update(0.,0.)

func coat():
	var c:Color=FUR[id]
	if id==5:
		oval(Vector3.ZERO,Vector3(.207,.276,.184),c,.56)
		oval(Vector3(0,-.064,-.102),Vector3(.158,.204,.11),IVORY,.43)
		for s in [-1.,1.]:
			shaft(Vector3(s*.082,-.24,-.005),Vector3(s*.082,-.316,-.111),.035,.02,GOLD)
	elif id==4:
		oval(Vector3.ZERO,Vector3(.32,.175,.436),IVORY)
		oval(Vector3(0,.072,0),Vector3(.38,.26,.466),Color("256b5d"),.74)
		for i in 7:
			var d:=Vector3(cos(i*TAU/6.),0,sin(i*TAU/6.)) if i<6 else Vector3.ZERO
			oval(Vector3(d.x*.207,.249 if i<6 else .312,d.z*.26),Vector3(.128,.06,.143),c if i<6 else GOLD,.57,.18,6)
	else:
		oval(Vector3.ZERO,Vector3(.217,.219,.423),c,.46)
		oval(Vector3(0,-.085,-.133),Vector3(.186,.164,.302),IVORY,.53)
		var n:=Vector3(0,.382 if id==2 else .157,-.385)
		shaft(Vector3(0,0,-.201),n,.208,.138,c)
		if id==1:
			oval(Vector3(0,.107,-.267),Vector3(.273,.286,.245),c.lightened(.22),.6)
			for s in [-1.,1.]:
				for n1 in 4:
					var base:=Vector3(.16*s,.215-n1*.067,-.258)
					fang(base,base+Vector3(.115*s,.109-n1*.068,.26),.111,c.lightened(n1*.07),.0,.57)
			fang(Vector3(0,.101,-.335),Vector3(0,-.25,-.345),.19,IVORY)
		elif id==2 or id==3:
			for s in [-1.,1.]:
				for i in 5:oval(Vector3(s*(.198-.008*absf(i-2)),.036+.04*(i%2),-.149+i*.073),Vector3(.024,.027,.029),IVORY if id==2 else COAL)
		else:
			for s in [-1.,1.]:
				fang(Vector3(.12*s,.125,-.207),Vector3(.203*s,.01,-.031),.105,c.lightened(.11))
				fang(Vector3(.1*s,0,-.29),Vector3(.117*s,-.32,-.322),.1,IVORY)
	var p:=Vector3(0,0,-.198)
	if id==4:p=Vector3(0,.164,-.37)
	elif id!=5:p=Vector3(0,.173 if id==2 else .055,-.431)
	oval(p,Vector3(.054,.06,.029),GOLD)
	oval(p+Vector3(0,0,-.022),Vector3(.036,.042,.024),TINT[id],.41,.78)

func head():
	var c:Color=FUR[id]
	if id==5:
		oval(Vector3.ZERO,Vector3(.248,.205,.198),c)
		for s in [-1.,1.]:
			fang(Vector3(.151*s,.092,.011),Vector3(.229*s,.291,0),.086,c)
			oval(Vector3(.096*s,.01,-.139),Vector3(.111,.125,.067),IVORY)
			oval(Vector3(.09*s,.027,-.191),Vector3(.073,.075,.032),GOLD,.22,.36)
			oval(Vector3(.091*s,.027,-.213),Vector3(.044,.05,.026),COAL)
			oval(Vector3(.078*s,.051,-.238),Vector3.ONE*.013,IVORY,.3,.7)
		fang(Vector3(0,0,-.203),Vector3(0,-.088,-.257),.043,GOLD)
		return
	oval(Vector3.ZERO,Vector3(.179,.172,.187),c)
	var muzzle:=.093 if id in [3,4] else .187
	if id==4:
		oval(Vector3(0,-.068,-.133),Vector3(.109,.059,.092),IVORY)
		oval(Vector3(0,-.013,-.149),Vector3(.103,.039,.088),Color("a5cc67"))
		for s in [-1.,1.]:
			oval(Vector3(.032*s,-.003,-.227),Vector3(.009,.009,.011),COAL)
			for i in 3:
				oval(Vector3(.148*s,.042,.028-.056*i),Vector3(.034,.025,.025),GOLD)
		return _turtle_eyes()
	oval(Vector3(0,-.051,-.129),Vector3(.123,.089,muzzle),IVORY)
	oval(Vector3(0,-.013,-.119-muzzle),Vector3(.058,.046,.044),COAL)
	if id==1:
		oval(Vector3(0,.063,-.063),Vector3(.20,.144,.16),c,.31)
		for s in [-1.,1.]:
			shaft(Vector3(.045*s,.083,-.145),Vector3(.171*s,.111,-.128),.022,.043,IVORY)
			fang(Vector3(.164*s,-.021,-.064),Vector3(.248*s,-.133,.054),.081,IVORY)
			fang(Vector3(.057*s,-.087,-.248),Vector3(.058*s,-.174,-.256),.025,IVORY)
	if id==3:
		for s in [-1.,1.]:
			for n in 3:
				shaft(Vector3(.056*s,-.078,-.184),Vector3(.252*s,-.04-n*.035,-.228),.007,.004,IVORY)
	for s in [-1.,1.]:
		oval(Vector3(.108*s,.031,-.136),Vector3(.037,.049,.039),COAL)
		oval(Vector3(.113*s,.044,-.17),Vector3(.019,.021,.014),GOLD,.2,.77)
		var e:=Vector3(.102*s,.083,0)
		var tip:=Vector3(.188*s,.359 if id==0 else .297,-.018)
		if id==2:tip=Vector3(.305*s,.207,.013)
		shaft(e,tip,.092,.016,c,.53,0.,7,.66)
		shaft(e+Vector3(0,0,-.048),tip+Vector3(0,-.033,-.018),.057,.009,Color("7c4547"),.53,0.,7,.55)
		if id==3:
			fang(tip-Vector3(0,.084,0),tip+Vector3(.023*s,.069,0),.036,COAL)
			fang(Vector3(.14*s,-.035,.01),Vector3(.213*s,-.16,-.034),.096,IVORY)
		if id==2:
			var fork:=Vector3(s*.106,.338,.075)
			shaft(Vector3(.083*s,.125,.04),fork,.031,.026,GOLD,.4,.14)
			fang(fork,Vector3(.205*s,.566,.148),.031,GOLD,.23)
			fang(fork,Vector3(.156*s,.481,-.061),.028,IVORY,.17)

func _turtle_eyes():
	for s in [-1.,1.]:
		oval(Vector3(.118*s,.061,-.125),Vector3(.046,.061,.044),COAL)
		oval(Vector3(.135*s,.072,-.165),Vector3(.016,.022,.011),GOLD,.25,.43)

func limb(s:float,rear:bool):
	var c:Color=FUR[id]
	if id==5:
		shaft(Vector3.ZERO,Vector3(.38*s,.053,.073),.118,.088,c,.47,0.,7,.48)
		for i in 6:
			var a:=Vector3(.068*s*(i+1),.028,.064)
			var b:=Vector3(s*(.27+i*.103),-.008,.331-.034*i)
			shaft(a,b,.077,.018,IVORY if i%3==0 else c.lightened(i*.039),.63,0.,7,.42)
		return
	if id==4:
		shaft(Vector3.ZERO,Vector3(s*.133,-.201,-.051),.1,.078,c)
		oval(Vector3(s*.134,-.2,-.075),Vector3(.092,.056,.11),c)
		return
	var bend:=Vector3(s*.02,-.214,-.057 if rear else .059)
	var h:=.568 if id==2 else .408
	shaft(Vector3.ZERO,bend,.101,.058,c)
	shaft(bend,Vector3(0,-h,.016),.061,.043,COAL if id in [0,2] else c.darkened(.24))
	oval(Vector3(0,-h,-.04),Vector3(.068,.061,.094),COAL if id in [0,2] else IVORY)

func brush():
	if id==5:
		for s in [-1.,0.,1.]:
			shaft(Vector3.ZERO,Vector3(.16*s,-.166,.295),.076,.057,FUR[id],.52,0.,6,.37)
		return
	if id==1:
		shaft(Vector3.ZERO,Vector3(0,-.219,.32),.103,.135,FUR[id])
		fang(Vector3(0,-.192,.281),Vector3(0,-.33,.638),.141,FUR[id].darkened(.31))
		return
	if id==3:
		shaft(Vector3.ZERO,Vector3(0,.081,.181),.075,.068,FUR[id])
		oval(Vector3(0,.079,.17),Vector3(.063,.061,.069),COAL)
		return
	if id>=2:
		fang(Vector3.ZERO,Vector3(0,.095,.211),.083,IVORY if id==2 else FUR[id])
		return
	var tip:=Vector3(0,-.085,.448)
	shaft(Vector3.ZERO,tip,.083,.15,FUR[id])
	fang(tip*.82,Vector3(0,.076,.718),.146,IVORY)

func update(dt:float,dist:float):
	clock+=dt
	aid.update(dt)
	burst=maxf(0.,burst-dt)
	var lift:=sin(PI*burst/.49)
	if id>=6:
		actor.walking(dist>.0005)
		actor.action=burst
		actor.rotation.x=-lift*.19
		return
	pace=move_toward(pace,1. if dist>.0005 else 0.,dt*8.)
	stride=fposmod(stride+dist*4.1,TAU)
	body.position.y=[.503,.503,.666,.503,.29,1.44][id]+.013*sin(clock*2.8)+.036*pace*absf(sin(stride))+.198*lift
	body.rotation.x=-.21*lift
	skull.rotation.y=.19*sin(clock*2.)*(1.-pace)
	skull.rotation.x=.053*sin(clock*3.4)+.21*lift
	tail.rotation.y=sin(clock*5.)*.33
	for i in limbs.size():
		var phase:=sin(stride+PI*int(i in [1,2]))*pace
		if id==5:
			if i==0:body.position.y+=sin(clock*7.)*.063
			limbs[i].rotation.z=(1. if i==0 else -1.)*sin(clock*7.)*.73
		else:
			limbs[i].rotation.x=phase*.63
			limbs[i].position.y=-.035+.057*maxf(0.,cos(stride+PI*int(i in [1,2])))*pace

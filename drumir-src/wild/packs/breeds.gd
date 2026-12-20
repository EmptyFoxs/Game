extends "res://hunt/sculpt.gd"

# One cached surface per native breed. Horns, ore, plumage, saddleback fins
# and insignia are bound to the animal or the gnoll's moving chest.
const Ranges=preload("res://wild/packs/ranges.gd")
const GOLD:=Color("bd8045")
const IRON:=Color("483a4a")
const HORN:=Color("f0d9a8")
const LEAF:=Color("4b964a")
const WOOD:=Color("794332")
const PAIR:=[-1.,1.]

func dress(f:Dictionary):
	var i:int=f.pack.region
	var row:Array=Ranges.DENIZENS[i]
	var art_key:="Territory"+str(i)
	var recipe:=_crest.bind(i,row[7],Color(row[8]))
	var c=f.node.creature
	if c:
		var ornament:=part(c._trunk,art_key,recipe)
		c._surfaces.append(ornament)
		return
	var rig:Skeleton3D=f.node._rig
	var anchor:=BoneAttachment3D.new()
	rig.add_child(anchor)
	anchor.bone_name="chest"
	var badge:=part(anchor,art_key,recipe)
	badge.transform=rig.get_bone_global_rest(anchor.bone_idx).affine_inverse()

func _ring(at:Vector3,r:float,tint:Color,tilt:float,spokes:int):
	for j in spokes:
		var a:=Vector3.RIGHT.rotated(Vector3.BACK,j*TAU/spokes).rotated(Vector3.RIGHT,tilt)
		var b:=Vector3.RIGHT.rotated(Vector3.BACK,(j+1)*TAU/spokes).rotated(Vector3.RIGHT,tilt)
		shaft(at+a*r,at+b*r,.023,.023,tint,.77,.38,5)
		if j%2==0:fang(at+a*(r-.052),at+a*(r+.114),.042,GOLD,.18)

func _crest(i:int,form:String,tint:Color):
	match form:
		"sun":
			var p:=Vector3(0,.31,.227) if i==0 else (Vector3(0,.47,.22) if i==18 else Vector3(0,.325,.264))
			_ring(p,.317 if i==0 else .614,tint,-.28,10 if i==0 else 14)
			if i==18:oval(p,Vector3(.18,.21,.13),tint,.74,.5,7)
		"pick":
			var hand:=Vector3(-.379,1.108,.23) if i==1 else Vector3(-.369,-.1,.29)
			var head:=hand+Vector3(.87,1.025,.03)
			shaft(hand,head,.054,.044,WOOD,.46)
			shaft(head-Vector3(.192,-.158,0),head+Vector3(.192,-.158,0),.077,.074,IRON,.8)
			oval(head,Vector3.ONE*.091,tint,.8,.17,6)
			for s in PAIR:
				fang(head+Vector3(.163*s,-.125*s,0),head+Vector3(.31*s-.08,-.273*s-.068,0),.072,HORN,.0,.76)
		"bones":
			for s in PAIR:
				var p:=Vector3(.249*s,1.51,.0) if i==2 else Vector3(.229*s,.149,.091)
				var q:=p+Vector3(.23*s,.112,.083)
				var r:=q+Vector3(.15*s,.386,.046)
				shaft(p,q,.114,.08,IRON,.81)
				shaft(q,r,.078,.051,HORN,.53)
				fang(r,r+Vector3(-.123*s,.146,-.111),.06,tint,.33)
				for j in 3:
					var a:=q+Vector3(.013*s,-.051,.092*j)
					fang(a,a+Vector3(.104*s,.227-j*.044,.021),.053,HORN,.16)
		"bough":
			for s in PAIR:
				var p:=Vector3(.145*s,.302 if i==4 else .46,.126)
				var q:=p+Vector3(.271*s,.329,.104)
				shaft(p,q,.052,.032,WOOD)
				for j in 3:
					var tip:=q+Vector3((.197-.115*j)*s,.061+j*.127,.129*(j-1))
					shaft(q,tip,.034,.015,WOOD)
					oval(tip,Vector3(.082,.149,.068),LEAF if j==1 else tint,.67,.12,6,.317)
					oval(tip-Vector3.UP*.122,Vector3.ONE*.045,Color("ffc288"),.4,.62,6)
		"quiver":
			var p:=Vector3(.15,1.04,.23)
			var q:=Vector3(.299,1.807,.341)
			shaft(p,q,.118,.137,WOOD,.56)
			for j in 4:
				var start:=q+Vector3(.071*(j-1.5),0.,0.)
				var tip:=start+Vector3(.089*j,.326+.062*(j%2),0.)
				shaft(start,tip,.017,.014,HORN,.51,0.,5)
				fang(start.lerp(tip,.42),tip,.043,tint,.26)
		"bloom":
			for j in 4:
				var p:=Vector3((.215 if j%2 else -.215),.32 if i==6 else .217,.28*(j/2)+.066)
				var q:=p+Vector3(.025,.127+.059*(j%3),.025)
				shaft(p,q,.044,.035,HORN)
				oval(q,Vector3(.167,.089,.144),tint,.48,.27,8)
				oval(q+Vector3.UP*.07,Vector3.ONE*.036,HORN,.32,.58,5)
		"quills":
			for s in PAIR:
				for j in 5:
					var p:=Vector3(.128*s,.206,.097*j-.247)
					if i==7:p+=Vector3(.192*s,.183,-.061)
					if i==31:p+=Vector3(.126*s,.094,-.083)
					var q:=p+Vector3(s*(.172+.044*(j%2)),.366-.037*j,.172)
					fang(p,q,.083,IRON,.0,.47)
					fang(p.lerp(q,.46),q+Vector3(.066*s,.061,.02),.056,tint,.26,.54)
		"salt":
			for side in PAIR:
				for j in 3:
					var p:=Vector3((.101+.069*j)*side,.258,.109*j-.074)
					if i==29:p.y=.482
					var q:=p+Vector3((.072+.051*j)*side,.411-j*.076,.082*j)
					shaft(p,q,.096,.061,tint.darkened(.32),.93,.18,5)
					fang(q-Vector3.UP*.06,q+Vector3.UP*.151,.07,tint,.56,.98,5)
		"spurs":
			for j in 4:
				var p:=Vector3(0,.192,.146*j-.227)
				if i==22:p.y=.573
				if i==10:p.y=.212
				if i==21:p.y=.112
				for s in PAIR:
					var q:=p+Vector3(s*(.414-.047*j),.354-.036*j,.174)
					fang(p,q,.077,IRON,.07,.79)
					fang(p.lerp(q,.56),q+Vector3(.059*s,.03,.03),.063,tint,.42,.65)
		"halo","dial":
			var center:=Vector3(0,.07,.427)
			_ring(center,.771,tint,.083,12)
			if form=="dial":
				shaft(center,center+Vector3(.42,.34,.0),.065,.032,tint,.83,.36)
				shaft(center,center+Vector3(-.437,.01,.0),.059,.022,tint,.83,.31)
			else:
				for s in PAIR:fang(Vector3(s*.154,.24,.131),Vector3(s*.668,.523,.319),.074,tint,.25)
		"coral":
			for s in PAIR:
				var p:=Vector3(.211*s,.049,.126)
				var q:=p+Vector3(.416*s,.243,.197)
				shaft(p,q,.092,.067,tint)
				for j in 3:
					var a:=p.lerp(q,.63+j*.173)
					var b:=a+Vector3(.072*s,.233+.052*j,-.128*(j-1))
					shaft(a,b,.048,.039,tint)
					oval(b,Vector3.ONE*.056,HORN,.29,.46,6)
		"standard":
			for s in PAIR:
				var a:=Vector3(.2*s,1.117,.19)
				var b:=a+Vector3(.281*s,1.065,.0)
				shaft(a,b,.037,.021,GOLD)
				fang(b,b+Vector3(0,.183,0),.049,tint,.46)
				for j in 3:
					var p:=b-Vector3.UP*(.072+.072*j)
					shaft(p,p+Vector3((.342-.058*j)*s,-.041,.078),.055,.046,tint if j!=1 else IRON,.42,0.,5)
		"diadem":
			var c:=Vector3(0,.24,-.173)
			if i==33:c+=Vector3(0,.495,-.301)
			if i==35:c+=Vector3(0,.471,-.072)
			for j in 5:
				var p:=c+Vector3(.091*(j-2),.0,.022*absf(j-2))
				shaft(p,p+Vector3(.022*(j-2),.088,0),.062,.071,GOLD,.76)
				fang(p+Vector3.UP*.056,p+Vector3(.056*(j-2),.294-.04*absf(j-2),0),.073,tint,.42)

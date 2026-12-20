extends "res://hunt/sculpt.gd"

# Each beast has its own articulated decoration in trunk space. The orbit
# is a single mesh, kept outside the animated skeleton so it stays level.
const GOLD:=Color("e4ab53")
const BLACK:=Color("212334")
const WHITE:=Color("ffefc9")

func equip(f:Dictionary,i:int,tint:Color):
	var body=f.node.creature._trunk
	part(body,"Titan"+str(i),armor.bind(i,tint))
	var orbit:=part(f.node,"Crown"+str(i),fragments.bind(i,tint))
	orbit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.eclipse.crown=orbit

func armor(i:int,light:Color):
	for signum in [-1.,1.]:
		var s:=float(signum)
		match i:
			0: # A stag carrying two saplings on its back.
				var start:=Vector3(.19*s,.08,.23)
				var end:=start+Vector3(.44*s,.86,.22)
				shaft(start,end,.085,.028,BLACK,.43)
				for b in 4:
					var root:=start.lerp(end,.33+b*.17)
					var twig:=root+Vector3(s*(.37-.054*b),.19,(-.19 if b%2 else .22))
					shaft(root,twig,.045,.019,GOLD,.21)
					fang(twig,twig+Vector3(.092*s,.22,.06),.064,light,.93)
					oval(twig+Vector3(0,-.046,0),Vector3(.045,.075,.045),light,.3,.66,5)
			1: # A double crest of folded, ribbed carapace.
				for j in 5:
					var foot:=Vector3(.26*s,.16,.35-.148*j)
					var blade:=foot+Vector3((.3+.047*j)*s,.48-.043*j,.19)
					fang(foot,blade,.148,BLACK,.0,.77)
					shaft(foot+Vector3(0,.045,-.065),blade,.042,.019,GOLD)
					fang(blade,blade+(blade-foot)*.43,.065,light,.96)
			2: # Ice crystals grow out from the mane.
				for j in 7:
					var base:=Vector3(.23*s,.13,.29-.11*j)
					var spike:=base+Vector3(s*(.25+.028*j),.34+.067*j,.42)
					fang(base,spike,.103,light,.42,.94,5)
					fang(base+Vector3(.034*s,.036,.051),spike,.052,WHITE,.8,.79,4)
			3: # Obsidian shoulder vents with a brass chimney ring.
				var anchor:=Vector3(.41*s,.25,.01)
				var top:=anchor+Vector3(.48*s,.88,.24)
				shaft(anchor,top,.27,.175,BLACK,.91,0.,8)
				for step in [.37,.65,.94]:
					shaft(anchor.lerp(top,step-.05),anchor.lerp(top,step+.04),.241,.224,GOLD,.45,.05,8)
				for j in 4:
					var p:=top+Vector3(sin(j*PI*.5),0,cos(j*PI*.5))*.09
					fang(p,p+Vector3(.107*s,.27+j*.04,.1),.091,light,.9,.8,5)

func fragments(i:int,light:Color):
	for j in 6+i:
		var a:=TAU*j/(6+i)
		var direction:=Vector3(cos(a),0,sin(a))
		var p:=direction*(1.33 if i!=3 else 1.53)+Vector3.UP*sin(a*3.)*.17
		fang(p,p+Vector3.UP*.18,.083,light,.97,.47,4)
		fang(p,p-Vector3.UP*.18,.083,light,.69,.47,4)
		var v:=direction.cross(Vector3.UP)
		shaft(p+v*.11,p+v*.34,.033,.01,GOLD,.4,.59,5)

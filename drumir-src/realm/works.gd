extends RefCounted

# The extra works sit behind the yard's existing footprints. New defences
# never block a route between the gate, the blacksmith and the steward.
static func build(a,t:Array,s:float,col:Color,width:float):
	for flank in [-1.,1.]:
		for i in t[0]:
			var x:float=flank*(width+.95+i*1.61)
			for j in 4:
				a.box(x,.41+j*.73,-.53,1.61,.695,.57,a.vary(a.STONE_GREY))
			a.box(x,3.,-.53,1.63,.22,.68,a.BEAM,a.WOOD)
			for n in [-1,1]:a.box(x+.43*n,3.38,-.54,.51,.7,.61,a.STONE_GREY)
		if t[1]>0:
			var x:float=flank*(width+6.55)
			var height:float=3.5+t[1]*.64
			a.ring(x,-.34,0.,1.13,height,.88,a.STONE_GREY)
			a.band(x,-.34,height,1.17,.35,a.BEAM,a.WOOD)
			a.ring(x,-.34,height+1.42,1.61,height+2.68,.05,col,a.TILE,8)
			for n in 5:
				var at:Vector3=a.polar(x,height,-.34,.91,n*TAU/5.)
				a.rod(at,at+Vector3.UP*1.61,.069,a.OAK)
			a.jewel(x,height+2.78,-.34,.12,a.BRASS)
	for i in t[2]:
		var forge_x:float=s*5.9+(i-1)*.71
		a.rod(Vector3(forge_x,.78,-11.74),Vector3(forge_x,2.16,-11.74),.09,a.IRON,a.METAL,5,.015)
		a.box(forge_x,1.26,-11.75,.45,.08,.08,a.BRASS,a.METAL)
	for i in t[3]:
		var flask_x:float=-s*5.5+(i-1)*.55
		a.band(flask_x,-8.25,1.43,.15,.46,Color("6fe7cc"),a.LIGHT)
		a.band(flask_x,-8.25,1.91,.08,.22,a.BRASS,a.METAL)
	for i in t[4]:
		var x:float=s*5.9+(i-1)*.71
		a.band(x,-12.85,1.62,.32,1.54,col,a.CLOTH,8)
		a.band(x,-12.85,3.15,.32,.12,a.BRASS,a.METAL)
	if t[5]>0:
		for j in 8:
			a.box((j-3.5)*.21,.046,-13.26,.151,.091,1.83,a.IRON,a.METAL)
		for j in [-1.,1.]:
			a.box(0.,.052,-13.26+j*.83,1.92,.14,.13,a.BRONZE,a.METAL)
			for n in t[5]:a.jewel(j,.115,-13.26+(n-1)*.52,.096,Color("90d9f7"),a.LIGHT)

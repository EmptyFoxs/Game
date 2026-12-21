extends "stand.gd"
# Full world.step, with three moving, attacking knights. Actors retain their
# knockback, animation, recovery time, hit stop and separation. No manual dodge.
# Each row holds the path and the two global skill IDs from labels.json.
const SETS=[
	[[0, 0, 12], [0, 14, 1], [0, 14, 22], [1, 14, 1], [1, 22, 14], [6, 14, 1], [6, 14, 22], [7, 14, 1], [7, 14, 22], [7, 22, 14]],
	[[2, 2, 26], [2, 8, 24], [2, 9, 2], [2, 9, 16], [2, 25, 26], [3, 2, 26], [3, 3, 2], [3, 8, 24], [8, 2, 26], [8, 3, 16], [8, 8, 3], [8, 25, 26], [9, 2, 26], [9, 3, 2], [9, 8, 24]],
	[[4, 5, 28], [4, 28, 5], [5, 5, 20], [5, 28, 5], [10, 5, 28], [10, 28, 5], [11, 5, 28], [11, 28, 18], [11, 28, 20]]
]

func moving(branch:int,a:int,b:int,pose:int,traits:Array):
	layout(1)
	var pts:Array=[
		CLUSTER,
		[CLUSTER[0],Vector3(-2.3,0,-3.2),Vector3(2.3,0,-3.2)],
		[Vector3(0,0,-4.5),Vector3(-1.5,0,-5),Vector3(1.5,0,-5)],
		[Vector3(.55,0,-1.4),Vector3(-1.55,0,-1.8),Vector3(2.2,0,-1.2)],
		[Vector3(0,0,-2),Vector3(-2.7,0,-1.1),Vector3(2.7,0,-1.1)]
	][pose]
	rewind(branch,a,b,1,traits)
	for i in 3:
		g.foes[i].node.position=pts[i]
	g.grace=0.
	g.invulnerable=0.
	g.arrows.clear()
	g.impact_time=0.
	var dh:=sumhp()
	var stunned:=0.
	var delay:=0.
	var dt:=1./60.
	var ticks:=0
	var shots:=0
	var damage:=0
	var casts:=[0,0]
	while g.elapsed<20. and g.hp>0 and g.page=="" and ticks<2500:
		ticks+=1
		if g.powder_cd<=0. and g.powder_mark.is_empty():g.action(5,Vector2.UP)
		if g.elapsed>=3. and g.ghost==null and g.cooldown[3]<=0.:g.action(3,Vector2.UP)
		if g.elapsed>=delay:
			for slot in 2:
				if p.cd[slot]<=0. and g.mana>=p.cost(slot) and p.cast(slot):
					casts[slot]+=1
					delay=g.elapsed+.25
					break
		var secs:float=g.elapsed
		var hp:float=g.hp
		g.step(dt)
		if g.hp<hp: shots+=1
		for f in g.foes:
			if f.stun>0:stunned+=g.elapsed-secs
		damage=dh-sumhp()
	var ids=[p.skill_id(0),p.skill_id(1)]
	var r={"pose":pose,"branch":p.active(),"ids":ids,"dps":damage/g.elapsed,"loss":g.max_hp-g.hp,"hits":shots,"sec":g.elapsed,"stun":stunned,"casts":casts,"ticks":ticks,"left":g.hp,"page":g.page}
	out.store_line(JSON.stringify(r))
	g.dismiss()
	await process_frame
func go():
	await setup()
	out=FileAccess.open(location,FileAccess.WRITE)
	var configs=SETS[job].duplicate(true)
	if OS.get_cmdline_user_args().has("reverse"):configs.reverse()
	for row in configs:
		for branch in 4:
			p.selected=branch
			if p.active()!=row[0]:continue
			var ids:=[]
			for i in 10:ids.append(p.id_for(i))
			var a:=ids.find(int(row[1]))
			var b:=ids.find(int(row[2]))
			assert(a>=0 and b>=0)
			for pose in (range(4,-1,-1) if OS.get_cmdline_user_args().has("reverse") else range(5)):await moving(branch,a,b,pose,[2,3 if job==1 else 4])
			out.flush()
	out.close()
	g.free()
	print("done")
	quit()

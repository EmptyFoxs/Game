extends "mercy30.gd"

func get_to(site:int):
	await approach(site)
	await press("wander28_back")
	if w.danger():clear_pursuit()
	await camp_here()

func pick(i:int):
	await press("wander28_vows")
	await press("wander28_vow_read"+str(i))

func personal(i:int,choice:int):
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(5)
	var c=g.trail.company
	var v=c.vows
	g.trail.index=12
	if choice==1:g.trail.decisions[5]=1
	c.party=[i] if i==1 else [i,1]
	c.requests[i]=3
	var old_requests:Array=c.requests.duplicate()
	var old_party:Array=c.party.duplicate()
	var base_delay:float=c._seconds(g.trail,i)
	var first:int=v.START[i]
	var dest:int=v.DEST[i][choice]
	await get_to(first)
	await pick(i)
	verify(c.vows.selected==i,"personal story opens "+str(i))
	verify(c.embers.cast.members.has(i),"speaker at fire "+str(i))
	if i==1:
		verify(v._lines(a,i)[0].begins_with("[")==(choice==0),"Mel keeps the correct voice state")
	await press("wander28_vow_choice%d_%d"%[i,choice])
	verify(v.progress[i]==1 and v.choices[i]==choice,"chosen route is saved")
	var left:=i==4 and choice==1
	verify(v.absent(i)==left and c.has(i)!=left,"departure belongs to the chosen signal")
	await pick(i)
	g.command("wander28_vow_continue%d_1"%i)
	verify(v.progress[i]==1,"wrong place cannot finish fieldwork")
	await press("wander28_back")
	await press("wander28_back")
	await press("wander28_back")
	await transfer_back()
	if not failures.is_empty():return
	c=g.trail.company
	v=c.vows
	verify(v.progress[i]==1 and v.choices[i]==choice,"route across DR28")
	if left:
		g.command("trail_map")
		await press("company23")
		await press("company23_view4")
		g.command("company23_add4")
		verify(not c.has(4) and v.absent(4),"deserter cannot be recruited remotely")
		await press("company23_back")
		g.command("trail_back")
	await get_to(dest)
	await pick(i)
	await press("wander28_vow_continue%d_1"%i)
	verify(v.progress[i]==2 and not v.absent(i),"fieldwork or reconciliation")
	if left:verify(not c.has(4) and c.party==[1],"reconciliation leaves selection to player")
	await press("wander28_back")
	await get_to(first)
	await pick(i)
	await press("wander28_vow_continue%d_2"%i)
	verify(v.progress[i]==3 and not v.item(i).is_empty(),"a new tool belongs to the ally")
	verify(v.brisk(i)==(choice==0) and v.spare(i)==(choice==1),"distinct improvements")
	verify(is_equal_approx(c._seconds(g.trail,i),base_delay*(.9 if choice==0 else 1.)),"tool alters actual support delay")
	verify(c.requests==old_requests and c.party==(old_party if not left else [1]),"previous promises and ordered slots survive")
	await pick(i)
	g.command("wander28_vow_continue%d_2"%i)
	verify(v.progress[i]==3,"cannot claim a second time")
	await press("wander28_back")
	await press("wander28_back")
	await press("wander28_back")
	await transfer_back()
	c=g.trail.company
	verify(c.vows.progress[i]==3 and c.vows.item(i)==v.item(i),"tool and ending across reload")

func run():
	for i in 5:
		for choice in 2:
			root.size=Vector2i(640,360) if choice==0 else Vector2i(2400,1080)
			path="user://vows30_%d_%d_%d.cfg"%[i,choice,Time.get_ticks_usec()]
			await start()
			await personal(i,choice)
			await finish()
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if not failures.is_empty():break
		if not failures.is_empty():break
	print("VOWS30 ",checks," checks, ",steps," ticks, failures ",failures)
	quit(int(not failures.is_empty()))

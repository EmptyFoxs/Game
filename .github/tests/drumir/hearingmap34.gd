extends "witness34.gd"

# The fixtures supply earlier books and an entry into a district. Inside,
# the real hero walks to moving witnesses using the touch HUD.
var visited_districts:={}
var proofs:=0
func meeting(i:int,side:int):
	var s=g.saga
	s.fresh()
	for j in i:s.answers.append(side if s.scene(j)[0]=="vow" else -1)
	s.paid=i
	s._prepare()
	s.active=true
	s.tracing=s.trace_goal(i)[0]=="meet"
	var region:int=s.goal()[1]
	l.enter(region,"city")
	if i==254:
		var job=s.witness.Wall254
		var site:String=job.SITES[1]
		s.signal_event("meet",region,s.speaker())
		if not ok(region==34 and s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()=="castle","the roll call belongs to the castle"):return
		await venue("castle")
		if not ok(l.saga_site()==site and l.sites.has(site) and not s.trace_count,"find the horns in the castle"):return
		await revisit(site)
		if not ok(job.stage(s,job.TRACE)==1 and not s.ready() and not s.accounts.told.has(i),"inspect the two horns before taking a side"):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		s.signal_event("meet",region,s.speaker())
		if not ok(not s.ready() and not s.witness.history.has(job.TRACE) and job.stage(s,job.TRACE)==1 and not s.accounts.live(s),"no testimony from an ordinary conversation after reload"):return
		await venue("exit")
		if not ok(l.kind=="city" and l.saga_site()=="castle" and not s.ready(),"leave without losing the pending roll call"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i in [232,235,241,244,257,260,261,265,268]:
		var job=s.witness.Kids232 if i==232 else s.witness.Bench235 if i==235 else s.witness.Bear241 if i==241 else s.witness.Debt244 if i==244 else s.witness.Shard257 if i==257 else s.witness.Letter260 if i==260 else s.witness.Tanya261 if i==261 else s.witness.Key265 if i==265 else s.witness.Line268
		s.signal_event("meet",region,s.speaker())
		if not ok(region==job.REGION and s.tracing==(i in [244,260,268]) and not s.accounts.live(s) and not s.ready() and l.saga_site()=="companion" and l.visitor==s.speaker(),"find the actual speaker on the square"):return
		await revisit("companion")
		var key:int=job.TRACE if i in [244,260,268] else job.KEY
		if not ok(job.stage(s,key)==1 and not s.ready() and not s.witness.history.has(key),"a conversation cannot complete the work"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==228:
		var job=s.witness.Tribute228
		s.signal_event("meet",region,s.speaker())
		if not ok(region==12 and s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()==job.SITES[3] and l.visitor!="Лаит","only one Lait at the writing desk"):return
		await revisit(job.SITES[3])
		if not ok(job.stage(s,job.TRACE)==1 and l.saga_site()==job.SITES[4] and l.sites.has(job.SITES[5]),"choose between the two fragments and cooling the seals"):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		s.signal_event("meet",region,s.speaker())
		if not ok(job.stage(s,job.TRACE)==1 and not s.ready() and not s.witness.history.has(job.TRACE),"the letter is still unread after reload"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i in [221,222]:
		var site:String=s.witness.Jean221.SITES[0] if i==221 else s.witness.Door222.SITES[3]
		var key:int=884 if i==221 else 889
		s.signal_event("meet",region,s.speaker())
		if not ok(region==34 and s.tracing==(i==222) and not s.accounts.live(s) and not s.ready() and l.saga_site()==site,"Citadel speaker "+site):return
		await revisit(site)
		if not ok(not s.ready() and not s.witness.history.has(key),"no entry on greeting "+site):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==217:
		var job=s.witness.Luck217
		s.signal_event("meet",region,s.speaker())
		if not ok(region==8 and not s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()==job.SITES[0],"bargain with Av"):return
		await revisit(job.SITES[0])
		if not ok(not s.ready() and not s.witness.history.has(job.KEY),"a greeting is not an agreement"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==214:
		var job=s.witness.Vessel214
		s.signal_event("meet",region,s.speaker())
		if not ok(region==16 and s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()==job.SITES[3],"listen to the pulse with the child"):return
		await revisit(job.SITES[3])
		if not ok(not s.ready() and not s.witness.history.has(job.TRACE),"talking does not settle the pulse"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==211:
		var job=s.witness.Drawing211
		s.signal_event("meet",region,s.speaker())
		if not ok(region==18 and not s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()==job.SITES[0],"return to the report table"):return
		await revisit(job.SITES[0])
		if not ok(job.stage(s)==1 and not s.ready() and not s.witness.history.has(job.KEY),"talking to Mladkor is not enough"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==209:
		var job=s.witness.Thread209
		s.signal_event("meet",region,s.speaker())
		if not ok(region==30 and s.tracing and not s.accounts.live(s) and not s.ready() and l.saga_site()==job.SITES[3],"find the Fallen on the street"):return
		await revisit(job.SITES[3])
		if not ok(job.stage(s,job.TRACE)==1 and not s.ready() and not s.witness.history.has(job.TRACE),"the thread needs a reply"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==207:
		var job=s.witness.Seraph207
		s.signal_event("meet",region,s.speaker())
		if not ok(region==30 and not s.accounts.live(s) and not s.ready() and not s.tracing and l.saga_site()==job.SITES[0],"greeting cannot move the gate"):return
		await revisit(job.SITES[0])
		if not ok(job.stage(s)==1 and not s.ready(),"gate still needs pressure"):return
		var cfg:=ConfigFile.new()
		s.write(cfg)
		s.read_save(cfg)
		s.signal_event("meet",region,s.speaker())
		if not ok(job.stage(s)==1 and not s.ready() and not s.witness.history.has(job.KEY),"no testimony after reload"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==202:
		var job=s.witness.Murash202
		s.signal_event("meet",region,s.speaker())
		if not ok(region==7 and not s.accounts.live(s) and not s.ready() and not s.tracing and l.saga_site()==job.SITES[0],"a greeting cannot warm the scout"):return
		await revisit(job.SITES[0])
		if not ok(job.stage(s)==1 and not s.ready() and l.saga_site()==job.SITES[1],"walk from Murash to the hearth"):return
		var cfg:=ConfigFile.new()
		s.write(cfg)
		s.read_save(cfg)
		s.signal_event("meet",region,s.speaker())
		if not ok(job.stage(s)==1 and not s.ready() and not s.witness.history.has(job.KEY),"no testimony after reload"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==197:
		s.signal_event("meet",region,s.speaker())
		if not ok(region==25 and not s.accounts.live(s) and not s.ready() and not s.tracing and l.saga_site() in s.witness.Family197.SITES,"a greeting cannot find the family"):return
		await revisit(l.saga_site())
		if not ok(s.witness.progress.get(788,0)>0 and not s.ready(),"walk with the father first"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==196:
		s.signal_event("meet",region,s.speaker())
		if not ok(region==25 and not s.accounts.live(s) and not s.ready() and s.tracing and l.saga_site() in s.witness.Voice196.SITES,"a greeting is not a voice signal"):return
		await revisit(l.saga_site())
		if not ok(s.witness.progress.get(785,0)>0 and not s.ready(),"listen for the breath first"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==193:
		s.signal_event("meet",region,s.speaker())
		if not ok(region==35 and not s.accounts.live(s) and not s.ready() and not s.tracing and l.saga_site() in s.witness.Lait193.SITES,"Lait still needs help after the greeting"):return
		await revisit(l.saga_site())
		if not ok(s.witness.progress.get(772,0)>0 and not s.ready(),"first attempt at restoring the spell"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==190:
		s.signal_event("meet",region,s.speaker())
		if not ok(region==35 and not s.accounts.live(s) and not s.ready() and s.tracing and l.saga_site() in s.witness.Ribbon190.SITES,"a greeting cannot mark the column"):return
		await revisit(l.saga_site())
		if not ok(s.witness.progress.get(761,0)>0 and not s.ready(),"begin examining the ribbons"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i==188:
		s.signal_event("meet",region,s.speaker())
		if not ok(region==25 and not s.accounts.live(s) and not s.ready() and l.saga_site() in s.witness.Unicorn188.SITES,"a conversation cannot save the drivers"):return
		var key:String=l.saga_site()
		await revisit(key)
		if not ok(s.witness.progress.get(752)==1 and not s.ready(),"start boiling before serving"):return
		visited_districts[region]=true
		proofs+=1
		return
	if i in [181,182]:
		var mark:int=s.witness.Durin181.KEY if i==181 else s.witness.Debt182.TRACE
		var next:String=s.witness.Durin181.SITES[0] if i==181 else s.witness.Debt182.SITES[5]
		if not ok(region==22 and not s.accounts.live(s) and l.saga_site()=="merchant1" and l.sites.has(next),"follow the merchant "+str(i)):return
		s.signal_event("meet",region,s.speaker())
		if not ok(not s.ready() and not s.witness.progress.has(mark) and not s.witness.history.has(mark),"raw meeting cannot bypass the errand "+str(i)):return
		await revisit("merchant1")
		if not ok(not s.ready() and s.witness.progress.get(mark)==1 and l.saga_site()==next,"start physical work "+str(i)):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		s.signal_event("meet",region,s.speaker())
		if not ok(s.current()==i and not s.ready() and l.saga_site()==next and s.witness.progress.get(mark)==1 and not s.witness.history.has(mark),"unfinished after reload "+str(i)):return
		visited_districts[region]=true
		proofs+=1
		return
	var clay=s.plaza.Clay86
	if clay.tracing(s):
		if not ok(l.sites.has(clay.REPAIR) and not s.ready(),"physical clay witness"):return
		await venue(clay.REPAIR)
		await press("saga_plaza_clay_clear")
		if not ok(s.ready() and clay.trace_ready(s),"comparison at the guard"):return
		await press("saga_watch" if side else "saga_care")
		await press("saga_close")
		var cfg:=ConfigFile.new()
		s.write(cfg)
		s.read_save(cfg)
		if not ok(s.witness.history.get(clay.TRACE)==[region,"city",side],"clay testimony restored"):return
		visited_districts[region]=true
		proofs+=1
		return
	if not ok(l.sites.has("companion") and l.visitor==s.speaker() and s.accounts.live(s),"correct district "+str(i)):return
	var key:String=s.accounts.witness(i)
	if not ok(l.sites.has(key),"no witness "+key+" "+str(i)):return
	var name:String=l.sites[key].title
	var first:="merchant1" if i==163 else "companion"
	if not ok(s.accounts.route(l)==first and not s.ready(),"no automatic completion "+str(i)):return
	if i==163:
		# No response is available without the offcut. Walk the short route
		# to quench it or let it cool on a detour to the watchman.
		var twin=s.witness.Twin
		await venue("companion")
		if not ok(not g.hud.zones.has("talk34_read") and not g.hud.zones.has("talk34_private") and not s.ready(),"no verdict before the sample"):return
		await press("guide_back")
		await venue(key)
		if not ok(key==first and g.page=="life" and g.life.speaker==name and twin.stage(s)==1 and s.accounts.evidence.has(i) and not s.ready(),"hot sample from Horst"):return
		await press("life_back")
		if side:
			await venue("guard1")
			await press("life_back")
		if not ok(s.accounts.route(l)=="companion" and (twin.stage(s)==twin.LIMIT)==bool(side),"temperature on the way back"):return
	elif i==110:
		var tally=s.witness.Tally110
		await venue("companion")
		await press("talk34_private")
		if not ok(not s.ready(),"private testimony requires the actual courier"):return
		await press("guide_back")
		await revisit(tally.SITES[2])
		if not ok(s.accounts.evidence.has(i),"courier answer"):return
	elif i==111:
		var tally=s.witness.Tally110
		await revisit(tally.SITES[side])
		await revisit(tally.SITES[1-side])
		if not ok(tally.known(s)==3,"tally and wagons"):return
		if side:
			await venue(key)
			await press("life_back")
	elif side:
		await venue(key)
		if not ok(g.page=="life" and g.life.greeting==s.accounts.TEXT[i][2] and g.life.speaker==name and not s.ready(),"statement "+str(i)):return
		await press("life_back")
	await venue("companion")
	if not ok(l.guide=="companion" and g.page=="district" and not s.ready(),"conversation "+str(i)):return
	if i==163:
		if not ok(g.hud.zones.has("talk34_read") and g.hud.zones.has("talk34_private")==(side==0),"only hot steel can be quenched"):return
	await press("talk34_read" if side else "talk34_private")
	if i==164:
		var ward=s.witness.Ward164
		if not ok(g.page=="saga" and s.accounts.told.get(i)==side and ward.stage(s)==1 and l.saga_site()=="house" and not s.ready(),"Asclepius directs both parties to the infirmary"):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		if not ok(not s.ready() and s.accounts.told.get(i)==side and ward.stage(s)==1 and not s.witness.history.has(ward.KEY) and l.saga_site()=="house","infirmary still pending after loading"):return
		await press("saga_close")
		visited_districts[region]=true
		proofs+=1
		return
	if i in [153,171,174,175]:
		var mark:int=i*4+int(i==174)
		if not ok(g.page=="saga" and not s.ready() and s.accounts.told.get(i)==side and s.witness.progress.get(mark)==1,"testimony starts the city search"):return
		var checkpoint:=ConfigFile.new()
		s.write(checkpoint)
		s.read_save(checkpoint)
		if not ok(not s.ready() and s.accounts.told.get(i)==side and s.witness.progress.get(mark)==1 and not s.witness.history.has(mark),"the search remains open after loading"):return
		await press("saga_close")
		visited_districts[region]=true
		proofs+=1
		return
	if not ok(g.page=="saga" and s.ready() and s.accounts.told.get(i)==side,"accepted "+str(i)):return
	var cfg:=ConfigFile.new()
	s.write(cfg)
	s.read_save(cfg)
	if not ok(s.accounts.told.get(i)==side and s.ready(),"save "+str(i)):return
	if i==163:
		if not ok(s.witness.history.get(s.witness.Twin.KEY)==[region,"city",side] and not s.witness.Twin.stage(s) and not s.main_count,"remember the sample separately from the forge"):return
	await press("saga_close")
	visited_districts[region]=true
	proofs+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	save="user://talk_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for key in ["class1","next","next","enter"]:await press(key)
	var covered:=0
	for i in range(24,g.saga.TOTAL):
		if g.saga.BOOK.CHAPTERS[i][3][0]!="meet" and g.saga.trace_goal(i)[0]!="meet":continue
		if not ok(g.saga.accounts.TEXT.has(i),"missing text "+str(i)):break
		covered+=1
		print("HEARINGMAP34 ",i," ",proofs)
		for side in [0,1]:
			await meeting(i,side)
			if not failed.is_empty():break
		if not failed.is_empty():break
	ok(covered==g.saga.accounts.TEXT.size() and proofs==2*covered,"coverage")
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	print("HEARINGMAP34 ",proofs," choices, ",visited_districts.size()," districts ",count," checks ",taps," taps ",local_steps," steps ",failed.slice(0,4))
	quit(int(not failed.is_empty()))

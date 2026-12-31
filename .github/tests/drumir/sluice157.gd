extends "road157.gd"

# Continue the two paid deliveries through the canyon, keeping the same
# touch controls, profiles and graphics settings as the trip from the arch.
var canyon_transfers:=0
var aftermath157:=[]
var resumes157:=0
var widest157:=0.

func press(key:String):
	await super.press(key)
	if key=="continue" and failed.is_empty():resumes157+=1

func picture156(label:String):
	if label.begins_with("sluice157-"):await super.picture156(label)

func canyon157()->bool:
	return l.active and l.kind=="dungeon" and l.region==10 and l.level==0 and not l.annex and not l.vault

func transfer157():
	if not failed.is_empty():return
	var pos:Vector2=l._pos()
	var route:String=l.saga_site()
	var opened:bool=l.done("secret")
	var work:Dictionary=g.saga.witness.progress.duplicate()
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	var chapter:int=g.saga.current()
	var paid:int=g.saga.paid
	var silver:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"canyon profile saved"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34.") and copy!=null,"canyon transfer decodes"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore canyon profile"):return
	await launch()
	await press("continue")
	canyon_transfers+=1
	if not ok(canyon157() and l._pos().distance_to(pos)<.51 and l.trail.is_empty() and l.target.is_empty(),"same resting place in the canyon"):return
	ok(l.saga_site()==route and l.done("secret")==opened and l.sites.has_all(g.saga.witness.Sluice.SITES),"preserve guide, ordinary gate and controls")
	ok(g.saga.witness.progress==work and g.saga.witness.history==history,"preserve water level, delivery and outcome")
	ok(g.saga.current()==chapter and not g.saga.ready() and g.saga.paid==paid and g.town.data.silver==silver,"preserve chapter and payment")

func notice157(expected:String)->bool:
	# Guide._tag reserves 15 pixels in its 542-pixel banner. Atlas._fit
	# truncates text that does not fit at the minimum font size of 14.
	var width:float=g.hud.BODY.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	widest157=maxf(widest157,width)
	return ok(g.notice==expected and g.notice_time>0 and width<=527.,"full sluice notice at %d px: %s"%[width,g.notice])

func adjust157(i:int,stage:int)->bool:
	var sluice=g.saga.witness.Sluice
	await use130(sluice.SITES[i])
	if not failed.is_empty():return false
	if not notice157(sluice.hint(g.saga)):return false
	return ok(g.page=="" and not g.saga.ready() and g.saga.paid==157 and not g.saga.witness.history.has(628) and sluice.stage(g.saga)==stage,"station %d expected stage %d, got %d"%[i,stage,sluice.stage(g.saga)])

func orders156(side:int):
	await super.orders156(side)
	if not failed.is_empty():return
	var prefix:="sluice157-%d-"%side
	var sluice=g.saga.witness.Sluice
	var keys:Array=sluice.SITES
	var after:String=sluice.AFTER[side]
	var target:=4 if side==0 else 2
	var start:=taps
	if not ok(canyon157() and l.sites.has_all(keys) and not l.done("secret") and sluice.stage(g.saga)==0,"four stations on a fresh floor"):return
	if not ok(g.saga.witness.history.get(624)==[3,"dungeon",side] and sluice.target(g.saga)==target and l.saga_site()==keys[side],"the signed manifest changes the required split"):return
	for k in keys:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.45) and not l.nav.plan(l.data.start,p).is_empty(),"reachable before opening the grate "+k):return
	if side==0:
		await crossing_inside("secret")
		if not ok(l.done("secret") and not g.saga.ready() and sluice.stage(g.saga)==0,"ordinary lever cannot complete the sluice"):return
	# Try the drain and wheel too early, then direct the water the wrong way.
	if not await adjust157(2,0):return
	if not await adjust157(3,0):return
	if not await adjust157(1-side,6-target):return
	if not await adjust157(2,6-target):return
	await picture156(prefix+"wrong")
	await transfer157()
	if not failed.is_empty():return
	# Both ends stop with one measure still in the opposite channel.
	for attempt in 2:
		if not await adjust157(1-side,1+4*side):return
	if not await adjust157(side,6-target):return
	if not await adjust157(side,3):return
	if not await adjust157(side,target):return
	await picture156(prefix+"level")
	if not ok(l.saga_site()==keys[2],"guide leads to drain at the required level"):return
	if not await adjust157(2,6):return
	if side:
		if not await adjust157(1,6):return
		if not await adjust157(0,7):return
	await picture156(prefix+"choice")
	await transfer157()
	if not failed.is_empty():return
	if not ok(sluice.stage(g.saga)==6+side and l.saga_site()==keys[1 if side else 3],"resume before wheel or second outlet"):return
	if side and not await adjust157(3,7):return
	await use130(keys[1 if side else 3])
	if not failed.is_empty():return
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and g.saga.paid==157,"report to Aule before payment"):return
	if not ok(g.saga.witness.history.get(628)==[10,"dungeon",side] and not g.saga.witness.progress.has(628),"record release or irrigation"):return
	var due:int=g.town.data.silver+g.saga.silver(157)
	var spot:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.awarded and g.saga.paid==158 and g.town.data.silver==due,"single reward for the sluice"):return
	for k in ["saga_next","saga_close"]:await press(k)
	if not ok(canyon157() and l._pos().distance_to(spot)<.2 and g.saga.current()==158 and not g.saga.ready() and g.saga.echo(158).contains(after),"next chapter remembers the outcome without moving the hero"):return
	await crossing_inside("exit")
	if not ok(w.active and not l.active and w.travel_target==null,"leave on foot"):return
	var entry:Vector2=w.center(10)+l.DEPTH
	await road(entry+Vector2(5,0),"away from the sluice")
	await road(entry,"return to the sluice","depth10")
	if not failed.is_empty():return
	await transfer157()
	if not failed.is_empty():return
	var coins:int=g.town.data.silver
	for i in [1,3]:
		await use130(keys[i])
		await picture156(prefix+("channel" if i==1 else "wheel"))
		if not notice157(after):return
		if not ok(g.saga.echo(158).contains(after) and g.saga.witness.history.get(628)==[10,"dungeon",side],"neither control can reverse the outcome"):return
	if not ok(g.saga.current()==158 and g.saga.paid==158 and not g.saga.ready() and g.town.data.silver==coins and l.done("secret")==bool(1-side),"no repeat payment or changed gate"):return
	var models:=[]
	for key in keys:models.append(hash(l.sites[key].node.mesh.get_faces()))
	aftermath157.append(models)
	if side:
		for i in [0,1,3]:ok(aftermath157[0][i]!=aftermath157[1][i],"different physical aftermath at "+keys[i])
		ok(canyon_transfers==6 and resumes157==14,"six transfers in the arch, two on the road, six at the sluice")
	print("SLUICE157 ",side," target ",target," taps ",taps-start," canyon DR34 ",canyon_transfers," total DR34 ",resumes157," frames ",snapshots," widest ",widest157,"/527 ",g.saga.echo(158))

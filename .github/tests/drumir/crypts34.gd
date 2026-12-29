extends "descent34.gd"

# Three timed niches, interrupted after collecting the first gem. The
# optional clock hall is reached from the vault only, on the road profile.
const W4=[18,19,20,27,28,29]
var interrupted:=0
var warnings:=0
var heart_done:=false

func _start_trial():
	await menu("guide_walk:heart")
	if not failures.is_empty():return
	for j in 900:
		if g.page!="":break
		frame()
	verify(l.guide=="chronos" and g.page=="district" and l.near("heart"),"reach clock")
	await button("chronos_begin")
	if not failures.is_empty():return
	verify(l.chamber.beat==0 and l.chamber.pulse==0.,"start first window")

func _crystal(i:int):
	var key:="gem"+str(i)
	verify(l.chamber.beat==i and l.usable(key),"correct niche "+key)
	await button("vault_step")
	if not failures.is_empty():return
	for n in 242:
		if l.done(key) or l.chamber.beat!=i:break
		frame()
	verify(l.done(key) and not l.usable(key),"reached "+key+" via route")

func _heart():
	verify(l.usable("draft") and l.chamber.clock and l.done("secret"),"clock hatch")
	await visit("draft")
	if not failures.is_empty():return
	verify(l.annex and l.vault and l.chamber.clock and l.chamber.count(l)==0,"untouched trial")
	var amount:int=g.gear.materials[4]
	var pearls:int=g.gear.pearls
	await _start_trial()
	if not failures.is_empty():return
	await _crystal(0)
	if not failures.is_empty():return
	var armed:=false
	for i in 220:
		if l.chamber.beat!=0:break
		frame()
		var y:float=l.chamber.teeth[0].position.y
		if is_equal_approx(y,-.51):armed=true
		if y>0 and armed:
			verify(l.chamber.teeth[1].position.y>0 and l.chamber.teeth[2].position.y>0,"all teeth after warning")
			warnings+=1
			break
	verify(warnings==1 and l.chamber.beat==0 and g.gear.materials[4]==amount+1,"warning and first gem")
	if not failures.is_empty():return
	var pos:Vector2=l._pos()
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	if not failures.is_empty():return
	interrupted+=1
	verify(l.annex and l.vault and l.region==20 and l._pos().distance_to(pos)<.12 and l.done("gem0"),"interrupted niche")
	for i in 750:frame()
	verify(l.chamber.beat<0 and l.chamber.pulse<0. and l.chamber.count(l)==1 and g.gear.materials[4]==amount+1,"timer stays dormant")
	await _start_trial()
	if not failures.is_empty():return
	verify(not l.usable("gem0") and not l.chamber.gems[0].visible,"no duplicate")
	for i in [1,2]:
		for j in 250:
			if l.chamber.beat==i:break
			frame()
		await _crystal(i)
		if not failures.is_empty():return
	verify(l.chamber.cleared(l) and g.gear.materials[4]==amount+3 and g.gear.pearls==pearls+1,"three crystals and one pearl")
	verify(not l.usable("heart") and l.chamber.beat<0,"timer stopped")
	await visit("backdoor")
	if not failures.is_empty():return
	verify(l.vault and not l.annex and l.done("secret") and not l.done("relic") and not l.usable("draft"),"back to vault")
	heart_done=true

func pull():
	if l.region==20:
		verify(not l.usable("draft") and l.chamber.clock==l.vault,"correct hatch rule")
	await super.pull()
	if not failures.is_empty():return
	if l.region==20 and l.vault:await _heart()

func _tavern():
	await visit("inn")
	if not failures.is_empty():return
	verify(l.kind=="inn","tavern door")
	await menu("guide_walk:inn")
	for i in 900:
		if g.page!="" or not failures.is_empty():break
		frame()
	verify(l.near("inn") and g.page=="life","innkeeper")
	var balance:int=g.town.data.silver
	var price:int=g.life.rest_price()
	await button("life_rest")
	if not failures.is_empty():return
	verify(g.potions==3+g.town.data.bag and g.hp==g.max_hp and g.town.data.silver==balance-price,"rest paid once")
	await button("life_back")
	await visit("exit")
	if not failures.is_empty():return
	# Return to the stairs and check that revisiting a cleared floor
	# after resting does not resurrect the loot or close the gate.
	await visit("dungeon")
	if not failures.is_empty():return
	verify(l.done("cache_paid") and l.done("secret") and l.done("relic"),"floor intact after rest")
	await visit("exit")
	verify(l.kind=="city" and l.near("dungeon"),"return to gate")

func vault(id:int):
	if g.potions<2 or g.hp<g.max_hp*.75:
		await _tavern()
		if not failures.is_empty():return
	var rule:int=Vault.rule(id)
	if rule not in [Vault.PAIR,Vault.DUEL]:
		await super.vault(id)
		return
	await menu("guide_vault")
	if not failures.is_empty():return
	verify(l.vault and l.sealed("secret") and not l.done("secret"),"condition active")
	await shot("area-%02d-vault"%id)
	var first:String=l.objective()
	if rule==Vault.DUEL:
		verify(first=="boss" and not l.done("boss"),"guardian required")
		await visit("boss")
		if not failures.is_empty():return
		verify(l.done("boss") and not l.sealed("secret"),"guardian defeated")
	else:
		# Reverse order is allowed only for the two seals.
		verify(first=="chest" and not l.sealed("chest2"),"choice of seal")
		await visit("chest2")
		if not failures.is_empty():return
		verify(l.vault_goal().contains("1/2") and l.sealed("secret") and l.done("chest2"),"one seal")
		await visit("chest")
	if not failures.is_empty():return
	verify(l.objective()=="secret" and not l.sealed("secret"),"release")
	await pull()
	if not failures.is_empty():return
	await restore_room(id,0,true)
	if not failures.is_empty():return
	var gems:int=g.gear.pearls
	verify(l.objective()=="relic" and l.vault_goal().contains(Vault.BOOK[id][5]),"named relic")
	await visit("relic")
	if not failures.is_empty():return
	verify(l.done("relic") and g.gear.pearls==gems+1 and l.vault_done(id),"one pearl")
	await restore_room(id,0,true)
	if not failures.is_empty():return
	verify(not l.usable("relic") and l.objective()=="exit","no repeat after restart")
	await visit("exit")
	if not failures.is_empty():return
	verify(l.kind=="city" and l.near("dungeon") and l.region==id,"vault to gate")
	await menu("guide_vault")
	verify(l.vault and l.vault_done(id) and l.objective()=="exit" and not l.usable("relic"),"repeat trip")
	await visit("exit")
	if not failures.is_empty():return
	verify(g.gear.pearls==gems+1 and l.kind=="city" and l.region==id,"repeat still one pearl")
	special.append(Vault.title(id))

func expedition(tag:String,selector:String,areas:Array):
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	var selected:int=OS.get_environment(selector).to_int()
	var ids:Array=[selected] if selected in areas else areas
	var expected:=0
	for id in ids:
		expected+=Plan.BOOK[id][1].split("|").size()
		await route_w2(id)
		if not failures.is_empty():break
	if 20 in ids:verify(heart_done and interrupted==1 and warnings==1,"clock heart solved")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==2*(expected+ids.size()),"capture count")
	verify(progress==ids.size() and walked.size()==expected and caches==expected and special.size()==ids.size(),"all districts")
	verify(saves==4*ids.size()+extra_saves and opened.size()==expected+ids.size() and opened.size()==albums.size(),"all doors")
	print(tag," training ",preparation)
	print(tag," ",walked," ",special)
	print(tag," ",checks," checks, ",progress," regions, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves+interrupted," restores, ",caches," caches, ",captured," frames, failures ",failures)
	quit(int(not failures.is_empty()))

func run():
	await expedition("CRYPTS34","W4_REGION",W4)

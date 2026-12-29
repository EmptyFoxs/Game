extends "undercroft34.gd"

# Six independent profiles start on the road with only regional XP awarded.
# The inherited player uses the stick, the floor plan and combat buttons.
const W3=[11,12,13,14,16,17]
var opened:=[]
var albums:=[]
var extra_saves:=0

func vault(id:int):
	if Vault.rule(id)!=Vault.ORDER:
		await super.vault(id)
		return
	await menu("guide_vault")
	if not failures.is_empty():return
	verify(l.vault and l.data.title==Vault.title(id) and l.objective()=="chest","two runes")
	await shot("area-%02d-vault"%id)
	verify(l.sealed("chest2") and l.sealed("secret"),"second rune blocked")
	await menu("guide_walk:chest2")
	verify(l.target=="chest" and not l.done("chest2") and not l.done("chest"),"wrong order redirects to I")
	await visit("chest")
	if not failures.is_empty():return
	verify(l.direction()=="Ко второй руне" and l.sealed("secret"),"first rune")
	await menu("guide_walk:secret")
	verify(l.target=="chest2" and not l.done("secret") and l.nav.walls.has(l.data.gate),"closed after I")
	await visit("chest2")
	if not failures.is_empty():return
	verify(l.objective()=="secret" and not l.sealed("secret"),"runes in order")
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

func pull():
	await super.pull()
	if not failures.is_empty():return
	verify(l.done("secret") and l.hollows._drive.visible,"lever visible after use")
	opened.append(l.data.title)
	if l.region in [12,13] and not l.vault and l.level in [1,2]:
		await restore_room(l.region,l.level,false)
		extra_saves+=1

func shot(label:String):
	await super.shot(label)
	albums.append(label)
	verify(l.hollows._fixed.visible and l.hollows._drive.visible,"terrace details live")

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	var selected:int=OS.get_environment("W3_REGION").to_int()
	var ids:Array=[selected] if selected in W3 else W3
	var expected:=0
	for id in ids:
		expected+=Plan.BOOK[id][1].split("|").size()
		await route_w2(id)
		if not failures.is_empty():break
	verify(progress==ids.size() and walked.size()==expected and caches==expected and special.size()==ids.size(),"all W3")
	verify(saves==4*ids.size()+extra_saves and opened.size()==expected+ids.size() and opened.size()==albums.size(),"all W3 doors")
	print("DESCENT34 training ",preparation)
	print("DESCENT34 ",walked," ",special)
	print("DESCENT34 ",checks," checks, ",progress," regions, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves," restores, ",caches," caches, ",captured," frames, failures ",failures)
	quit(int(not failures.is_empty()))

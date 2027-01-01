extends "cross189.gd"

# Walk up to Lilim, consent to an attack, withdraw and return to her in town.
func unicorn188(side:int):
	await super.unicorn188(side)
	if not failed.is_empty() or not keep189(side):return
	var cash:int=g.town.data.silver
	for attempt in 2:
		if not ok(l.active and l.kind=="city" and l.region==35 and l.visitor=="Лилим" and l.saga_site()=="companion" and not g.siege.active,"Lilim in Statue City "+str([l.visitor,l.saga_site(),g.page])):return
		await venue("companion")
		if not failed.is_empty() or not keep189(side):return
		if not ok(l.near("companion") and l.siege_briefing() and g.hud.zones.has("guide_siege") and g.town.data.silver==cash,"wait for confirmation "+str([l.guide,g.page,l.visitor])):return
		if attempt:
			print("BRIEF189 ",side," retreat, save, retry ",taps," taps ",reloads," DR34")
			return
		await press("guide_siege")
		if not ok(g.siege.active and g.siege.region==35 and not g.siege.defending and not g.saga.ready(),"attack only after consent"):return
		for cmd in ["pause","home","guide_retreat"]:await press(cmd)
		await process_frame
		await process_frame
		if not failed.is_empty() or not keep189(side):return
		if not ok(l.active and l.kind=="city" and l.region==35 and g.page=="" and not g.saga.receipt and g.town.data.silver==cash,"withdraw to the square without payment"):return
		await portable67()
		if not failed.is_empty() or not keep189(side):return

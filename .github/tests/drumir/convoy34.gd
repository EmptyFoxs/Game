extends "nest34.gd"

# Only previous book history (through the southern bridge, 028) is seeded.
# Carry the original player, no write to stats, position, quest or inventory.
func take(label:String):
	if label.begins_with("memory-night-nest-"):await super.take(label)

func seed36(side:int):
	long29=false
	from_cats=true
	await part32(side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	await road(Vector2(-122,-165),"return from the temple")
	await road(Vector2(-24,-130),"headland")
	await road(Vector2(-24,24),"forest road")
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await coast33(side)
	await floor33(side)
	await storm34(side)
	await control34(side)
	if not failed.is_empty():return
	await venue("exit")
	if side==0:
		await menu_action("guide_saga")
		await press("saga_trace")
		await press("saga_close")
	await cashier35(side)
	if not failed.is_empty():return
	await venue("exit")
	if not ok(g.saga.field.choice.get(30)==1-side and g.saga.answers[30]==side and g.saga.field.choice.get(31)==side,"cats, choice and echo"):return
	for i in [32,33,34,35]:
		if not ok(g.saga.traces.get(i)==side,"continuous trace "+str(i)):return
	print("CONVOY34 gate ",side," from 029, now ",g.saga.current()," ",w.loc," hp ",g.hp)

func go():
	long37=true
	await super.go()

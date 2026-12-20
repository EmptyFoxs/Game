extends SceneTree

const Shops=preload("res://market/shops.gd")
var profile:="user://market_%d.cfg"%Time.get_ticks_usec()
var capture:=OS.get_environment("CAPTURE")
var checks:=0
var failed:=0
var g
var l
var w
var book
var trade

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failed+=1
		push_error("%s [%s / %s / %d]"%[msg,g.page,l.page,l.city])

func frame():
	await process_frame
	await process_frame
func snap(label:String):
	if capture.is_empty() or DisplayServer.get_name()=="headless":return
	await frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capture+"/market_"+label+".png")
func tap(key:String):
	await frame()
	var zones:Dictionary=g.hud.zones
	check(zones.has(key),"Visible button "+key)
	if not zones.has(key):return
	var rect:Rect2=zones[key]
	check(rect.size.y>=51 and rect.size.x>=64 and Rect2(Vector2.ZERO,g.hud.size).encloses(rect),"Fits "+key)
	for name in zones:
		if name!=key:check(not rect.intersects(zones[name]),"Overlap "+key+" "+name)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=down
		e.position=rect.get_center()
		g.hud._input(e)
	await frame()
func market(i:int):
	g.locals.enter(i,"market")
	g.hero.position=g.floor_pos(g.locals.sites.market.pos)
	g.locals.use("market")
	check(g.page=="life" and l.page=="market" and l.city==i,"Market in "+str(i))
func stub(generic:String):
	g.command("life_"+generic)

func content():
	var names:={}
	var products:={}
	var outfits:={}
	var pairs:={}
	var lines:={}
	var origin:=0
	var brands:={}
	check(Shops.RECEIPTS.size()==w.count(),"Response for every buyer")
	for k in w.count():
		var row:Array=Shops.LIST[origin]
		var work:Array=Shops.WORK[origin]
		check(not brands.has(work[0]) and Shops.premium(origin,work[1])>0,"Local workshop bonus")
		brands[work[0]]=true
		var pair:=[row[7],row[8]]
		pair.sort()
		check(not names.has(row[0]) and not products.has(row[4]),"Merchant and specialty "+str(origin))
		check(not lines.has(row[9]) and row[9].length()>50,"Distinct conversation")
		check(not lines.has(Shops.RECEIPTS[origin]) and Shops.RECEIPTS[origin].length()>50,"Distinct reply")
		lines[Shops.RECEIPTS[origin]]=true
		check(not outfits.has([row[2],row[3]]),"Distinct rig & accessory")
		check(not pairs.has(pair),"Distinct contents")
		for id in pair:
			check(g.crafting.recipes.has(id) and g.crafting.group[id]!=4,"Usable supplies")
		names[row[0]]=true
		products[row[4]]=true
		lines[row[9]]=true
		outfits[[row[2],row[3]]]=true
		pairs[pair]=true
		check(book.payout(g,origin)>book.price(l,origin),"Profitable route")
		origin=book.destination(origin)
	check(names.size()==36 and origin==0,"Closed route across 36 markets")

func economy():
	var changed:=0
	for i in w.count():
		var history:={}
		for phase in 6:
			w.travel_time=trade.CYCLE*phase
			trade._refresh()
			var quotes:=[]
			for n in 6:
				var buy:int=trade._price(i,n,true)
				var sell:int=trade._price(i,n,false)
				var limit:int=trade._left(i,n,true)
				check(buy>sell and sell>0 and limit>=1 and limit<=18,"Positive spread and finite lots")
				quotes.append([buy,sell,limit])
				trade.orders[trade._key(i,n,true)]=limit
				var after:int=trade._price(i,n,true)
				if after>buy:changed+=1
				check(after>=buy and trade._left(i,n,true)==0,"Actual inventory affects price")
				var high:int=trade._price(i,n,false)
				trade.orders.clear()
				trade.orders[trade._key(i,n,false)]=trade._left(i,n,false)
				check(high<trade._price(i,n,true),"No same-stall resale loop")
				trade.orders.clear()
			history[quotes]=true
		check(history.size()==6,"Six local economies over time")
	check(changed>0,"Player purchases affect quotes")
	w.travel_time=0.
	trade._refresh()
	var normal:int=trade._price(0,5,true)
	var initial:int=book.price(l,0)
	g.domain.heat[0]=180.
	check(trade._price(0,5,true)>normal and book.price(l,0)>initial,"Wanted surcharge")
	g.domain.heat[0]=0.
	var cfg:=ConfigFile.new()
	cfg.set_value("life","parcel",96)
	cfg.set_value("life","stamps",["bad",null,0,1,2,2,37])
	cfg.set_value("life","bought",{"bad":1,2:0})
	book.read_save(cfg)
	check(book.parcel==-1 and book.health()==3 and book.bought=={2:0},"Bounds & duplicate stamps")
	book.read_save(ConfigFile.new())
	check(book.health()==0 and book.parcel==-1 and book.stamps.is_empty(),"Pre-0.12 profile")

func commerce():
	g.hero.position=g.floor_pos(g.town.SPOTS.merchant+Vector2.RIGHT)
	g.town.talk("merchant")
	await tap("buy_special")
	check(l.page=="special" and l.city==0,"Original city shop")
	await snap("mirra")
	g.town.data.silver=0
	stub("parcel")
	check(book.parcel==-1 and book.bought.is_empty(),"No credit")
	g.town.data.silver=1000
	await tap("life_parcel")
	var balance:int=g.town.data.silver
	check(balance==991 and book.parcel==0,"Buy first parcel")
	stub("parcel")
	stub("deliver")
	check(g.town.data.silver==balance and book.parcel==0,"No duplicate or wrong drop")
	await snap("delivery")
	await tap("life_mark_4")
	check(w.waypoint==w.center(4)+Vector2(4,-2),"Mark buyer")
	await tap("life_back")
	check(g.page=="talk" and not is_instance_valid(book.portrait.view),"Back to merchant and release render")
	g.command("resume")
	await tap("bag_open")
	await tap("bag_item1")
	await snap("parcel")
	check(g.bag.list_items()[1].kind=="parcel","One parcel in bag")
	await tap("bag_buyer")
	g.crafting.bag["bandage"]=g.crafting.LIMIT
	var dust:int=g.crafting.stock("dust")
	stub("parcel")
	book.unpack(g,0)
	check(book.parcel==0 and dust==g.crafting.stock("dust"),"Full stack never consumes cargo or grants partial loot")
	g.crafting.bag.erase("bandage")
	await tap("bag_use")
	check(book.parcel==0,"Confirmation before opening")
	await tap("bag_back")
	var saved:=ConfigFile.new()
	saved.load(profile)
	l.read_save(saved)
	check(book.parcel==0 and book.bought.has(0),"Saved package")
	var decoded=g.profiles.transfer.decode(g.profiles.export_hero(0))
	check(decoded!=null and decoded.get_value("life","parcel",-1)==0,"Transfer hero and cargo")
	market(4)
	await tap("life_go_special")
	check(l.selected==1,"Recipient opens on delivery")
	await snap("buyer")
	await tap("life_deliver")
	check(book.parcel==-1 and book.stamps.size()==1 and l.reputation[0]==1 and l.reputation[4]==1,"Deliver to recipient")
	check(g.town.data.silver==balance+book.payout(g,0),"Sale price")
	stub("deliver")
	check(g.town.data.silver==balance+book.payout(g,0),"No double redemption")
	var need:int=trade.wanted(4)
	g.gear.materials[need]=0
	await tap("life_row2")
	await snap("barter")
	stub("barter")
	check(not book.swapped.has(4),"No free barter")
	g.gear.materials[need]=10
	var old:int=g.crafting.stock("base")
	await tap("life_barter")
	stub("barter")
	check(g.gear.stock(need)==10-book.COST[need] and g.crafting.stock("base")==old+1,"Barter only once")
	await tap("life_row0")
	await tap("life_parcel")
	await tap("life_back")
	await tap("life_back")
	await tap("bag_open")
	await tap("bag_item1")
	await tap("bag_use")
	await tap("bag_use")
	check(book.parcel==-1 and g.crafting.stock("tea")==1 and g.crafting.stock("base")==old+2,"Unpack both supplies")
	await tap("bag_back")
	market(4)
	stub("go_special")
	stub("parcel")
	check(book.parcel==-1,"No refill by reopening")
	stub("back")
	stub("back")
	w.travel_time=trade.CYCLE+.1
	w.enter(w.center(4)+Vector2(4,-2))
	g.panel("")
	w.use("v4_1")
	check(g.page=="caravan","Outside market")
	await snap("caravan")
	await tap("cv_special")
	check(g.page=="life" and l.page=="special" and l.city==4,"Specialty from exterior")
	await tap("life_parcel")
	check(book.parcel==4,"Stock renews with travel")
	await tap("life_back")
	check(g.page=="caravan","Return to outdoor merchant")
	g.command("cv_back")
	w.enter(w.center(9)+Vector2(14,-2))
	g.panel("")
	await tap("adventure_open")
	await tap("adv_market")
	check(g.page=="life" and l.page=="special","Adventure menu opens local shop")
	check(not book.here(g,l.city),"Out of reach")
	stub("deliver")
	check(book.parcel==4,"Remote delivery blocked")
	await tap("life_back")
	check(g.page=="adventure","Back to adventures")
	g.panel("")

func circuit():
	var area:=9
	var start:float=g.max_hp
	if book.parcel!=4:return
	for step in 35:
		market(area)
		stub("go_special")
		check(book.ready(area),"Expected buyer")
		stub("deliver")
		check(book.stamps.size()==step+2 and book.parcel==-1,"Seal earned")
		check(g.max_hp==start+3*((step+2)/3),"Permanent health")
		for n in 4:
			stub("row"+str(n))
			var v:Dictionary=l.pages.make(l)
			check(v.actions.size()<=2 and not v.text.is_empty() and not v.heading.is_empty(),"Detail")
		if step in [2,8,19,27,34]:
			await snap("seals_"+str(area))
			await frame()
		if step<34:
			stub("row0")
			stub("parcel")
			check(book.parcel==area,"Next parcel")
			area=book.destination(area)
		stub("back")
		stub("back")
	check(area==0 and book.health()==36 and book.stamps.size()==36,"Completed trade circuit")
	var cfg:=ConfigFile.new()
	cfg.load(profile)
	book.read_save(cfg)
	check(book.health()==36 and book.stamps.size()==36,"Saved album")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.hud.touch=true
	l=g.life
	w=g.wild
	trade=w.trade
	book=l.shop
	content()
	economy()
	await commerce()
	await circuit()
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("MARKET   %d checks   %d failures"%[checks,failed])
	quit(1 if failed else 0)

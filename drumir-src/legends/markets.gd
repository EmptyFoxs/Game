extends RefCounted

# Bids refer to an exact streamed deposit. Never hold a node across a
# reload or reserve it just by looking. Selling uses the existing mining
# cooldown and council records in the same per-hero save as the silver.
const GOLD=Color("ffdb92")
const MINT=Color("8ae4c7")
const FOG=Color("bfccd6")
const RUST=Color("ffa88d")
var g
var key:=""
var region:=-1
var bids:=[]

func _init(game):
	g=game

func _valid(id:String)->bool:
	var w=g.wild
	if not w.active or id.is_empty() or w.harvest.active() or not w.objs.has(id):return false
	var s:Dictionary=w.objs[id]
	if s.get("slot",-1) not in [4,5] or s.has("quest") or id.begins_with("starter"):return false
	return g.has_save and g.hp>0. and not w.sail() and w.available(s) and w.pos().distance_to(s.pos)<=w.DIST and w.clear(w.pos(),s.pos,.06)

func hud(h):
	var w=g.wild
	if not _valid(w.focus) or w.danger():return
	var c:Vector2=w.atlas._use_at(h)-Vector2(0,79)
	var hit:=Rect2(c-Vector2(161,34),Vector2(322,68))
	# Suppress only the taps obscured by the button, never another action.
	for zone:String in h.zones.keys():
		if zone.begins_with("site:") and h.zones[zone].intersects(hit):h.zones.erase(zone)
	h.button("vein_offer","Аукцион координат",c,312,false,58)

func _offers(s:Dictionary,i:int)->Array:
	var p=g.politics
	var keeper:int=p.owner(i)
	var rival:int=p.attacker(i)
	# Scouts buying a lead pay less than two well-mined items. A rare
	# material or an established treaty raises a bidder's offer.
	var base:int=(8 if s.slot==4 else 14)+mini(4,g.wild.level(i)/9)
	var home:int=base+2*int(p.allied(i))+clampi(p.respect[keeper]/3,-2,2)
	var raider:int=base+4+int(p.danger[i])+clampi(p.respect[rival]/3,-2,2)
	return [{"id":keeper,"pay":home},{"id":rival,"pay":raider}]

func _open():
	var w=g.wild
	if g.page!="" or not _valid(w.focus):return
	if w.danger():
		g.note("Сначала закончи бой")
		return
	key=w.focus
	var s:Dictionary=w.objs[key]
	region=w.region(s.pos)
	bids=_offers(s,region)
	w.stop_walk()
	g.panel("vein14")

func back()->bool:
	if g.page!="vein14":return false
	key=""
	region=-1
	bids.clear()
	g.panel("")
	return true

func _same()->bool:
	if not _valid(key) or g.wild.danger():return false
	var s:Dictionary=g.wild.objs[key]
	return region==g.wild.region(s.pos) and bids==_offers(s,region)

func _sell(j:int):
	if not _same():
		back()
		g.note("Ставки устарели. Проверь место ещё раз.")
		return
	var w=g.wild
	var s:Dictionary=w.objs[key]
	var bid:Dictionary=bids[j]
	var i:=region
	var winner:String=g.politics.clan(bid.id)
	w.depleted[key]=w.travel_time+w.RESPAWN[s.slot]
	g.politics.change(i,j==0,"Жила у «%s»"%winner)
	back()
	w.refresh()
	w.gain(0,bid.pay,[])
	g.sound.play("loot")
	g.ring(s.pos,1.3,GOLD,.63)
	g.note("«%s»  ·  +%d серебра  ·  Жила занята"%[winner,bid.pay],3.2)

func command(cmd:String)->bool:
	if not cmd.begins_with("vein_"):return false
	if cmd=="vein_offer":_open()
	elif g.page=="vein14":
		match cmd:
			"vein_guard":_sell(0)
			"vein_raid":_sell(1)
			"vein_mine":
				var id:=key if _same() else ""
				back()
				if id!="":g.wild.use(id)
			"vein_back":back()
	return true

func draw(h):
	var w=g.wild
	var p=g.politics
	var a=w.atlas
	var c:Vector2=h.size*.5
	h.draw_rect(Rect2(Vector2.ZERO,h.size),Color("030c13d6"))
	if not _same():
		h.words("Условия торгов изменились",c,32,h.IVORY,h.TITLE)
		h.button("vein_back","Назад",c+Vector2(0,98),286)
		return
	var s:Dictionary=w.objs[key]
	a._badge(h,Rect2(c-Vector2(524,308),Vector2(1048,616)),Color("0c161ef8"),h.BRASS)
	h.words("Аукцион координат",c-Vector2(0,256),46,h.IVORY,h.TITLE)
	h.linework(c-Vector2(0,222),184)
	w.trade.skin._resource(h,c+Vector2(-419,-187),s.slot)
	a._fit(h,"%s    ·    %s    ·    X %d   Z %d"%[s.title,w.hub_name(region),roundi(s.pos.x),roundi(s.pos.y)],c-Vector2(0,189),774.,24,GOLD)
	for j in 2:
		var bid:Dictionary=bids[j]
		var tint:Color=p.color(bid.id)
		var x:=c+Vector2(-245.+490*j,-10.)
		var col:=MINT if j==0 else RUST
		a._badge(h,Rect2(x-Vector2(232,140),Vector2(464,292)),Color("111f28"),tint.darkened(.35))
		p.page_ui._seal(h,x-Vector2(182,95),p.emblem(bid.id),tint,25)
		a._fit(h,p.clan(bid.id),x+Vector2(17,-103),320.,31,h.IVORY,true)
		h.words("Хозяева крепости" if j==0 else "Противники гарнизона",x+Vector2(17,-72),18,tint)
		var guard:int=p.guard[region]
		var danger:int=p.danger[region]
		h.words("Гарнизон  %d → %d    ·    Угроза  %d → %d"%[guard,clampi(guard+(1 if j==0 else -1),1,5),danger,clampi(danger+(-1 if j==0 else 1),0,3)],x+Vector2(0,-20),21,col)
		var reputation:="Отношения с хозяевами +2" if j==0 else "С хозяевами −1, с противниками +1"
		h.words(reputation,x+Vector2(0,20),20,FOG)
		h.button("vein_guard" if j==0 else "vein_raid","Продать за %d серебра"%bid.pay,x+Vector2(0,93),394,true,68)
	a._fit(h,"Жила будет занята %d с. Продажа не даёт материалов и опыта сбора."%int(w.RESPAWN[s.slot]),c+Vector2(0,179),968.,21,FOG)
	h.button("vein_back","Вернуться",c+Vector2(-200,251),306,false,64)
	h.button("vein_mine","Добыть самому",c+Vector2(154,251),356,false,64)

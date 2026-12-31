extends "forge158.gd"

# DR34 at the actual vice and screw, while the order is unfinished.
# Continue through the opposite street decision and the meeting as usual.
func order158(side:int)->int:return 1-side

func craft158(i:int,n:int):
	await super.craft158(i,n)
	if not failed.is_empty() or n not in [10,12]:return
	var pos:Vector2=l._pos()
	var mark:int=Smith158.mark(g.saga)
	var next:String=l.saga_site()
	var cash:int=g.town.data.silver
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save at the workbench"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"transfer at the workbench"):return
	await retire()
	if not ok(copy.save(save)==OK,"write transferred profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(Smith158.here(l) and l._pos().distance_to(pos)<.5 and l.sites.has_all(Smith158.SITES),"same tool on reload"):return
	if not ok(Smith158.live(g.saga) and Smith158.stage(g.saga)==n and Smith158.mark(g.saga)==mark and l.saga_site()==next,"preserve work, gauge and destination"):return
	if not ok(g.town.data.silver==cash and g.saga.paid==158 and not g.saga.trace_count,"no premature reward"):return
	print("BENCH158 ",n," ",next," ",reloads," DR34")

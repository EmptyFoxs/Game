extends RefCounted
## The town ledger owns food. This record keeps only the military store.
const MAX_ARMS=6
const TRIP_LIMIT=2
var stores:={}

func fresh():
	stores.clear()

func write(cfg:ConfigFile):
	if not stores.is_empty():cfg.set_value("council","arsenal31",stores.duplicate())

func read_save(cfg:ConfigFile,c):
	stores.clear()
	var data=cfg.get_value("council","arsenal31",{})
	if not data is Dictionary:return
	for i in data:
		if not i is int or not c._valid(i) or c.owner(i)!=c.CUSTOM:continue
		var stock=data[i]
		if stock is int and stock>=0 and stock<=MAX_ARMS:stores[i]=stock

func eligible(c,i:int)->bool:
	return c.member==c.CUSTOM and c.owner(i)==c.CUSTOM and c.g.lands21.towns.has(i)

func active(c,i:int)->bool:
	return stores.has(i) and c.owner(i)==c.CUSTOM and c.g.lands21.towns.has(i)

func arms(i:int)->int:return stores.get(i,0)

func delivery(i:int)->int:return mini(TRIP_LIMIT,MAX_ARMS-arms(i))

func food(c,i:int)->int:
	return int(c.g.lands21.towns.get(i,{}).get("food",0))

func stock(c,i:int)->String:
	if not eligible(c,i):return "Вооружать можно гарнизон своего поселения с грамотой."
	var amount:=delivery(i)
	if amount<=0:return "Оружейный склад полон."
	if c.g.gear.stock(0)<amount:return "Для оружейного склада нужно руды · %d."%amount
	c.g.gear.materials[0]-=amount
	stores[i]=arms(i)+amount
	c._mark(i)
	return ""

func upkeep(c,i:int)->int:
	if not active(c,i):return 0
	return ceili(c.guard[i]*.5)

func power(c,i:int)->int:
	if not active(c,i):return 0
	var rations:=food(c,i)
	if rations==0:return -1
	return int(rations>=3 and arms(i)>=2)

func tariff(c,i:int)->int:
	if not active(c,i):return 0
	var rations:=food(c,i)
	if rations<=2:return 1
	return -int(rations>=8 and arms(i)>=2)

func walls(c,i:int)->float:
	if not active(c,i) or food(c,i)<3:return 0.
	return arms(i)*3.

func siege(c,i:int,defense:bool,changed:bool):
	if not stores.has(i):return
	var towns:Dictionary=c.g.lands21.towns
	if defense and towns.has(i):
		towns[i].food=maxi(0,towns[i].food-2)
		stores[i]=maxi(0,arms(i)-1)
	if changed and c.owner(i)!=c.CUSTOM:stores.erase(i)

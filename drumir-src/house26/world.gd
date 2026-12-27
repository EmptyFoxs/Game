extends RefCounted
## One settlement summary per day. Only player actions and the active climate
## add persistent state. No off-screen actors or per-frame town simulation.
const FOREST=5
const NEXT_FOREST=6
const MAX_RECORDS=36
var g
var works:Dictionary={}
var contracts:Dictionary={}
var deliveries:Dictionary={}
var last_day:=-1
var caches:Dictionary={}

func setup(game):
	g=game

func fresh():
	works.clear()
	contracts.clear()
	deliveries.clear()
	caches.clear()
	last_day=-1

func read_save(cfg:ConfigFile):
	fresh()
	for key in ["works","contracts","deliveries"]:
		var record=cfg.get_value("council","world26_"+key,{})
		if not record is Dictionary:continue
		var accepted:Dictionary=get(key)
		for id in record:
			if not id is int or id<0 or id>=MAX_RECORDS:continue
			var value=record[id]
			if not value is int or value<0 or value>100000000:continue
			accepted[id]=value

func write(cfg:ConfigFile):
	for key in ["works","contracts","deliveries"]:
		cfg.set_value("council","world26_"+key,get(key))

func enabled(i:int)->bool:
	return i>=0 and i<g.wild.count() and (g.trail.progress(0)>=20 or g.trail.ford.bell>0)

func hazard(i:int,day:int)->int:
	var season:=posmod((day-1)/6,4)
	var wave:=posmod(day*11+i*17+g.wild.biome(i)*3,13)
	return int(wave<3)+int(wave<2 and season in [1,3])

func profile(i:int)->Dictionary:
	if not enabled(i):return {}
	var day:int=g.watch.day()
	if day!=last_day:
		last_day=day
		caches.clear()
	var ford=g.trail.ford
	var restored:bool=int(works.get(i,0))>0
	var storm:=hazard(i,day)
	var packed:=[day,ford.bell,ford.guard,g.politics.damage[i],g.politics.danger[i],g.politics.owner(i),g.politics.tariff(i),
		restored,contracts.get(i,-1),deliveries.get(i,-1)]
	if caches.has(i) and caches[i].stamp==packed:return caches[i].value
	var sheltered:bool=contracts.get(i,-1)==day or deliveries.get(i,-1)==day
	var route:bool=(i in [FOREST,NEXT_FOREST] and ford.bell==2 and not restored) or (storm>1 and not restored)
	var risk:=clampi(storm+int(route)+int(g.politics.danger[i]>=2)+int(g.politics.damage[i]>=45)-int(sheltered)-int(ford.guard in [1,2] and i in [FOREST,NEXT_FOREST]),0,4)
	var shortage:=clampi(risk+int(g.politics.tariff(i)>0)-int(deliveries.get(i,-1)==day),0,4)
	var label:="Прямой тракт" if not route else "Сухая колея через заставу"
	if i in [FOREST,NEXT_FOREST] and not route:label="Нижний настил"
	var result:={"risk":risk,"shortage":shortage,"route":route,"name":label,"storm":storm,"day":day}
	caches[i]={"stamp":packed,"value":result}
	return result

func shortage(i:int)->int:return profile(i).get("shortage",0)

func news(i:int)->String:
	var info:=profile(i)
	if info.is_empty():return ""
	var weather:=" · распутица" if info.storm>0 else ""
	return info.name+weather+" · риск %d/4"%info.risk+(" · ярмарка" if info.day%6==0 else "")

func compact_news(i:int)->String:
	if not enabled(i):return ""
	if i in [FOREST,NEXT_FOREST]:
		if g.trail.house.owner>0:return g.trail.house.occupant()+" · "+g.trail.house.beds()
		if g.trail.ford.guard in [1,2]:return "Бывший караульный снова в ночной смене."
	return news(i)

func arrival(i:int)->String:
	var h=g.trail.house
	if h.owner==0 or i not in [FOREST,NEXT_FOREST]:return ""
	var rita:bool=h.owner in [1,3]
	if i==NEXT_FOREST:rita=not rita
	return h.RITA if rita else h.TIM

func hearth(i:int)->Array:
	var name:=arrival(i)
	if name.is_empty():return []
	var h=g.trail.house
	var home:=i==FOREST
	var story:="Мне оставили печь и материнские вещи. В сундуке даже ключ от старой калитки остался." if name==h.RITA else "Я поставил верстак у окна. Пойду за досками, как только уйдёт обоз."
	if not home:
		story="У смотрительницы осталась комната, а у печи сохнет материнская шаль." if name==h.RITA else "Мельник отдал мне сарай под мастерскую. Вчера принёс первый заказ на оконную раму."
		if h.owner==3:story="Я привёз леснику мерку для пристройки. После ярмарки вернусь к нашему двору."
	if h.lodging==1 and home:story+=" Путнику найдётся место у огня."
	if h.lodging==2:story+=" Запас отнесли в трактир."
	return [name,story,h.address()]

func rest_fee(i:int,base:int)->int:
	if not enabled(i):return base
	var h=g.trail.house
	if i in [FOREST,NEXT_FOREST]:
		if h.lodging==1 and h.owner>0 and i==FOREST:return 0
		if h.lodging==2:return maxi(0,base-2)
	return base+mini(shortage(i),2)

func supply(i:int,action:String)->String:
	var info:=profile(i)
	if info.is_empty():return ""
	var today:int=info.day
	var silver:int=g.town.data.silver
	match action:
		"guard":
			if contracts.get(i,-1)==today:return "Караул уже договорился об охране на сегодня."
			if silver<5:return "Нужно 5 серебра для охраны обоза."
			g.town.data.silver-=5
			contracts[i]=today
			_publish(i,"Обоз вышел с охраной.")
			return "Обоз выйдет с охраной. На дороге стало спокойнее."
		"repair":
			if g.politics.damage[i]==0 and works.get(i,0)>0:return "Мост и стены уже отремонтированы."
			if silver<6 or g.gear.stock(1)<3:return "Для ремонта нужны 3 древесины и 6 серебра."
			g.town.data.silver-=6
			g.gear.materials[1]-=3
			g.politics.damage[i]=maxi(0,g.politics.damage[i]-25)
			works[i]=1
			_publish(i,"Починили настил и укрепили ворота.")
			return "Мост и стены отремонтированы. Груз снова идёт по короткой дороге."
		"deliver":
			if deliveries.get(i,-1)==today:return "Мастерская уже получила груз сегодня."
			var material:int=g.wild.resources(i)[0]
			if g.gear.stock(material)<2:return "Мастерской нужны 2 ед. · "+g.gear.label(material)
			g.gear.materials[material]-=2
			g.town.data.silver+=9+info.risk
			deliveries[i]=today
			g.politics._relation(g.politics.owner(i),1)
			g.realm.deliver(i,1)
			_publish(i,"Склад получил припасы для мастерской.")
			return "Груз сдан. Серебро +%d. Торговцы пополнили склад."%(9+info.risk)
	return ""

func _publish(i:int,message:String):
	caches.erase(i)
	g.politics._news(g.wild.hub_name(i)+" · "+message)
	g.save_game()

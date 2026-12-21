extends RefCounted

# Raw XP is stored once in the city section. Mastery continues on the same
# scale after level 100, but is not a character level for combat or unlocks.
const LIMIT:=100
const MASTERY:=20
const PREVIOUS_TOP:=6225
const MASTER_COST:=1500
const EDITION:=1

static func threshold(lv:int)->int:
	lv=clampi(lv,1,LIMIT)
	if lv<=3:return (lv-1)*100
	if lv<=10:
		var start:=lv-3
		return 200+200*start+5*start*(start-1)
	var n:=lv-10
	@warning_ignore("integer_division")
	return 1810+270*n+3*n*(n-1)/2

static func level(xp:int)->int:
	var low:=1
	var high:=LIMIT+1
	while low+1<high:
		var middle:=(low+high)>>1
		if xp>=threshold(middle):low=middle
		else:high=middle
	return low

static func mastery(xp:int)->int:
	return clampi(floori((xp-threshold(LIMIT))/float(MASTER_COST)),0,MASTERY)

# Saves through 0.15 earned 100 XP per level, then 105, 110, ... 250.
# Keep both the level and progress within the level. Excess above the old
# cap becomes a reserve, paid as a bonus only when new XP is actually earned.
static func migrate(xp:int)->int:
	if xp<200:return maxi(0,xp)
	if xp>=PREVIOUS_TOP:return threshold(40)
	for lv in range(1,40):
		var price:=100 if lv<10 else 105+(lv-10)*5
		if xp<price:
			@warning_ignore("integer_division")
			return threshold(lv)+xp*(threshold(lv+1)-threshold(lv))/price
		xp-=price
	return threshold(40)

# Keep the first 40 levels compatible with the previous hero and monster
# curves. A smaller step thereafter contains both quadratic enemy stats
# and hero power while still granting health and mana at every level.
static func rank(lv:int)->float:
	return mini(lv,40)-1.+maxi(0,lv-40)/3.

# A fixed price list for gear and materials still uses 40 regional
# bands. The same conversion is used for income and lodging.
static func tier(lv:int)->int:
	return mini(lv,20)+floori(maxi(0,lv-20)/4.)

static func scene_level(base:int,hero:int,chapter:int,boss:bool)->int:
	# Revisited cities still offer a fight late in the saga. The story
	# entrance also works for heroes arriving early by a peaceful route.
	var floor_lv:=clampi(floori(chapter/3.),1,maxi(1,hero-3))
	return clampi(base,floor_lv,mini(LIMIT,hero+2+int(boss)))

# Let the player learn against the first den with only basic attacks.
# Later wardens can survive the initial burst from all four slots.
static func warden_scale(lv:int)->float:
	return 1.+minf(1.8,maxi(0,lv-5)*.12)

static func field_reward(lv:int,elite:bool,boss:bool)->int:
	if boss:return 66+lv
	if elite:return 29+floori(lv*.35)
	return 10+floori(lv*.16)

static func dungeon_reward(lv:int,boss:bool)->int:
	return 126+lv*2 if boss else 11+floori(lv*.19)

static func siege_reward(lv:int)->int:return 120+lv
static func discovery_reward(old_tier:int)->int:return roundi((65+old_tier*4)*.4)
static func side_reward(xp:int)->int:return mini(95,xp)+roundi(maxi(0,xp-95)*.15)

static func adjusted(xp:int,hero:int,foe:int)->int:
	# Preserve materials and coins from weak enemies. XP drops sharply once
	# the player is more than five levels ahead. Never invalidate a kill.
	if foe+5>=hero:return xp
	return maxi(1,roundi(xp*maxf(.045,1.-(hero-foe-5)*.12)))

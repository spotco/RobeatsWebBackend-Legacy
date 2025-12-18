var Difficulty = {
	Beginner: 0,
	Novice: 1,
	Amateur: 2,
	Pro: 3,
	Star: 4
}
var Color = {
	Blue: 0,
	Green: 1,
	Orange: 2,
	Purple: 3,
	Red: 4
}
var ColorValueToName = {}
Object.keys(Color).forEach(function(color_name){ ColorValueToName[Color[color_name]] = color_name; })

var CurrencyType = {
	Coins: 0,
	Stars: 1
}
var RewardType = {
	Coins: 0,
	Stars: 1,
	Gems: 2,
	Tokens: 3,
	Special: 4,
	UseRewardDescriptionInfo: 5
}
var MissionType = {
	CompleteMatch: 0,
	WinMatch: 1,
	Score: 2,
	Rank: 3,
	Cheer: 4,
	NoteMachine: 5,
	StarMachine: 6,
	UpgradeGear: 7,
	PointTotal: 8,
	CombineSong: 9,
	ScaledScore: 10,
	NoMiss: 11,
	LikeCustomMap: 12
}
var AudioMod = {
	Normal: 0,
	Hard: 1,
	Easy: 2
}
var Rank = {
	APlus: 4,
	A: 3,
	B: 2,
	C: 1,
	F: 0
}
var DayEventType = {
	ArtistEvent: 8,
	VIPSale: 0,
	CoinSale: 1,
	StarSale: 2,
	PackSale: 3,
	RBChallenge: 4,
	RBSwordHunt: 5,
	SongLaunch: 6,
	HolidayEvent: 7,
	HalloweenCountdown: 9,
	UpgradeSale: 10,
	CraftSale: 11,
	MiniSale: 12
}

function day_items_get_artistevent_info(tar_day_items) {
	var has_artistevt = false
	var artistevt_id = -1
	var artistevt_day = -1
	
	tar_day_items.forEach(function(itr_day_item) {
		if (itr_day_item.Param1 == DayEventType.ArtistEvent) {
			has_artistevt = true
			artistevt_id = itr_day_item.Param2
			artistevt_day = itr_day_item.Param3
		}
	})
	return {has_artistevt:has_artistevt, artistevt_id:artistevt_id, artistevt_day:artistevt_day}
}

var MaterialType = {
	Material: 1,
	FeverIcon: 2,
	Blueprint: 3
}

function array_random_i(array) {
	return Math.floor(Math.random() * array.length)
}
function array_random(array) {
	return array[array_random_i(array)]
}
function array_contains(array, needle) {
	return array.indexOf(needle) != -1
}
function array_insert_unique(array, needle) {
	if (!array_contains(array, needle)) {
			array.push(needle)
	}
}
function array_remove(array, needle) {
	var index_of = array.indexOf(needle)
	while (index_of != -1) {
		array.splice(index_of, 1)
		index_of = array.indexOf(needle)
	}
}

var util = {}

util.shuffle_array = function(a) {
	var j, x, i;
	for (i = a.length - 1; i > 0; i--) {
		j = Math.floor(Math.random() * (i + 1));
		x = a[i];
		a[i] = a[j];
		a[j] = x;
	}
	return a
}

util.shuffled_push_arrays = function(destination, sources) {
	var shuf = []
	for (var j = 0; j < sources.length; j++) {
		var source = sources[j]
		for (var i = 0; i < source.length; i++) shuf.push(source[i])
	}
	util.shuffle(shuf)
	for (var i = 0; i < shuf.length; i++) destination.push(shuf[i])
}

util.comma_value = function(amount) {
	return amount.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}
function InfoDb() {
	var self = {}

	var _id_to_songdb = {} //{SongID: 3, Name: "MondayNightMonsters3", Difficulty: 1, AudioMod: 0, AudioCoverImg: "rbxassetid://698514069"}
	var _id_to_equipdb = {} //{EquipmentID: 7, Name: "Goonie's Disco Glasses", Slot: 4, Tier: 1, Craftable: false}
	var _id_to_dancedb = {} //{DanceId: 7, Name: "Stank Leg", Default: false, Rarity: 0}
	var _id_to_songpack = {} //{"Name": "Halloween Song Pack", "SaleId": 1, "SongKeys": [...], "Limited": true }
	var _id_to_materialdb = {} //{MaterialID: 1, Name: "Small Blue Note", Tier: 1, MaterialType: 1}
	var _id_to_titledb = {} //{Name: "...", TitleID: 1}
	var _id_to_artistevent = {} //,{"EventId":33,"Name":"Feat. Laur","SongKeys":[...]}
	
	var _available_songnames = []
	var _all_songnames = []
	var _available_gearnames = []
	var _available_dancenames = []
	
	function initialize_from_db_data(db_data) {
		var songdb_data = db_data.SongDatabaseData
		var equipdb_data = db_data.EquipmentDatabaseData
		var dancedb_data = db_data.DanceDatabaseData
		
		for (var i = 0; i < songdb_data.length; i++) {
			var itr = songdb_data[i]
			if (itr.Name != null) {
				_id_to_songdb[itr.SongID] = itr
			}
		}
		for (var i = 0; i < equipdb_data.length; i++) {
			var itr = equipdb_data[i]
			_id_to_equipdb[itr.EquipmentID] = itr
		}
		for (var i = 0; i < dancedb_data.length; i++) {
			var itr = dancedb_data[i]
			_id_to_dancedb[itr.DanceId] = itr
		}
		
		var titledb_data = db_data.TitleDatabaseData
		for (var i = 0; i < titledb_data.length; i++) {
			var itr = titledb_data[i]
			_id_to_titledb[itr.TitleID] = itr
		}

		_available_songnames = Object.keys(_id_to_songdb).filter(function(key){
			return _id_to_songdb[key].AudioMod == 0 && _id_to_songdb[key].Difficulty > 0 && _id_to_songdb[key].VIP != true
		}).map(function(key){
			return _id_to_songdb[key].Name
		})
		_all_songnames = Object.keys(_id_to_songdb).map(function(key) { return _id_to_songdb[key].Name })

		_available_gearnames = Object.keys(_id_to_equipdb).filter(function(key){
			return _id_to_equipdb[key].Tier > 0
		}).map(function(key){
			return _id_to_equipdb[key].Name
		})
		
		_available_dancenames = Object.keys(_id_to_dancedb).filter(function(key){
			return _id_to_dancedb[key].Default == false
		}).map(function(key){
			return _id_to_dancedb[key].Name
		})
		
		for (var i = 0; i < db_data.SongPackData.length; i++) {
			var itr = db_data.SongPackData[i]
			_id_to_songpack[itr.SaleId] = itr
		}
		
		db_data.ArtistEventData.forEach(function(itr_artisteventdata) {
			_id_to_artistevent[itr_artisteventdata.EventId] = itr_artisteventdata	
		})
		
		db_data.MaterialDatabaseData.forEach(function(itr_materialdb) {
			_id_to_materialdb[itr_materialdb.MaterialID] = itr_materialdb
		})
		
		_params.out(`InfoDb initialized: SongDatabaseData(${Object.keys(db_data.SongDatabaseData).length}) EquipmentDatabaseData(${Object.keys(db_data.EquipmentDatabaseData).length}) DanceDatabaseData(${Object.keys(db_data.DanceDatabaseData).length}) SongPackData(${Object.keys(db_data.SongPackData).length}) MaterialDatabaseData(${Object.keys(db_data.MaterialDatabaseData).length}) TitleDatabaseData(${Object.keys(db_data.TitleDatabaseData).length}) ArtistEventData(${Object.keys(db_data.ArtistEventData).length})`)
	}
	
	// initialize from web db data
	self.initialize = function(callback) {
		SPRequest.get_json("/liveops/get_data", function(success, str, db_data) {
			initialize_from_db_data(db_data);
			callback();
		})
	}
	
	// initialize from LiveOpsData/Data (Datastore)
	self.ds_data_updated_time = "None"
	self.initialize_ds = function(callback) {
		if (_params.pw().length == 0) {
			return _params.out("Error: API key is required to load InfoDb from Datastore.");
		}
		SPRequest.get_json_with_params(
			"/liveops_ds/get_data", 
			{
				__apikey: _params.pw(),
			},
			function(success, str, db_data) {
				if (!success || typeof db_data.value != "object") {
					_params.out("Error fetching InfoDb data from datastore:\n" + str);
					return;
				}
				self.ds_data_updated_time = db_data.value.Time;
				initialize_from_db_data(db_data.value);
				callback();
			}
		);
	}
	
	self.contains_songkey = function(songkey) { return _id_to_songdb[songkey] != null }
	self.songkey_to_songdata = function(songkey) {
		return _id_to_songdb[songkey]
	}
	self.songkey_prop = function(songkey,prop) {
		var keys = Object.keys(_id_to_songdb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_songdb[keys[i]]
			if (itr.SongID == songkey) return itr[prop];
		}
		return -1;
	}
	self.get_available_songnames = function() {
		return _available_songnames
	}
	self.get_all_songnames = function() {
		return _all_songnames
	}
	self.songname_to_songkey = function(name) {
		var keys = Object.keys(_id_to_songdb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_songdb[keys[i]]
			if (itr.Name == name) return Number(keys[i]);
		}
		return -1;
	}
	self.all_songs = function() {
		return Object.keys(_id_to_songdb).map(function(key){ return _id_to_songdb[key]; })
	}
	self.all_song_keys = function() {
		return Object.keys(_id_to_songdb)
	}
	self.all_non_vip_songs = function() {
		var rtv = self.all_songs()
		return rtv.filter(function(itr){
			return itr.VIP != true && itr.Priority >= 2 && itr.Difficulty > 0
		})
	}
	
	self.songkey_all_modes_set = function(songkey) {
		var rtv = {}
		var songkey_name = _params._info_db.songkey_prop(songkey, "Name")
		
		var songkey_normal_name = songkey_name.slice(0,-1) + "1"
		var songkey_normal = _params._info_db.songname_to_songkey(songkey_normal_name)
		if (songkey_normal != -1) {
			rtv[songkey_normal] = AudioMod.Normal
		}
		
		var songkey_hard_name = songkey_name.slice(0,-1) + "2"
		var songkey_hard = _params._info_db.songname_to_songkey(songkey_hard_name)
		if (songkey_hard != -1) {
			rtv[songkey_hard] = AudioMod.Hard
		}
		
		var songkey_easy_name = songkey_name.slice(0,-1) + "3"
		var songkey_easy = _params._info_db.songname_to_songkey(songkey_easy_name)
		if (songkey_easy != -1) {
			rtv[songkey_easy] = AudioMod.Easy
		}
		return rtv
	}
	self.songkey_all_modes_list = function(songkey) {
		var rtv = []
		var all_modes_set = self.songkey_all_modes_set(songkey)
		Object.keys(all_modes_set).forEach(function(key_str){
			rtv[all_modes_set[key_str]] = parseInt(key_str)
		})
		return rtv
	}
	self.songkey_color_list = function(songkey) {
		var rtv = [];
		var color1 = _params._info_db.songkey_prop(songkey, "Color1");
		if (color1 != -1) {
			rtv.push(color1)
		}
		var color2 = _params._info_db.songkey_prop(songkey, "Color2");
		if (color2 != -1) {
			rtv.push(color2)
		}
		return rtv
	}
	
	// ---------------------------------------------------------------
	self.contains_equipment = function(equipmentkey) { return _id_to_equipdb[equipmentkey] != null }
	self.equipmentkey_prop = function(equipmentkey,prop) {
		var keys = Object.keys(_id_to_equipdb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_equipdb[keys[i]]
			if (itr.EquipmentID == equipmentkey) return itr[prop];
		}
		return -1;
	}
	self.get_available_equipmentnames = function() {
		return _available_gearnames
	}
	self.equipname_to_equipmentid = function(name) {
		var keys = Object.keys(_id_to_equipdb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_equipdb[keys[i]]
			if (itr.Name == name) return keys[i];
		}
		return -1;
	}
	self.all_equipment = function() {
		return Object.keys(_id_to_equipdb).map(function(key){ return _id_to_equipdb[key]; })
	}
	self.get_equipment_info_for_key = function(equipmentkey) { return _id_to_equipdb[equipmentkey] }

	// ---------------------------------------------------------------

	self.dancekey_prop = function(dancekey,prop) {
		var keys = Object.keys(_id_to_dancedb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_dancedb[keys[i]]
			if (itr.DanceId == dancekey) return itr[prop];
		}
		return -1;
	}
	self.get_available_dancenames = function() {
		return _available_dancenames
	}
	self.dancename_to_danceid = function(name) {
		var keys = Object.keys(_id_to_dancedb);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_dancedb[keys[i]]
			if (itr.Name == name) return keys[i];
		}
		return -1;
	}
	self.all_dances = function() {
		return Object.keys(_id_to_dancedb).map(function(key){ return _id_to_dancedb[key]; })
	}
	
	// ---------------------------------------------------------------
	
	self.songpackkey_prop = function(songpackkey,prop) {
		var keys = Object.keys(_id_to_songpack);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_songpack[keys[i]]
			if (itr.SaleId == songpackkey) return itr[prop];
		}
		return -1;
	}
	self.get_available_songpackkeys = function() {
		return Object.keys(_id_to_songpack).filter(function(songpackkey) {
			return _id_to_songpack[songpackkey].Limited == false
		})
	}
	self.get_all_songpacknames = function() {
		return Object.keys(_id_to_songpack).map(function(songpackkey) {
			return _id_to_songpack[songpackkey].Name
		})
	}
	self.songpackname_to_songpackid = function(name) {
		var keys = Object.keys(_id_to_songpack);
		for (var i = 0; i < keys.length; i++) {
			var itr = _id_to_songpack[keys[i]]
			if (itr.Name == name) return keys[i];
		}
		return null;
	}
	
	// ---------------------------------------------------------------
	
	self.artisteventkey_prop = function(artisteventkey,prop) {
		if (_id_to_artistevent[artisteventkey] == null) {
			if (prop == "SongKeys") {
				return []
			} else {
				return null
			}
		}
		return _id_to_artistevent[artisteventkey][prop]
	}
	self.get_available_artisteventkeys = function() {
		return Object.keys(_id_to_artistevent)
	}
	self.get_artistevent_songkeys = function(artisteventkey) {
		return _id_to_artistevent[artisteventkey].SongKeys
	}
	self.artisteventkey_get_name = function(artisteventkey) {
		if (_id_to_artistevent[artisteventkey] == null) { return "?" }
		return _id_to_artistevent[artisteventkey].Name
	}
	
	// ---------------------------------------------------------------
	self.contains_material = function(materialkey) { return _id_to_materialdb[materialkey] != null }
	self.materialkey_prop = function(materialkey,prop) { return _id_to_materialdb[materialkey][prop] }
	self.get_all_materialids = function() { return Object.keys(_id_to_materialdb).map(function(key_name) { return parseInt(key_name) })}
	self.materialname_to_materialid = function(name) {
		var rtv = -1
		Object.keys(_id_to_materialdb).forEach(function(material_id) {
			var material_info = _id_to_materialdb[material_id]
			if (material_info.Name == name) {
				rtv = material_id
			}
		})
		return rtv
	}
	// ---------------------------------------------------------------
	self.title_id_to_name = function(title_id) {
		return _id_to_titledb[title_id].Name
	}
	self.get_all_title_ids = function() {
		return Object.keys(_id_to_titledb)
	}

	return self
}

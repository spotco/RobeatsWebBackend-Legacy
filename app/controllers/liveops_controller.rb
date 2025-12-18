class LiveopsController < ApplicationController

	def liveops_view
		@page_title = "RoBeats LiveOps-Web"
		render :template => "liveops_view"
	end
	
	def get_data
		render :json => {
			:SongDatabaseData => get_songdatabase_data(),
			:EquipmentDatabaseData => get_equipmentdatabase_data(),
			:DanceDatabaseData => get_dancedatabase_data(),
			:SongPackData => get_songpack_data(),
			:MaterialDatabaseData => get_material_data(),
			:TitleDatabaseData => get_title_data(),
			:ArtistEventData => get_artist_event_data()
		}
	end
	
	def get_title_data
		rtv = []
		TitleDatabase.all.order("title_id asc").each { |itr|
			rtv.push({
				"Name" => itr.name,
				"TitleID" => itr.title_id
			})
		}
		return rtv
	end

	def get_songdatabase_data
		rtv = []
		SongDatabase.all.each { |itr|
			if itr.songid == 0
				next
			end
			rtv.push({
				"SongID" => itr.songid,
				"Name" => itr.songname,
				"Difficulty" => itr.difficulty,
				"AudioMod" => itr.audiomod,
				"AudioCoverImg" => itr.audiocoverimg,
				"VIP" => itr.vip,
				"Priority" => itr.priority,
				"Color1" => itr.color1,
				"Color2" => itr.color2
			})
		}
		return rtv
	end

	def get_equipmentdatabase_data
		rtv = []
		EquipmentDatabase.all.each { |itr|
			rtv.push({
				"EquipmentID" => itr.equipmentid,
				"Name" => itr.name,
				"Slot" => itr.slot,
				"GearPower" => itr.gearpower,
				"Tier" => itr.tier,
				"Craftable" => itr.craftable
			})
		}
		return rtv
	end
	
	def get_dancedatabase_data
		rtv = []
		DanceDatabase.all.each { |itr|
			rtv.push({
				"DanceId" => itr.dance_id,
				"Name" => itr.name,
				"Default" => itr.default,
				"Rarity" => itr.rarity
			})
		}
		return rtv
	end
	
	def get_songpack_data
		rtv = []
		SaleSongPack.all.each { |itr|
			songkeys = []
			itr.sale_song_pack_items.each { |itr_item|
				songkeys.push(SongDatabase.songkey_for_songdatabase_id(itr_item.song_database_id))
			}
			rtv.push({
				"Name" => itr.name,
				"CoverImg" => itr.cover_img,
				"Description" => itr.description,
				"SaleId" => itr.sale_id,
				"SongKeys" => songkeys,
				"Limited" => itr.limited
			})
		}
		return rtv
	end
	
	def get_artist_event_data
		rtv = []
		ArtistEvent.all.each { |itr|
			songkeys = []
			itr.artist_event_songs.each { |itr_item|
				songkeys.push(SongDatabase.songkey_for_songdatabase_id(itr_item.song_database_id))
			}
			rtv.push({
				"EventId" => itr.event_id,
				"Name" => itr.name,
				"SongKeys" => songkeys
			})
		}
		return rtv
	end
	
	def get_material_data
		rtv = []
		MaterialDatabase.all.each { |itr|
			rtv.push({
				"MaterialID" => itr.material_id,
				"Name" => itr.name,
				"Tier" => itr.tier,
				"MaterialType" => itr.material_type
			})
		}
		return rtv
	end
	
	def get_day_event
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		
		rtv = []
		DayEvent.where(:day => tar_day_id).order(:event_id).each { |itr_item|
			rtv.push({
				:EventId => itr_item.event_id,
				:Param1 => itr_item.param1,
				:Param2 => itr_item.param2,
				:Param3 => itr_item.param3,
				:Msg => itr_item.msg
			})
		}
		render :json => {
			:Day => tar_day_id,
			:Events => rtv
		}
	end
	
	def create_day_event
		verify_password(params[:pw])

		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end
		
		existing_day_event_ids = {}
		DayEvent.where(:day => tar_day_id).each { |itr_day_event|
			existing_day_event_ids[itr_day_event.id] = true
		}
		
		json_blob = JSON.parse(params[:json].to_s, {:symbolize_names => true})
		json_blob.each { |day_event|
			event_id = day_event[:EventId].to_i
			param1 = day_event[:Param1].to_i
			param2 = day_event[:Param2].to_i
			param3 = day_event[:Param3].to_i
			msg = day_event[:Msg].to_s
			
			tar_day_event = DayEvent.find_or_create_by(:day => tar_day_id, :event_id => event_id)
			tar_day_event.param1 = param1
			tar_day_event.param2 = param2
			tar_day_event.param3 = param3
			tar_day_event.msg = msg
			
			if !tar_day_event.valid?
				throw tar_day_event.errors.full_messages
			end
			
			tar_day_event.save()
			existing_day_event_ids.delete(tar_day_event.id)
		}
		
		existing_day_event_ids.each { |id, _|
			DayEvent.where(:id => id).destroy_all()
		}
		
		notify_data_updated()
		
		render :plain => "ok"
	end
end

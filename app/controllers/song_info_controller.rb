require_dependency 'util'
require_dependency 'data_update'

class SongInfoController < ApplicationController

	def update
		verify_api_password()
		if params[:update].nil?
			throw "ERR: needs update"
		end
		
		did_update, update_time, table_data_hash = is_updated_data(controller_name(), params[:update].to_json)
		if did_update
			params[:update].each { |itr|
				if itr["songid"].nil? || itr["songname"].nil?
					throw "update must have songid and songname"
				end
				
				param_songid = itr["songid"].to_i
				
				tar_songdb = SongDatabase.find_or_create_by(:songid => param_songid)
				
				tar_songdb.songname = itr["songname"].to_s
				tar_songdb.difficulty = itr["difficulty"].to_i
				tar_songdb.audiomod = itr["audiomod"].to_i
				tar_songdb.audiocoverimg = itr["audiocoverimg"].to_s
				tar_songdb.vip = itr["vip"].to_b
				tar_songdb.priority = itr["priority"].to_i
				if itr["color1"] != nil then
					tar_songdb.color1 = itr["color1"].to_i
				end
				if itr["color2"] != nil then
					tar_songdb.color2 = itr["color2"].to_i
				end
				if itr["is_remix"] != nil then
					tar_songdb.is_remix = itr["is_remix"].to_i
				end
				
				tar_songdb.save()
			}
			SongDatabase.clear_cache()
		end

		render :json => {
			:DidUpdate => did_update,
			:UpdateTime => update_time,
			:Hash => table_data_hash
		}
	end
	
	def song_pack_update
		verify_api_password()
		if params[:update].nil?
			throw "ERR: needs update"
		end
		
		did_update_songpack = true
		update_time = ""
		did_update_songpack, update_time = is_updated_data(controller_name() + "SongPack", params[:update].to_json)
		if did_update_songpack
			params[:update].each { |itr|
				name = itr[:Name].to_s
				cover_img = itr[:CoverImg].to_s
				description = itr[:Description].to_s
				sale_id = itr[:SaleId].to_i
				limited = itr[:Limited].to_b
				
				tar_salesongpack = SaleSongPack.find_or_create_by(:sale_id => sale_id)
				tar_salesongpack.name = name
				tar_salesongpack.cover_img = cover_img
				tar_salesongpack.description = description
				tar_salesongpack.limited = limited
				tar_salesongpack.save()
				
				songkeys_to_remove = Set.new
				tar_salesongpack.sale_song_pack_items.each { |itr_pack_item|
					songkeys_to_remove.add(SongDatabase.songkey_for_songdatabase_id(itr_pack_item.song_database_id))
				}
				
				itr[:SongKeys].each { |itr_songkey|
					songkeys_to_remove.delete(itr_songkey)
					itr_item = SaleSongPackItem.find_or_create_by(:sale_song_pack_id => tar_salesongpack.id, :song_database_id => SongDatabase.songdatabase_id_for_songkey(itr_songkey))
					itr_item.save()
				}
				
				songkeys_to_remove.each { |itr_songkey|
					SaleSongPackItem.where(
						:sale_song_pack_id => tar_salesongpack.id,
						:song_database_id => SongDatabase.songdatabase_id_for_songkey(itr_songkey)
					).destroy_all()
				}
			}
		end
		
		did_update_artistevent = false
		if params[:artistevent] != nil then
			did_update_artistevent, update_time = is_updated_data(controller_name() + "ArtistEvent", params[:artistevent].to_json)
			if did_update_artistevent
				params[:artistevent].each { |itr|
					param_event_id = itr["EventId"].to_i
					tar_artist_event = ArtistEvent.find_or_create_by(:event_id => param_event_id)
					tar_artist_event.name = itr["Name"].to_s
					tar_artist_event.save()
					
					songkeys_to_remove = Set.new
					tar_artist_event.artist_event_songs.each { |itr_event_song|
						songkeys_to_remove.add(SongDatabase.songkey_for_songdatabase_id(itr_event_song.song_database_id))
					}
					
					itr[:SongList].each { |itr_songkey|
						songkeys_to_remove.delete(itr_songkey)
						itr_item = ArtistEventSong.find_or_create_by(:artist_event_id => tar_artist_event.id, :song_database_id => SongDatabase.songdatabase_id_for_songkey(itr_songkey))
						itr_item.save()
					}
					
					songkeys_to_remove.each { |itr_songkey|
						ArtistEventSong.where(
							:artist_event_id => tar_artist_event.id,
							:song_database_id => SongDatabase.songdatabase_id_for_songkey(itr_songkey)
						).destroy_all()
					}
				}
			end
		end
		
		render :json => {
			:DidUpdate => did_update_songpack || did_update_artistevent,
			:UpdateTime => update_time
		}
	end

end

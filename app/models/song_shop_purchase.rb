require_dependency 'playerblob_list_type'

class SongShopPurchase < ApplicationRecord
	extend PlayerblobListType
	
	#   int count
	#   int day

	belongs_to :song_shop_sale
	belongs_to :player

	def self.get_purchase_of_player_and_sale(tar_player,tar_song_shop_sale)
		rtv = SongShopPurchase.where(:player_id => tar_player.id, :song_shop_sale_id => tar_song_shop_sale.id).first
		if rtv == nil
			rtv = SongShopPurchase.new()
			rtv.player_id = tar_player.id
			rtv.song_shop_sale_id = tar_song_shop_sale.id
			rtv.day = tar_song_shop_sale.day
			rtv.count = 0
			if rtv.valid? == false
				throw rtv.errors.full_messages
			end
			rtv.save()
		end
		return rtv
	end
	
	# -- Override
	def self.get_unique_key() 
		return :SaleId
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		saleid = item[:UniqueKey]
		count = item[:Value][:Count]
		
		tar_sale = SongShopSale.where(:day => dayid, :sale_id => saleid).first
		throw "saleid(%d) dayid(%d) not found" % [saleid, dayid] if tar_sale.nil?
		
		tar_element = SongShopPurchase.find_or_create_by(:player_id => tar_player.id, :song_shop_sale_id => tar_sale.id)
		tar_element.count = count
		tar_element.day = dayid
		
		if !tar_element.valid?
			throw tar_element.errors.full_messages
		end
		
		tar_element.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		saleid = item[:UniqueKey]
		
		tar_sale = SongShopSale.where(:day => dayid, :sale_id => saleid).first
		throw "saleid(%d) dayid(%d) not found" % [saleid, dayid] if tar_sale.nil?
		
		tar_elements = SongShopPurchase.where(:player_id => tar_player.id, :song_shop_sale_id => tar_sale.id)
		tar_elements.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		saleid = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		tar_sale = SongShopSale.where(:day => dayid, :sale_id => saleid).first
		throw "saleid(%d) dayid(%d) not found" % [saleid, dayid] if tar_sale.nil?
		
		tar_element = SongShopPurchase.where(:player_id => tar_player.id, :song_shop_sale_id => tar_sale.id).first
		if property == :Count
			tar_element.count = value
		elsif property == :DayID
		else
			throw property
		end
		
		tar_element.save()
	end

	# -- Override
	def self.validate_list_element(itr)
		throw :SaleId if !itr[:SaleId].is_a?(Integer)
		throw :Count if !itr[:Count].is_a?(Integer)
		throw :DayID if !itr[:DayID].is_a?(Integer)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		SongShopPurchase.where(:day => dayid, :player_id => tar_player.id).each { |element|
			playerblob.SongShopDayInfo.push({ 
				:SaleId => element.song_shop_sale.sale_id, 
				:Count => element.count,
				:DayID => dayid
			})
		}
	end

	# -- Override
	def self.validate_properties_from_json(properties_list)
		properties_list.each { |itr_song_shop_purchase|
			if itr_song_shop_purchase[:DayID].nil?
				itr_song_shop_purchase[:DayID] = get_day_id()
			end
		}
	end
	
end

require_dependency 'playerblob_list_type'

class MarketplaceSale < ApplicationRecord
	extend PlayerblobListType
	
		# add_reference :marketplace_sales, :player, foreign_key: true
		# add_reference :marketplace_sales, :material_database, foreign_key: true
		# add_column :marketplace_sales, :index, :integer, :default => 0
		# add_column :marketplace_sales, :count, :integer, :default => 0
		# add_column :marketplace_sales, :start_date, :integer, :default => 0
		# add_column :marketplace_sales, :price, :integer, :default => 0
		# add_column :marketplace_sales, :purchased, :bool, :default => false
		# add_column :marketplace_sales, :purchased_by, :string, :default => ""
		
		#{"Index":0,"MaterialID":0,"Count":0,"StartDate":0,"Price":0,"Purchased":false,"PurchasedBy":""}
	
	belongs_to :player
	belongs_to :material_database

	# -- Override
	def self.get_unique_key() 
		return :Index
	end
	
	# -- Override
	def self.changelist_add_item(item, tar_player, dayid)
		sale_index = item[:UniqueKey]
		tar_sale = MarketplaceSale.find_or_create_by(
			:player_id => tar_player.id,
			:index => sale_index
		)
		tar_sale.material_database_id = MaterialDatabase.material_id_to_dbid(item[:Value][:MaterialID])
		tar_sale.count = item[:Value][:Count]
		tar_sale.start_date = item[:Value][:StartDate]
		tar_sale.price = item[:Value][:Price]
		tar_sale.purchased = item[:Value][:Purchased]
		tar_sale.purchased_by = item[:Value][:PurchasedBy]
		
		if !tar_sale.valid?
			throw tar_sale.errors.full_messages
		end
		
		tar_sale.save()
	end
	
	# -- Override
	def self.changelist_remove_item(item, tar_player, dayid)
		sale_index = item[:UniqueKey]
		tar_sales = MarketplaceSale.where(
			:player_id => tar_player.id,
			:index => sale_index
		)
		tar_sales.destroy_all()
	end
	
	# -- Override
	def self.changelist_modify_item(item, tar_player, dayid)
		sale_index = item[:UniqueKey]
		property = item[:Property]
		value = item[:Value]
		
		tar_sale = MarketplaceSale.where(			
			:player_id => tar_player.id,
			:index => sale_index
		).first
		throw "no MarketplaceSale where player(%d) sale_index(%d)" % [tar_player.id, sale_index] if tar_sale.nil?
		
		if property == :MaterialID
			tar_sale.material_database_id = MaterialDatabase.material_id_to_dbid(value)
		elsif property == :Count
			tar_sale.count = value
		elsif property == :StartDate
			tar_sale.start_date = value
		elsif property == :Price
			tar_sale.price = value
		elsif property == :Purchased
			tar_sale.purchased = value
		elsif property == :PurchasedBy
			tar_sale.purchased_by = value
		else
			throw property
		end
		
		if !tar_sale.valid?
			throw tar_sale.errors.full_messages
		end
		
		tar_sale.save()
	end
	
	# -- Override
	def self.validate_list_element(itr)
		throw :MaterialID if !MaterialDatabase.material_id_exists(itr[:MaterialID])
		throw :Index if !itr[:Index].is_a?(Integer)
		throw :Count if !itr[:Count].is_a?(Integer)
		throw :StartDate if !itr[:StartDate].is_a?(Integer)
		throw :Price if !itr[:Price].is_a?(Integer)
		throw :Purchased if !itr[:Purchased].is_a?(Boolean)
		throw :PurchasedBy if !itr[:PurchasedBy].is_a?(String)
	end
	
	# -- Override
	def self.create_playerblob_from_database(playerblob, tar_player, rbxid, dayid)
		tar_player.marketplace_sales.each { |element|
			playerblob.MarketSales.push({
				:Index => element.index,
				:MaterialID => element.material_database.material_id,
				:Count => element.count,
				:StartDate => element.start_date,
				:Price => element.price,
				:Purchased => element.purchased,
				:PurchasedBy => element.purchased_by
			})
		}
	end
	
	# -- Override
	def self.get_partial_for_rbxid(rbxid)
		return redis_get_obj(self.cache_partial_key_for_rbxid(rbxid))
	end
	
	# -- Override
	def self.write_partial_for_playerblob_rbxid(playerblob, rbxid)
		redis_set_obj(self.cache_partial_key_for_rbxid(rbxid), playerblob.MarketSales, $PARTIAL_EXPIRE_TIME)
	end
end

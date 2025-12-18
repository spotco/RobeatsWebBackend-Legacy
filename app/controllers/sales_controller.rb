require_dependency 'util'

class SalesController < ApplicationController

	def sales_view
		render :template => "sales_view"
	end

	def create_sales
		verify_password(params[:pw])

		json_blob = JSON.parse(params[:json].to_s)
		json_blob.each { |day_sales|
			sale_day = day_sales["SaleDay"]
			day_sales["AvailableItems"].each { |itr_item|
				sale_id = itr_item["SaleId"]
				song_key = itr_item["SongKey"]
				tar_songdatabase = SongDatabase.find_by(songid: song_key)
				if tar_songdatabase == nil then
					throw "songkey not found"
				end

				sale_description = itr_item["SaleDescription"]
				price_type = itr_item["PriceType"]
				price_value = itr_item["PriceValue"]
				sale_combo_key = itr_item["SaleComboKey"]
				sale_image = itr_item["SaleImage"]
				if sale_id == nil || price_value == nil
					throw "json_blob missing params"
				end
				if price_type == nil then
					price_type = 0
				end

				song_shop_sale = SongShopSale.get_sale_of_day_and_saleid(sale_day, sale_id)
				song_shop_sale.song_key = song_key #nullable
				song_shop_sale.sale_description = sale_description #nullable
				song_shop_sale.price_type = price_type
				song_shop_sale.price_value = price_value
				song_shop_sale.sale_combo_key = sale_combo_key
				song_shop_sale.sale_image = sale_image
				song_shop_sale.save()
			}
		}
		
		notify_data_updated()

		render :plain => "ok"
	end

	def get_sales
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end

		rtv = []
		day_song_shop_sales = SongShopSale.where(:day => tar_day_id).where.not(song_key: nil)

		day_song_shop_sales.each { |itr_sale|
			if itr_sale.song_key != nil
				rtv.push({
					"SaleId" => itr_sale.sale_id,
					"SongKey" => itr_sale.song_key,
					"SaleDescription" => itr_sale.sale_description,
					"PriceType" => itr_sale.price_type,
					"PriceValue" => itr_sale.price_value,
					"SaleComboKey" => itr_sale.sale_combo_key,
					"SaleImage" => itr_sale.sale_image
				})
			end
		}

		render :json => {
			"SaleDay" => tar_day_id,
			"AvailableItems" => rtv
		}
	end

	def create_gear_sales
		verify_password(params[:pw])
		json_blob = JSON.parse(params[:json].to_s)
		json_blob.each { |day_sales|
			sale_day = day_sales["SaleDay"]
			day_sales["AvailableItems"].each { |itr_item|
				sale_id = itr_item["SaleId"]
				equipmentid = itr_item["EquipmentID"]
				price_type = itr_item["PriceType"]
				price_value = itr_item["PriceValue"]
				if sale_id == nil || price_value == nil || equipmentid == nil
					throw "json_blob missing params"
				end
				if price_type == nil then
					price_type = 0
				end
				
				gear_shop_sale = GearShopSale.get_sale_of_day_and_saleid(sale_day, sale_id)
				gear_shop_sale.price_type = price_type
				gear_shop_sale.price_value = price_value

				tar_equipmentdatabase = EquipmentDatabase.get_create_equipmentdatabase(equipmentid)
				gear_shop_sale.equipment_database_id = tar_equipmentdatabase.id
				
				material_id = itr_item["MaterialID"]
				if !material_id.nil? then
					tar_material = MaterialDatabase.where(:material_id => material_id.to_i).first
					if !tar_material.nil? then
						gear_shop_sale.material_database_id = tar_material.id
					else
						gear_shop_sale.material_database_id = nil
					end
					
				else
					gear_shop_sale.material_database_id = nil
				end
				
				gear_shop_sale.save()
			}
		}
		
		notify_data_updated()
		
		render :plain => "ok"
	end

	def get_gear_sales
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end

		rtv = []
		day_gear_shop_sales = GearShopSale.where(:day => tar_day_id).where.not(equipment_database_id: nil)

		day_gear_shop_sales.each { |itr_sale|
			if itr_sale.equipment_database_id != nil
				equipdb = itr_sale.equipment_database
				material_id = -1
				if !itr_sale.material_database.nil? then
					material_id = itr_sale.material_database.material_id
				end
				rtv.push({
					"SaleId" => itr_sale.sale_id,
					"EquipmentID" => equipdb.equipmentid,
					"PriceType" => itr_sale.price_type,
					"PriceValue" => itr_sale.price_value,
					"MaterialID" => material_id
				})
			end
		}

		render :json => {
			"SaleDay" => tar_day_id,
			"AvailableItems" => rtv
		}
	end
	
	def create_dance_sales
		verify_password(params[:pw])
		json_blob = JSON.parse(params[:json].to_s)
		json_blob.each { |day_sales|
			sale_day = day_sales["SaleDay"]
			day_sales["AvailableItems"].each { |itr_item|
				sale_id = itr_item["SaleId"]
				dance_id = itr_item["DanceId"]
				price_type = itr_item["PriceType"]
				price_value = itr_item["PriceValue"]
				if sale_id == nil || price_value == nil || dance_id == nil
					throw "json_blob missing params"
				end
				if price_type == nil then
					price_type = 0
				end

				dance_shop_sale = DanceShopSale.get_sale_of_day_and_saleid(sale_day, sale_id)
				dance_shop_sale.price_type = price_type
				dance_shop_sale.price_value = price_value

				tar_dancedatabase = DanceDatabase.where(:dance_id => dance_id).first
				dance_shop_sale.dance_database_id = tar_dancedatabase.id
				
				if dance_shop_sale.valid? == false
					throw dance_shop_sale.errors.full_messages
				end
				
				dance_shop_sale.save()
			}
		}
		notify_data_updated()
		render :plain => "ok"
	end
	
	def get_dance_sales
		tar_day_id = params[:dayid]
		if tar_day_id == nil then
			tar_day_id = get_day_id()
		else
			tar_day_id = tar_day_id.to_i
		end

		rtv = []
		day_dance_shop_sales = DanceShopSale.where(:day => tar_day_id).where.not(dance_database_id: nil)

		day_dance_shop_sales.each { |itr_sale|
			if itr_sale.dance_database_id != nil
				dancedb = itr_sale.dance_database
				rtv.push({
					"SaleId" => itr_sale.sale_id,
					"DanceId" => dancedb.dance_id,
					"PriceType" => itr_sale.price_type,
					"PriceValue" => itr_sale.price_value
				})
			end
		}

		render :json => {
			"SaleDay" => tar_day_id,
			"AvailableItems" => rtv
		}
	end

end

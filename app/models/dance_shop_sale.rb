class DanceShopSale < ApplicationRecord

	# add_column :dance_shop_sales, :day, :integer
	# add_column :dance_shop_sales, :price_type, :integer
	# add_column :dance_shop_sales, :price_value, :integer
	# add_column :dance_shop_sales, :sale_id, :integer
	# add_reference :dance_shop_sales, :dance_database, foreign_key: true
	
	belongs_to :dance_database, optional: true

	def self.get_sale_of_day_and_saleid(day,sale_id)
			rtv = DanceShopSale.where(:day => day, :sale_id => sale_id).first
			if rtv == nil
				rtv = DanceShopSale.new()
				rtv.day = day
				rtv.sale_id = sale_id
				if rtv.valid? == false
					throw rtv.errors.full_messages
				end
				rtv.save()
			end
			return rtv
	end
end

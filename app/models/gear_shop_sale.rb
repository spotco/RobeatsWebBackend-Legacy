require_dependency 'playerblob_list_type'

class GearShopSale < ApplicationRecord
	extend PlayerblobListType
	
  # day (int)
  # price_type (int)
  # price_value (int)
  # sale_id (int)

  has_many :gear_shop_purchases
  belongs_to :equipment_database, optional: true
  belongs_to :material_database, optional: true

  def self.get_sale_of_day_and_saleid(day,sale_id)
      rtv = GearShopSale.where(:day => day, :sale_id => sale_id).first
      if rtv == nil
        rtv = GearShopSale.new()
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

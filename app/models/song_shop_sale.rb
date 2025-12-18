class SongShopSale < ApplicationRecord

  # model songshopsale
  #   int day
  #   int price_type
  #   int price_value
  #   int song_key (TODO: this should be converted to a song_database)
  #   int sale_id
  #   string sale_description
  #   int sale_combo_key
  #   string sale_image

  has_many :song_shop_purchases, dependent: :destroy
  belongs_to :song_database, optional: true

  def self.get_sale_of_day_and_saleid(day,sale_id)
      rtv = SongShopSale.where(:day => day, :sale_id => sale_id).first
      if rtv == nil
        rtv = SongShopSale.new()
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

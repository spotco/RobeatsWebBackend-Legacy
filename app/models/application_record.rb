class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  def self.db_size()
    sql = "SELECT pg_total_relation_size('%s');" % [self.table_name]
    records_array = ActiveRecord::Base.connection.execute(sql)
    return records_array[0]['pg_total_relation_size']
  end
end

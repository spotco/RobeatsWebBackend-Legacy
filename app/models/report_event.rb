class ReportEvent < ApplicationRecord
  #evtid
  #param1 (int)
  #param2 (int)
  #errstr (string)
  belongs_to :server_instance, optional: true
  
  @@LAST_MODIFIED_TIME_MISMATCH = 5002
  def self.LAST_MODIFIED_TIME_MISMATCH() @@LAST_MODIFIED_TIME_MISMATCH end
  @@PLAYERBLOB_CACHE_VALIDATE_FAIL = 5003
  def self.PLAYERBLOB_CACHE_VALIDATE_FAIL() @@PLAYERBLOB_CACHE_VALIDATE_FAIL end
    
  def self.DAILY_MISSION_CHANGELIST_ADD_DAY_MISMATCH() return 5004 end
  def self.DAILY_MISSION_CHANGELIST_MODIFY_DAY_MISMATCH() return 5005 end
  def self.WEEKLY_MISSION_CHANGELIST_ADD_WEEK_MISMATCH() return 5006 end
  def self.WEEKLY_MISSION_CHANGELIST_MODIFY_WEEK_MISMATCH() return 5007 end
  def self.DAILY_MISSION_PRECHANGELIST_MISMATCH_DAY() return 5008 end
  def self.PURCHASE_GUILD_BONUS() return 5009 end
end

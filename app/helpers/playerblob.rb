require_dependency 'util'

class Playerblob
	include AttrAccessorWithDefault

	#---To add new property to playerblob---
	# add to initialize in playerblob.rb
	# add to INSTANCE_VAR_TO_MODEL_TYPE or INSTANCE_VAR_TO_PLAYERMODEL_VAR in playerblob.rb
	# implement PlayerblobListType methods

	def initialize
		attr_accessor_with_default :LastModifiedTime, 0
		
		attr_accessor_with_default :UserId, 0
		attr_accessor_with_default :TutorialStage, 0
		attr_accessor_with_default :SongInventory, []
		attr_accessor_with_default :CoinCurrency, 0
		attr_accessor_with_default :StarCurrency, 0
		attr_accessor_with_default :LastUpdatedDay, 0
		attr_accessor_with_default :SongShopDayInfo, []
		attr_accessor_with_default :Equipped, []
		attr_accessor_with_default :OwnedEquipment, []
		attr_accessor_with_default :GearShopDayInfo, []
		attr_accessor_with_default :MissionRank, 0
		attr_accessor_with_default :DayMissionProgress, []
		attr_accessor_with_default :MatchesLeft, 0
		attr_accessor_with_default :HasWarning, false
		attr_accessor_with_default :Warning, ""
		attr_accessor_with_default :Banned, false
		attr_accessor_with_default :JustLeftMatch, false
		attr_accessor_with_default :MatchLeavePenaltyEndTime, 0
		attr_accessor_with_default :CraftingMaterials, []
		attr_accessor_with_default :PlayerSettings, ""
		attr_accessor_with_default :CurrentTitleID, 0
		attr_accessor_with_default :OwnedTitles, []
		attr_accessor_with_default :WeekMissionProgress, []
		
		attr_accessor_with_default :BaseColor1, 1303294
		attr_accessor_with_default :BaseColor2, 1303294
		attr_accessor_with_default :BaseColor3, 1303294
		attr_accessor_with_default :BaseColor4, 1303294
		attr_accessor_with_default :FeverColor1, 16774239
		attr_accessor_with_default :FeverColor2, 16774239
		attr_accessor_with_default :FeverColor3, 16774239
		attr_accessor_with_default :FeverColor4, 16774239
		attr_accessor_with_default :FeverIcon, 0
		
		attr_accessor_with_default :VIPDay, 0
		
		attr_accessor_with_default :DanceEquipped, []
		attr_accessor_with_default :DanceOwned, []
		
		attr_accessor_with_default :ChallengePassPoints, 0
		attr_accessor_with_default :ChallengePassMonth, 0
		attr_accessor_with_default :ChallengePassMonthActivated, false
		attr_accessor_with_default :ChallengePassActiveTier, 0
		
		attr_accessor_with_default :MarketSales, []
		attr_accessor_with_default :SongLaunchClaimedID, 0
		
		attr_accessor_with_default :Loadouts, []
		
		attr_accessor_with_default :TeamBuffWeekID, 0
		attr_accessor_with_default :TeamBuffColor, 0
		attr_accessor_with_default :TeamBuffLevel, 0
		
		attr_accessor_with_default :ArtEvtID, 0
		attr_accessor_with_default :ArtEvtPoints, 0
		attr_accessor_with_default :ArtEvtClaimed, 0
		
		attr_accessor_with_default :OwnedPets, []
		attr_accessor_with_default :EquippedPets, []
		
		attr_accessor_with_default :LoginDayCount, 0
		attr_accessor_with_default :LoginDayID, 0
		attr_accessor_with_default :LoginMonthID, 0
		
		attr_accessor_with_default :TeamBonusWeekID, 0
		attr_accessor_with_default :TeamBonusClaimed, 0
		
		attr_accessor_with_default :TeamContCapDaySongMission, 0
		attr_accessor_with_default :TeamContCapDaySongMissionDayID, 0
		
		attr_accessor_with_default :CollectionInfoJson, ""
		
		attr_accessor_with_default :GSLvl, 0
		attr_accessor_with_default :LSLvl, 0
		
		attr_accessor_with_default :CPV2Points, 0
		attr_accessor_with_default :CPV2MonthID, 0
		attr_accessor_with_default :CPV2MonthUpgradeToVIP, false
		attr_accessor_with_default :CPV2DayID, 0
		attr_accessor_with_default :CPV2DayFlags, 0
		attr_accessor_with_default :CPV2WeekID, 0
		attr_accessor_with_default :CPV2WeekFlags, 0
		attr_accessor_with_default :CPV2StandardClaimedTier, 0
		attr_accessor_with_default :CPV2VIPClaimedTier, 0
		
		attr_accessor_with_default :MissionMPRewardFlag, 0
		attr_accessor_with_default :MissionMPRewardDayID, 0
	end
	# NOTE: if a new playerblob property is added, and then:
	#	[1] Player goes on new lua server to modify property
	#	[2] Player goes on old lua server and syncs playerblob
	#	[3] Playerblob will revert to default value
	#	(Make sure this is okay!)
	
	INSTANCE_VAR_TO_MODEL_TYPE = {
		:SongInventory => PlayerSongInventoryElement,
		:SongShopDayInfo => SongShopPurchase,
		:Equipped => PlayerEquippedElement,
		:OwnedEquipment => PlayerEquipmentInventoryElement,
		:GearShopDayInfo => GearShopPurchase,
		:DayMissionProgress => DailyMissionProgress,
		:CraftingMaterials => PlayerOwnedMaterial,
		:OwnedTitles => PlayerTitle,
		:WeekMissionProgress => WeeklyMissionProgress,
		:DanceOwned => PlayerOwnedDance,
		:DanceEquipped => PlayerEquippedDance,
		:MarketSales => MarketplaceSale,
		:Loadouts => PlayerLoadout,
		:OwnedPets => PlayerOwnedPet,
		:EquippedPets => PlayerEquippedPet,
	}
	def self.INSTANCE_VAR_TO_MODEL_TYPE() return INSTANCE_VAR_TO_MODEL_TYPE end

	INSTANCE_VAR_TO_SUB_MODEL_TYPES = {
		:OwnedEquipment => { :Upgrades => PlayerEquipmentInventoryElementUpgrade }
	}
	def instance_var_and_property_to_sub_model_type(instance_var, property_var)
		if INSTANCE_VAR_TO_SUB_MODEL_TYPES[instance_var].nil? then
			return false, nil
		end
		rtv = INSTANCE_VAR_TO_SUB_MODEL_TYPES[instance_var][property_var]
		return (!rtv.nil?), rtv
	end

	INSTANCE_VAR_TO_PLAYERMODEL_VAR = {
		:UserId => :rbxid,
		:TutorialStage => :tutorial_stage,
		:CoinCurrency => :coin_currency,
		:StarCurrency => :star_currency,
		:MissionRank => :mission_rank,
		:LastUpdatedDay => :last_updated_day,
		:MatchesLeft => :matches_left,
		:HasWarning => :has_warning,
		:Warning => :warning,
		:Banned => :banned,
		:JustLeftMatch => :just_left_match,
		:MatchLeavePenaltyEndTime => :match_leave_penalty_end_time,
		:PlayerSettings => :player_settings,
		:CurrentTitleID => :current_title_id,
		:BaseColor1 => :note_basecolor1,
		:BaseColor2 => :note_basecolor2,
		:BaseColor3 => :note_basecolor3,
		:BaseColor4 => :note_basecolor4,
		:FeverColor1 => :note_fevercolor1,
		:FeverColor2 => :note_fevercolor2,
		:FeverColor3 => :note_fevercolor3,
		:FeverColor4 => :note_fevercolor4,
		:FeverIcon => :note_fevericon,
		:VIPDay => :vip_day,
		:ChallengePassPoints => :challenge_pass_points,
		:ChallengePassMonth => :challenge_pass_month,
		:ChallengePassMonthActivated => :challenge_pass_month_activated,
		:ChallengePassActiveTier => :challenge_pass_active_tier,
		:SongLaunchClaimedID => :song_launch_claimed_id,
		:TeamBuffWeekID => :team_buff_weekid,
		:TeamBuffColor => :team_buff_color,
		:TeamBuffLevel => :team_buff_level,
		:ArtEvtID => :art_evt_id,
		:ArtEvtPoints => :art_evt_points,
		:ArtEvtClaimed => :art_evt_claimed,
		:LoginDayCount => :login_day_count,
		:LoginDayID => :login_day_id,
		:LoginMonthID => :login_month_id,
		:TeamBonusWeekID => :team_bonus_weekid,
		:TeamBonusClaimed => :team_bonus_claimed,
		:TeamContCapDaySongMission => :team_contribution_cap_daily_song_mission,
		:TeamContCapDaySongMissionDayID => :team_contribution_cap_daily_song_mission_dayid,
		:CollectionInfoJson => :collection_info_json,
		:GSLvl => :gear_slot_increase_level,
		:LSLvl => :loadout_slot_increase_level,
		:CPV2Points => :cpv2_points,
		:CPV2MonthID => :cpv2_month_id,
		:CPV2MonthUpgradeToVIP => :cpv2_month_upgrade_to_vip,
		:CPV2DayID => :cpv2_day_id,
		:CPV2DayFlags => :cpv2_day_flags,
		:CPV2WeekID => :cpv2_week_id,
		:CPV2WeekFlags => :cpv2_week_flags,
		:CPV2StandardClaimedTier => :cpv2_standard_claimed_tier,
		:CPV2VIPClaimedTier => :cpv2_vip_claimed_tier,
		:MissionMPRewardFlag => :mission_mp_reward_flag,
		:MissionMPRewardDayID => :mission_mp_reward_day_id,
	}
	def self.INSTANCE_VAR_TO_PLAYERMODEL_VAR() return INSTANCE_VAR_TO_PLAYERMODEL_VAR end

	def instance_var_to_model_type(var)
		rtv = INSTANCE_VAR_TO_MODEL_TYPE[var]
		throw var if rtv.nil?
		return rtv
	end

	def uniquekey_for_instance_var(var)
		return instance_var_to_model_type(var).get_unique_key()
	end

	def instance_var_to_playermodel_var(playerblob_var)
		rtv = INSTANCE_VAR_TO_PLAYERMODEL_VAR[playerblob_var]
		throw playerblob_var if rtv.nil?
		return rtv
	end

	def to_json_str
		return ActiveSupport::JSON.encode(self)
	end

	def self.create_from_stored_for_rbxid(rbxid)
		return Playerblob.create_from_stored_for_rbxid_dayid(rbxid, get_day_id())
	end

	def apply_changelist(changelist)
		return apply_changelist_for_day(changelist, get_day_id())
	end

	extend Playerblob_Class_CreateFromStore
	include Playerblob_Validate
	include Playerblob_Changelist

end

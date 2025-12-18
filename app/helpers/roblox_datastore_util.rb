require 'net/http'
require 'uri'
require 'json'

@api_key = ""
@has_loaded_api_key = false
@universe_id = ""

def load_roblox_api_key()
	if @has_loaded_api_key then return end
	@api_key = File.open("../datastore_key.txt", "r").read
	@universe_id = "0"
	@has_loaded_api_key = true
end

def datastore_set(data_store_id, data_store_key, value_obj)
	if @has_loaded_api_key != true then raise "API key not loaded. Call load_roblox_api_key first." end
	if @universe_id.length == 0 then raise "Universe ID not set." end
	
	url = "https://apis.roblox.com/cloud/v2/universes/#{@universe_id}/data-stores/#{data_store_id}/entries/#{data_store_key}"
	uri = URI(url)
	http = Net::HTTP.new(uri.host, uri.port)
	http.use_ssl = true
	
	request = Net::HTTP::Patch.new(uri.path + "?allowMissing=true", {
		'x-api-key' => @api_key,
		'Content-Type' => 'application/json'
	})
	
	request.body = {
		"value" => value_obj,
	}.to_json
	
	response = http.request(request)
	response_obj = {}
	begin
		response_obj = JSON.parse(response.body)
	rescue => exception
		return false, { "code" => "JSON_PARSE_ERROR", "message" => response.body, "request.body" => request.body }
	end
	
	if !response_obj["value"].nil? then
		return true, response_obj
	else
		return false, response_obj
	end
end

def datastore_get(data_store_id, data_store_key)
	if @has_loaded_api_key != true then raise "API key not loaded. Call load_roblox_api_key first." end
	if @universe_id.length == 0 then raise "Universe ID not set." end
	
	url = "https://apis.roblox.com/cloud/v2/universes/#{@universe_id}/data-stores/#{data_store_id}/entries/#{data_store_key}"
	uri = URI.parse(url)
	request = Net::HTTP::Get.new(uri)
	request["x-api-key"] = @api_key
	response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
		http.request(request)
	end
	response_obj = {}
	begin
		response_obj = JSON.parse(response.body)
	rescue => exception
		return false, { "code" => "JSON_PARSE_ERROR", "message" => response.body, "request.body" => request.body }
	end
	# Success: {"path":"universes/0/data-stores/Test1/entries/TestKey2","createTime":"2025-02-10T01:15:52.138673700Z","revisionId":"08DD497076007CF1.0000000001.08DD497076007CF1.01","revisionCreateTime":"2025-02-10T01:15:52.138673700Z","state":"ACTIVE","etag":"08DD497076007CF1.0000000001.08DD497076007CF1.01","value":"{\"Time\":1739150151}","id":"TestKey2","attributes":{}}
	# Fail: {"code"=>"NOT_FOUND", "message"=>"Entry not found."}
	
	if !response_obj["value"].nil? then
		return true, response_obj
	else
		return false, response_obj
	end
end

def datastore_get_playerblob_primary(rbxid, format_str = "pbd_#{rbxid}")
	key_str = format_str % { rbxid: rbxid }
	puts "datastore_get_playerblob_primary: rbxid[#{rbxid}] key_str[#{key_str}]"
	success, response_obj = datastore_get("PlayerBlobPrimaryBlob",key_str)
	playerblob = Playerblob.new
	if success then
		playerblob = Playerblob.create_from_json_str(response_obj["value"].to_json)
	end
	return success, playerblob, response_obj
end

def playerblob_clean_components(playerblob)
	playerblob.SongShopDayInfo = []
	playerblob.GearShopDayInfo = []
	playerblob.DayMissionProgress = []
	playerblob.WeekMissionProgress = []
end

def datastore_set_playerblob_primary(rbxid, playerblob, format_str="pbd_#{rbxid}")
	key_str = format_str % { rbxid: rbxid }
	puts "datastore_set_playerblob_primary: rbxid[#{rbxid}] key_str[#{key_str}]"
	playerblob_clean_components(playerblob)
	success, response_obj = datastore_set("PlayerBlobPrimaryBlob",key_str,JSON.parse(playerblob.to_json_str))
	return success, response_obj
end
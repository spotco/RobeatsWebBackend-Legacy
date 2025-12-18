class NewsController < ApplicationController

def get
  tar_day_id = params[:dayid]
  if tar_day_id == nil then
    tar_day_id = get_day_id()
  else
    tar_day_id = tar_day_id.to_i
  end

  found = true
  target_entry = NewsEntry.where("day <= ?",tar_day_id).order("day").last
  if target_entry == nil then
    target_entry = NewsEntry.where("day IS ?",nil).order("created_at").last
    if target_entry == nil
      found = false
    end
  end
  if found == false
    render :json => {
      :Day => -1,
      :News => {}
    }
  else
    render :json => {
      :Day => target_entry.day,
      :News => JSON.parse(target_entry.newsjson)
    }
  end
end

def write
  verify_password(params[:pw])
  JSON.parse(params[:json].to_s)

  day_id = params[:dayid]
  if day_id == nil then
    day_id = get_day_id()
  else
    day_id = day_id.to_i
  end

  news_entry = NewsEntry.find_by(day: day_id)
  if news_entry == nil
    news_entry = NewsEntry.new()
    news_entry.day = day_id
  end
  news_entry.newsjson = params[:json].to_s
  news_entry.save!
	
	notify_data_updated()
	
  render :plain => "ok"
end

def editpage
  render :template => "news"
end

end

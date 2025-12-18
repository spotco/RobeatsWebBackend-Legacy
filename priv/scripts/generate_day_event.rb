#Sword Hunt days (Nov16-Dec7) (1242)(1243-1262)
day_event_id = 6
param2 = 1
day_min_incl = 1271
day_max_incl = 1290

#RBChallenge days (Nov25-Dec7) (1251)(1252-1262)
# day_event_id = 4
# day_min_incl = 1252
# day_max_incl = 1262

(day_min_incl..day_max_incl).each { |itr_day_id|
  day_current_events = DayEvent.where(:day => itr_day_id)
  event_id = 1
  if day_current_events.count > 0 then
    event_id = day_current_events.last.event_id + 1
  end
  tar_day_event = DayEvent.find_or_create_by(:day => itr_day_id, :event_id => event_id)
  tar_day_event.param1 = day_event_id
  tar_day_event.param2 = param2
  tar_day_event.msg = ""
  
  if !tar_day_event.valid?
    throw tar_day_event.errors.full_messages
  end
  
  tar_day_event.save()
}
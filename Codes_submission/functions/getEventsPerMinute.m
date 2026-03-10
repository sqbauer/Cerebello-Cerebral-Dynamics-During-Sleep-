
function events_per_min = getEventsPerMinute(idx_events,idx_to_take_into_account,fs)
    idx_events_in_idx_of_interest = ismember(idx_events,idx_to_take_into_account);
    num_events_in_idx_of_interest = length(find(idx_events_in_idx_of_interest==1));
    events_per_min = (num_events_in_idx_of_interest/length(idx_to_take_into_account))*fs*60;
end
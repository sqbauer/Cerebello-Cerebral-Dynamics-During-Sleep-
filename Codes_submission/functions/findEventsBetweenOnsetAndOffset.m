function [events_out, onsets_out, offsets_out, non_events_out] = findEventsBetweenOnsetAndOffset(onsets,offsets,events)
if length(onsets) ~= length(offsets)
    error('onsets and offsets need to be of the same length')
end

events_out = [];
onsets_out = [];
offsets_out = [];
non_events_out = [];

    for i=1:length(onsets)
        onset = onsets(i);
        offset = offsets(i);
        events_temp = events;
        
        % remove events before onset 
        events_temp(events_temp<onset) = [];
        
        % remove events after offset
        events_temp(events_temp>offset) = [];
        
        if length(events_temp) > 0 
            events_out = [events_out, events_temp];
            onsets_out = [onsets_out,onset];
            offsets_out = [offsets_out,offset];
        else
            non_events_out = [non_events_out,events_temp];
        end    
        
    end
end
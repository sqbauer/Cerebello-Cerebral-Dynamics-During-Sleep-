function [output1, output2] = CheckForCloseEvents(events1,events2,timeWindow)
% Check if events are occurring together within the time of timeWindow
% events1 and events2 consist of two arrays of events that are being
% compared to check whether the two type of events tend to occur around
% eachother. If so, the resulting event times are put into output1 and
% output2.

output1 = CheckForCloseEvents2(events1,events2,timeWindow);
output2 = CheckForCloseEvents2(events2,events1,timeWindow);

function output = CheckForCloseEvents2(events1,events2,timeWindow)
output = [];
counter = 0;
for i=1:length(events1)
    event_to_check = events1(i);
    events2_temp = events2;
    events2_temp(events2_temp<event_to_check-timeWindow) = [];
    events2_temp(events2_temp>event_to_check+timeWindow) = [];
    if ~isempty(events2_temp)
        counter = counter +1;
        output(counter) = events1(i);
    else
        
    end
end
end
end

% function [output1, output2] = CheckForCloseEvents(events1, events2, timeWindow)
% % Check if events are occurring together within the time of timeWindow
% % events1 and events2 consist of two arrays of events that are being
% % compared to check whether the two types of events tend to occur around
% % each other. If so, the resulting event times are put into output1 and output2.
% 
% output1 = findCloseEvents(events1, events2, timeWindow);
% output2 = findCloseEvents(events2, events1, timeWindow);
% 
% end
% 
% function output = findCloseEvents(events1, events2, timeWindow)
% % Find events in events1 that have a corresponding event in events2 within timeWindow
% 
% if isempty(events1) || isempty(events2)
%     output = [];
%     return;
% end
% 
% % Use bsxfun or implicit expansion to create a matrix of event differences
% event_differences = abs(events1(:) - events2(:)');
% 
% % Find which events have at least one match within the timeWindow
% [~, matched_idx] = find(event_differences <= timeWindow);
% 
% % Get unique indices to remove duplicates
% output = unique(events1(matched_idx));
% 
% end

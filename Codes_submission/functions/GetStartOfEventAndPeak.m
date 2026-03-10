function output = GetStartOfEventAndPeak(signal, threshold_detection, threshold_start_end,maxMergeDistance,minPeakDistance,minDuration)
%% Function to get the start, end and peak of events, given detection and start threshold
if nargin == 5
    [pks, idx_pks] = findpeaks(signal,"MinPeakHeight",threshold_detection,'SortStr','descend','MinPeakDistance',minPeakDistance);
    [~, idx_sorted] = sort(idx_pks,'ascend');
    pks = pks(idx_sorted);
    idx_pks = idx_pks(idx_sorted);
    [idx_pks, IA, ~] = unique(idx_pks);
    pks = pks(IA);
else
    [pks, idx_pks] = findpeaks(signal,"MinPeakHeight",threshold_detection);
end

logical_vector_above_start_threshold = signal>threshold_start_end;
logical_vector_above_detection_threshold = signal>threshold_detection;
heightOfEvents = [];
eventCounter =0;
for i=1:length(pks)
    eventCounter = eventCounter +1;
    skipMerge = 0;

    % get start index
    counter = 0;
    while (idx_pks(i)-counter) > 0 && signal(idx_pks(i)-counter) > threshold_start_end || (idx_pks(i)-counter-.5*maxMergeDistance> 0 && sum(signal(idx_pks(i)-counter-.5*maxMergeDistance:idx_pks(i)-counter)>threshold_start_end) > 0)
        counter = counter +1;
    end
    idx_start(eventCounter) = idx_pks(i)-counter + 1;

    % get end index
    counter = 0;
    while signal(idx_pks(i)+counter) > threshold_start_end && (idx_pks(i)+counter) < length(signal) || (idx_pks(i)+counter-.5*maxMergeDistance< length(signal) && sum(signal(idx_pks(i)+counter:idx_pks(i)+counter-.5*maxMergeDistance)>threshold_start_end) > 0)
        counter = counter +1;
    end
    idx_end(eventCounter) = idx_pks(i)+counter - 1;

    % exclude spindles that are too short
    if nargin == 6 && length(idx_start(eventCounter):idx_end(eventCounter)) < minDuration
%         idx_start(eventCounter) = [];
%         idx_end(eventCounter) = [];
%         eventCounter = eventCounter - 1;
%         skipMerge = 1;
    else

        % merge events if they lie close together
        if eventCounter>1 && ~isempty(maxMergeDistance) && skipMerge == 0
            if (idx_start(eventCounter)-idx_end(eventCounter-1)) < maxMergeDistance
                idx_end(eventCounter-1) = idx_end(eventCounter);
                idx_start(eventCounter) = [];
                eventCounter = eventCounter -1;
            end
        end
        idx_event{eventCounter} = idx_start(eventCounter):idx_end(eventCounter);
        duration_event(eventCounter) = length(idx_event{eventCounter});
        [heightOfEvents(eventCounter), idx_temp] = max(signal(idx_event{eventCounter}));
        idxPeaksOfEvents(eventCounter) = idx_event{eventCounter}(idx_temp);

        % remove events where half of the signal is below the start threshold
        if sum(logical_vector_above_start_threshold(idx_event{eventCounter})) < length(idx_event{eventCounter})/2
            idx_end(eventCounter) = [];
            idx_start(eventCounter) = [];
            idx_event{eventCounter} = [];
            duration_event(eventCounter) = [];
            heightOfEvents(eventCounter) = [];
            idxPeaksOfEvents(eventCounter) = [];
            eventCounter = eventCounter -1;
        else

        end

    end
end

if eventCounter > 0 && ~isempty(heightOfEvents)
    output.heightOfEvents = heightOfEvents;
    output.idxPeakOfEvents = idxPeaksOfEvents;
    output.idx_start = idx_start;
    output.idx_end = idx_end;
    output.idx_event = idx_event;
    output.duration_event = duration_event;
    output.logical_vector_above_start_threshold = logical_vector_above_start_threshold;
    output.logical_vector_above_detection_threshold = logical_vector_above_detection_threshold;
else
    output.heightOfEvents = [];
    output.idxPeakOfEvents = [];
    output.idx_start = [];
    output.idx_end = [];
    output.idx_event = [];
    output.duration_event = [];
    output.logical_vector_above_start_threshold = logical_vector_above_start_threshold;
    output.logical_vector_above_detection_threshold = logical_vector_above_detection_threshold;
end


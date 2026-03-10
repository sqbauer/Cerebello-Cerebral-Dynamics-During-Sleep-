function shuffled_events = shuffle_events_sb(events)
    shuffled_events = [];
    counter = 0;
    flip = 0;
if size(events,1) == 1
    flip = 1;
    events = events';
end

    while length(shuffled_events) ~= length(events) && counter <100
    counter = counter +1;
    diff_events = diff(events); % isi
    idx_random = randperm(length(diff_events)); % random indexes
    shuffled_events = [0; cumsum(diff_events(idx_random))]; % new spike times with random isi
    random_start_point = events(2) - diff_events(randperm(length(diff_events),1)); % subtract random isi from second event to get starting point of all new events
    shuffled_events = shuffled_events + random_start_point; % add starting point to new random events
    if max(shuffled_events) > max(events)
        shuffled_events(shuffled_events>max(events)) = [];
    end
    if min(shuffled_events) < min(events)
        shuffled_events(shuffled_events<min(events)) = [];
    end
    end
if flip == 1
    shuffled_events = shuffled_events';
end

end

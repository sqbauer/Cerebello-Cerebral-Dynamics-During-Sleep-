clearvars -except data keep_all_event_times
FLIM_lower = 0.5;
FLIM_upper = 4;
in_plot = 1;
num_rand = 50;
for i =1:length(data)
    fs = data(i).fs;
    % EMG
        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        emg = filter_staf(emg,fs,150,0,5);

        % EEG
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
            %             eeg = filter_staf(eeg,fs,0.5,30,5);
        end
        
        % CB
        if ~isempty(data(i).cb1)
            if contains(data(i).ref_cb,'cb1')
                cb = data(i).cb2;
            else
                cb = data(i).cb1;
            end
        else
            cb = data(i).cb2;
        end

        if ~isempty(data(i).ref_cb) && ~ismissing(data(i).ref_cb)
            cb = cb-data(i).(data(i).ref);
        end
        
        % HIP
        hip = data(i).Hip;
        if ~isempty(data(i).ref)
            hip = hip-data(i).(data(i).ref);
%             hip = hip-data(i).Front;
        end

    input_signal = eeg;
    events = keep_all_event_times(i).Ripple_start_times;
    
    [phase_values, no, xo] = phaseLockingEvents(events,input_signal,fs,FLIM_lower,FLIM_upper,0);
    no_all(i,:) = (no);
    xo_all(i,:) = xo;
    
    for irand= 1:num_rand
        disp(num2str(irand))
        events_rand = shuffle_events_sb(events);
        [phase_values_rand, no_rand, xo_rand] = phaseLockingEvents(events_rand,input_signal,fs,FLIM_lower,FLIM_upper,0);
        no_all_rand(irand,:) = no_rand;
        xo_all_rand(irand,:) = xo_rand;
    end
    z_score(i,:) = convert_to_z_score(no_all(i,:),no_all_rand);

end
% figure, imagesc(no_all)
figure, imagesc(z_score)
figure, plotmeanandstd(z_score)

%
mouse_nrs = [data.Mouse];
mouse_counter = 0;
for imouse = unique(mouse_nrs)
    mouse_counter = mouse_counter + 1;
    idx_mouse = find(mouse_nrs == imouse);
    mean_mouse(mouse_counter,:) = mean(z_score(idx_mouse,:));
end

figure, imagesc(mean_mouse)
figure, plotmeanandsem(mean_mouse)

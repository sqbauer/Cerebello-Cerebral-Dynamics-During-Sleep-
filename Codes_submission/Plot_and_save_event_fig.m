%% save figures of all events
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\struct_8_mice_34_blocks_used_for_draft_biorxiv.mat')
% load('Sleep_paper_with_cathrin\Data\Event_times.mat')
clearvars -except data keep_all_event_times

mainFolderPath = '\\Freenasc\WhiskerStore\Users\staf\MATLAB\Sleep_paper_with_cathrin\Events';
fn = fieldnames(keep_all_event_times);

for i=1:length(data)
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

        % Make signal clean by removing movement parts and 
        eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
        emgClean = makeSleepSignalClean(emg,data(i).sleep_scores);
        cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
        hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);
        
        
        tv = createtimevector(eeg,fs);


    figure(1)
    ax(1) = subplot(4,1,1);
    plot(tv,eegClean)
    title('M1')

    ax(2) = subplot(4,1,2);
    plot(tv,cbClean)
    title('Cb')

    ax(3) = subplot(4,1,3);
    plot(tv,hipClean)
    title('hip')

    ax(4) = subplot(4,1,4);
    plot(tv,emgClean)
    title('emg')

    linkaxes(ax,'x')
    sgtitle(num2str(i))

    for ifn = 1:length(fn)
        if contains(fn{ifn},'start_times') && contains(fn{ifn},'Ripple')
            eventName = fn{ifn};
            eventFolderName = fullfile(mainFolderPath,eventName);
            warning off
            mkdir(eventFolderName)
            warning on
            numToShow = 10;
            if numToShow > length(keep_all_event_times(i).(fn{ifn}))
                numToShow = length(keep_all_event_times(i).(fn{ifn}));
            end
            for ievent =randperm(length(keep_all_event_times(i).(fn{ifn})),numToShow)
            start_time = keep_all_event_times(i).(fn{ifn})(ievent);
            xlim([start_time-.5 start_time+.5])
            figName = ['Index_',num2str(i),'_event_nr_',num2str(ievent)];
            saveas(gcf,[fullfile(eventFolderName,figName),'.svg'])
            end
        end
    end
end
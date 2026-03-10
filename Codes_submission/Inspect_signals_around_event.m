clearvars -except data
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\240318 Labtalk 2\Example_rip_all_signals';
for i=1%:length(data)
    fs = data(i).fs;
    % EMG
    emg = data(i).emg;
    if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
        emg = emg-data(i).(data(i).ref_emg);
    end
    emg = filter_staf(emg,fs,150,0,1);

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
%     cb = [0;diff(cb)];

    % HIP
    hip = data(i).Hip;
    if ~isempty(data(i).ref)
        %             hip = hip-data(i).(data(i).ref);
        hip = hip-data(i).Front;
    end

    % Make signal clean by removing movement parts and
    eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
    emgClean = makeSleepSignalClean(emg,data(i).sleep_scores); 
    cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
    hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);

    emgClean(1:10*fs) = nan;
    eegClean(1:10*fs) = nan;
    cbClean(1:10*fs) = nan;
    fsClean = fs;

    % time vector
    tv = createtimevector(eeg,fs);
    
    RippleOutput = ExtractRippleEvents(hip,fs,emg);
%     RippleOutput = ExtractSpindleEvents(cbClean,fs);
    disp(num2str(length(RippleOutput.idx_start)/(length(tv)/fs)))

    clear signals*

    signals_to_plot(1,:) = eegClean;
    signals_to_plot(2,:) = cbClean;
    signals_to_plot(3,:) = emg;
    signals_to_plot(4,:) = hip;
    signals_to_plot(5,:) = data(i).Hip;
    
    signals_to_plot_title{1} = 'eeg';
    signals_to_plot_title{2} = 'cb';
    signals_to_plot_title{3} = 'emg';
    signals_to_plot_title{4} = 'hip';
    signals_to_plot_title{5} = 'hip without ref';

    try
    signals_to_plot(6,:) = data(i).(data(i).ref);
    signals_to_plot_title{6} = data(i).ref;
    signals_to_plot(7,:) = data(i).(data(i).ref_cb);
    signals_to_plot_title{7} = data(i).ref_cb;
    signals_to_plot(8,:) = data(i).(data(i).ref_emg);
    signals_to_plot_title{8} = data(i).ref_emg;
    catch 
    end

    figure(1)
    for ii = 1:size(signals_to_plot,1)
       ax(ii) = subplot(size(signals_to_plot,1),1,ii);
       hold off
       plot(tv,signals_to_plot(ii,:))
       hold on
       for irip = 1:length(RippleOutput.idx_start)
            idx_rip = RippleOutput.idx_event{irip};
            plot(tv(idx_rip),signals_to_plot(ii,idx_rip),'r')
       end
       title(signals_to_plot_title{ii})
    end
    linkaxes(ax,'x')

    if i==1
%         xlim([228.6 229.2])
    end

    if i==17
        xlim([1411 1414])
    end
    
    if i==24
        xlim([596.5 600])
    end

    for itoplot=randperm(length(RippleOutput.idx_start),1)
        idx = RippleOutput.idx_event{itoplot};
        
    end
%     figName = ['Index_',num2str(i),'_mouse_nr_',num2str(data(i).Mouse)];
%     figPath = fullfile(folderPath,figName);
%     MakeSuitableForIllustratorAndSaveFigure(figPath)
end
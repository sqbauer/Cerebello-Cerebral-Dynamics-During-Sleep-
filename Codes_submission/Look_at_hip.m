%% visualize the hippocampal lfp
tic
clearvars -except data
clc
lower_boundary = 110;
upper_boundary = 180;
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Ripple_Examples';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\CbRipple_Examples';
for i=2%:length(data)
    fs = data(i).fs;
        % EMG
        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
%         emg = filter_staf(emg,fs,150,0,5);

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
%         hip = hip-data(i).(data(i).ref);
        hip = hip-data(i).cb1;
    end
    
    hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);

%     % downsample
%     downSampleFactor = 5;
%     hip = resample(hip,1,5);
%     hipClean = resample(hipClean,1,downSampleFactor);
%     fs = fs/downSampleFactor;
    
    tv = createtimevector(hipClean,fs);
toc

    RippleOutput = ExtractRippleEvents(hipClean,fs,emg);
    ampl_signal = RippleOutput.amplitude_signal_for_threshold;

    disp(num2str(length(RippleOutput.idx_start)))
    if length(RippleOutput.idx_start) < 2
%         continue
    end
    toc
    

    figure(i)
    ax(1) = subplot(3,1,1);
    title('Hip signal')
    hold off
    plot(tv,hip)
    hold on
    plot(tv,hipClean)
    for ii=1:length(RippleOutput.idx_start)
        plot(tv(RippleOutput.idx_event{ii}),hip(RippleOutput.idx_event{ii}),'g')
    end

    ax(2) = subplot(3,1,2);
    title('Ampl of ripple power')
    hold off
    plot(tv,ampl_signal)
    hold on
    yline(RippleOutput.threshold_detection,'k')
    yline(RippleOutput.threshold_start_end,'r')

    ax(3) = subplot(3,1,3);
    hold off
    plot(tv,normalize(emg))
    hold on
    plot(tv,normalize(eeg))
    title('EMG & EEG')

    linkaxes(ax,'x') 

    for ii=1:length(RippleOutput.idx_start)
        subplot(3,1,2)
        if ii > 10
            break
        end
        idx = RippleOutput.idx_event{ii};
        plot(tv(idx),ampl_signal(idx),'g')
        xlimidxstart = idx(1)-fs;
        if xlimidxstart < 0
            xlimidxstart = 1;
        end

        xlimidxend = idx(1)+fs;
        if xlimidxstart > length(tv)
            xlimidxstart = length(tv);
        end
        
        xlim([tv(xlimidxstart) tv(xlimidxend)])
        title(data(i).sleep_scores(idx(1)))

        figName = ['Ripple_nr_',num2str(ii),'_found_in_struct_index_',num2str(i)];
        figPath = fullfile(folderPath,figName);
%         MakeSuitableForPptAndSaveFigure(figPath)
% pause(2)
    end
     
toc

% figure
% pie(data(i).sleep_scores(RippleOutput.idx_start))
end


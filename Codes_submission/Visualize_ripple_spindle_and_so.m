%% visualize ripples, spindles and slow oscillations
tic
clearvars -except data
clc
close all
lower_boundary = 110;
upper_boundary = 180;
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Ripple_Examples';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\CbRipple_Examples';
for i=8%:length(data)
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
    end

    hip = cb;
    hipClean = makeSleepSignalClean(hip,data(i).sleep_scores,1);
    cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
    eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);

%     
%     % downsample
%     downSampleFactor = 5;
%     hip = resample(hip,1,5);
%     hipClean = resample(hipClean,1,downSampleFactor);
%     fs = fs/downSampleFactor;
    
    tv = createtimevector(hipClean,fs);
toc
    
    CbRippleOutput = ExtractRippleEvents(cb,fs);
    CbSpindleOutput = ExtractSpindleEvents(cbClean,fs);
    M1RippleOutput = ExtractRippleEvents(eeg,fs);
    M1SpindleOutput = ExtractSpindleEvents(eegClean,fs);

    cb_rip_ampl_signal = CbRippleOutput.amplitude_signal_for_threshold;
    cb_spin_ampl_signal = CbSpindleOutput.amplitude_signal_for_threshold;
    m1_rip_ampl_signal = M1RippleOutput.amplitude_signal_for_threshold;
    m1_spin_ampl_signal = M1SpindleOutput.amplitude_signal_for_threshold;
    
    
    PETH_plot(tv(CbSpindleOutput.idx_start),tv(CbRippleOutput.idx_start),20,1,0,[.6 .6 .6])
    
    disp(num2str(length(CbRippleOutput.idx_start)))
    if length(CbRippleOutput.idx_start) < 2
        continue
    end

toc
    
        figure(i)
        ax(1) = subplot(7,1,1);
        hold off
        plot(tv,cb)
        hold on
        plot(tv,cbClean)
        for ii=1:length(CbRippleOutput.idx_start)
            plot(tv(CbRippleOutput.idx_event{ii}),cb(CbRippleOutput.idx_event{ii}),'g','LineWidth',2)
        end
        for ii=1:length(CbSpindleOutput.idx_start)
            plot(tv(CbSpindleOutput.idx_event{ii}),cb(CbSpindleOutput.idx_event{ii}),'r')
        end
        title('Cb')
    
        ax(2) = subplot(7,1,2);
        hold off
        plot(tv,cb_rip_ampl_signal)
        hold on
        yline(CbRippleOutput.threshold_detection,'k')
        yline(CbRippleOutput.threshold_start_end,'r')
        title('Cb rip power')

        ax(3) = subplot(7,1,3);
        hold off
        plot(tv,cb_spin_ampl_signal)
        hold on
        yline(CbSpindleOutput.threshold_detection,'k')
        yline(CbSpindleOutput.threshold_start_end,'r')
        title('Cb spin power')

        ax(4) = subplot(7,1,4);
                hold off
        plot(tv,eeg)
        hold on
        plot(tv,eegClean)
        for ii=1:length(M1RippleOutput.idx_start)
            plot(tv(M1RippleOutput.idx_event{ii}),cb(M1RippleOutput.idx_event{ii}),'g','LineWidth',2)
        end
        for ii=1:length(M1SpindleOutput.idx_start)
            plot(tv(M1SpindleOutput.idx_event{ii}),cb(M1SpindleOutput.idx_event{ii}),'r')
        end
        title('M1')

        ax(5) = subplot(7,1,5);
        hold off
        plot(tv,m1_rip_ampl_signal)
        hold on
        yline(M1RippleOutput.threshold_detection,'k')
        yline(M1RippleOutput.threshold_start_end,'r')
        title('M1 rip power')
        
        ax(6) = subplot(7,1,6);
        hold off
        plot(tv,m1_spin_ampl_signal)
        hold on
        yline(M1SpindleOutput.threshold_detection,'k')
        yline(M1SpindleOutput.threshold_start_end,'r')
        title('M1 spin power')

        ax(7) = subplot(7,1,7);
        hold off
        plot(tv,emg);
        hold on
        plot(tv,filter_staf(emg,fs,110,180,5))
        plot(tv,abs(hilbert(filter_staf(emg,fs,110,180,5))))
        
        title('EMG')

        linkaxes(ax,'x') 

    for ii=1:length(CbRippleOutput.idx_start)
        subplot(7,1,2)
        if ii > 10
            break
        end
        idx = CbRippleOutput.idx_event{ii};
        plot(tv(idx),cb_rip_ampl_signal(idx),'g')
        xlimidxstart = idx(1)-fs;
        if xlimidxstart < 0
            xlimidxstart = 1;
        end

        xlimidxend = idx(1)+fs;
        if xlimidxstart > length(tv)
            xlimidxstart = length(tv);
        end
        
%         xlim([tv(xlimidxstart) tv(xlimidxend)])
        title(data(i).sleep_scores(idx(1)))

        figName = ['Ripple_nr_',num2str(ii),'_found_in_struct_index_',num2str(i)];
        figPath = fullfile(folderPath,figName);
        error('stop')
%         MakeSuitableForPptAndSaveFigure(figPath)
% pause(2)
    end
     
toc

% figure
% pie(data(i).sleep_scores(RippleOutput.idx_start))
end

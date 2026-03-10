%% check spindles
clearvars -except data*
minPeakDistanceTwitch = 0.1;
n_std = 6;
downSampleFactor = 5;
clc
for i=3%:length(data)
    clear SpindleOutput KComplex
    tic
    eeg = data(i).M1;
    if ~isempty(data(i).ref)
%         eeg = eeg-data(i).(data(i).ref);
    end
    fs = data(i).fs;
%     eeg = filter_staf(eeg,fs,0.5,60,4);
    tv = createtimevector(eeg,fs);
    idx_to_keep =[];
    idx_k_complex =[];
    idx_no_sleep = find(data(i).sleep_scores == 'Wake' | data(i).sleep_scores == 'No score');
    idx_no_sleep(idx_no_sleep>length(eeg)) = [];
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
    eeg(idx_no_sleep) = nan;
    eeg = fillmissing(eeg,'constant',0);
    filtered_eeg = filter_staf(eeg,fs,9,16,5);
    eeg_cwt = resample(eeg,1,downSampleFactor);
    fs_cwt = fs/downSampleFactor;
    tv_cwt = createtimevector(eeg_cwt,fs_cwt);
    [cwt_data, f_cwt] = spectrogram_cwt_sb(eeg_cwt,fs_cwt,[5 30],0.1);
%     cwt_data = abs(cwt_data);

%     SpindleOutput = ExtractSpindleEvents(eeg,fs);
    idx_spindles = SpindleOutput.idx_start;
    idx_spindle_end = SpindleOutput.idx_end;
    idx_spindle_peak = SpindleOutput.idxPeakOfEvents;

    figure(100)
    sgtitle(num2str(i))
    ax(1) = subplot(3,1,1);
    hold off
    plot(tv,eeg)
    
    ax(2) = subplot(3,1,2);
    hold off
    plot(tv,filtered_eeg)
    hold on
    plot(tv,abs(hilbert(filtered_eeg)))
    yline(SpindleOutput.threshold_start_end,'-.b')
    yline(SpindleOutput.threshold_detection,'-.r')
    
    ax(3) = subplot(3,1,3);
    hold off
    imagesc(cwt_data,XData=tv_cwt,YData=f_cwt)
    hold on
    [~,idx_line1] = min(abs(f_cwt-9));
    [~,idx_line2] = min(abs(f_cwt-16));
    yline(9,'r')
    yline(16,'r')
    clim([0 25])

    linkaxes(ax,'x')
    toc
    pause(1)

    for ii=1:length(idx_spindles)
        if ~contains(string(data(i).sleep_scores(idx_spindles(ii))),'Wake')
            subplot(3,1,2)
            title(data(i).sleep_scores(idx_spindles(ii)))
            hold on
            xline(tv(idx_spindles(ii)))
            xline(tv(idx_spindle_peak(ii)),'g')
            xline(tv(idx_spindle_end(ii)),'r')
            xlim([tv(idx_spindle_peak(ii))-2 tv(idx_spindle_peak(ii))+2])
            answer = input('Spindle correct? 1 = yes | 2 = k-complex   ');
            if answer == 1
                idx_to_keep = [idx_to_keep,ii];
            elseif answer == 2
                    idx_k_complex = [idx_k_complex, ii];
            elseif answer ~=0
                error('User stopped program')
            end
%             answer = questdlg('Spindle correct?');
%             if contains(answer,'Yes') 
%                 idx_to_keep = [idx_to_keep,ii];
%             elseif contains(answer,'Cancel')
%                 error('User clicked cancel')
%             end
        end
    end

    fn = fieldnames(SpindleOutput);
    if length(idx_k_complex) > 0
        for ifn =1:length(fn)
            if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold')
                KComplex.(fn{ifn}) = SpindleOutput.(fn{ifn})(idx_k_complex);
            end
        end
    end
    for ifn =1:length(fn)
        if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold') 
            SpindleOutput.(fn{ifn}) = SpindleOutput.(fn{ifn})(idx_to_keep);
        end
    end

%     if length(idx_to_keep) > 0
%     data(i).CheckedSpindles = SpindleOutput;
%     end
%     if length(idx_k_complex) > 0
%     data(i).PutativeKComplex = KComplex;
%     end
    
end
close
% ii=1;
minPeakDistance = .1;
n_std = 6;
for i=ii
    clearvars -except data i amount* minPeakDistance n_std RR* skip sleep_stage* duration* mean* fraction* ii minPeakDistance
    sleep_scores = data(i).sleep_scores;
    sleep_scores(sleep_scores=='NREM1') = 'NREM';
    sleep_scores(sleep_scores=='NREM2') = 'NREM';
    sleep_scores(sleep_scores=='NREM3') = 'NREM';

    amount_of_rem(i) = sum(sleep_scores=='REM')/length(sleep_scores);
    amount_of_nrem(i) = sum(sleep_scores=='NREM')/length(sleep_scores);
    amount_of_wake(i) = sum(sleep_scores=='Wake')/length(sleep_scores);
    amount_of_good_recording(i) = sum(sleep_scores=='REM')+sum(sleep_scores=='NREM')+sum(sleep_scores=='Wake');
    
    if amount_of_rem(i) == 0 && amount_of_nrem(i) == 0
        continue
    end
    
    
    if length(data(i).M1) == length(data(i).Front)
        [RR, pp] = corrcoef(data(i).M1,data(i).Front);
        RR_all(i) = RR(1,2);
        RRMF(i) = RR(1,2);
        PPMF(i) = pp(1,2);
        
    else
        RR_all(i) = nan;
        RRMF(i) = nan;
        PPMF(i) = nan;
    end
    [RR2, pp2] = corrcoef(data(i).M1,data(i).Parietal);
    RRMP(i) = RR2(1,2);
    PPMP(i) = pp2(1,2);
    
%     [RR3, pp3] = corrcoef(data(i).M1,data(i).Skin);
%     RRME(i) = RR3(1,2);
%     PPME(i) = pp3(1,2);

    eeg = data(i).M1;
    cb = data(i).cb1;
%     if ~isempty(data(i).ref)
%         cb = cb-data(i).Skin;
%     end

    if isempty(data(i).ref)

    elseif RRMF(i) > 0.5
        eeg = eeg-data(i).(data(i).ref);
        cb = cb-data(i).(data(i).ref);
        
    elseif RRMP(i) >.5
        eeg = eeg-data(i).Parietal;
        cb = cb-data(i).Parietal;
%     elseif RRME(i) >.1
%         eeg = eeg-data(i).Skin;
    else
        disp(num2str(i))
        disp('No good reference found, skip this one')
        disp('No good reference found, skip this one')
        disp('No good reference found, skip this one')
        disp('No good reference found, skip this one')
        skip(i) = 1;
        continue
    end
    try
    emg = data(i).emg-data(i).(data(i).ref_emg);
    catch
        emg = data(i).emg;
    end

    emg = makeEMGSignalClean(emg,sleep_scores);
    fs = data(i).fs;
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,minPeakDistance,n_std);

    fs = data(i).fs;
    eeg = makeSleepSignalClean(eeg,sleep_scores);
    cb = makeSleepSignalClean(cb,sleep_scores);
%     amount_of_good_recording(i) = sum(~isnan(cb));

%     SpindleOutput = ExtractSpindleEvents(eeg,fs);
%     SpindleCbOutput = ExtractSpindleEvents(cb,fs);
        
    tv = createtimevector(eeg,data(i).fs);
    rect_emg = rectify(fillmissing(emg,'linear'),fs);
    figure(1)
    
    ax(1) = subplot(2,1,1);
    hold off
    plot(tv,emg)
    hold on
    filt_emg = filter_staf(fillmissing(emg,'linear'),fs,100,0,5);
    plot(tv,filt_emg)
    if length(TwitchOutput.idx_start)>10
    xline(tv(TwitchOutput.idx_start))
    end

    ax(2) = subplot(2,1,2);
    hold off
    plot(tv,rect_emg)
    hold on
    smooth_rect_emg = smooth(rect_emg,fs/100);
    plot(tv,smooth_rect_emg)
    hold on
    if length(TwitchOutput.idx_start)>10
    xline(tv(TwitchOutput.idx_start))
    end

    linkaxes(ax,'x')

end
ii=ii+1;

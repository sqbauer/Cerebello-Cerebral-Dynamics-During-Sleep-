tic
close all
clearvars -except data
amount_of_spindles = nan(size(data));
amount_of_nrem = nan(size(data));
amount_of_rem = nan(size(data));
minPeakDistance = .1;
n_std = 5;
%
for i=1%:length(data)
    
    disp([num2str(i),' <',num2str(toc),'> seconds'])
    
    clearvars -except data i amount* minPeakDistance n_std RR* skip sleep_stage* duration* mean* fraction* zeta* psth_cor* phaseLockValue* keep*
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
%     hip = data(i).Hip;

%     if ~isempty(data(i).ref)
%         cb = cb-data(i).Skin;
%     end

    if isempty(data(i).ref)

    elseif RRMF(i) > 0.5
        eeg = eeg-data(i).(data(i).ref);
        cb = cb-data(i).(data(i).ref);
%         hip = hip-data(i).(data(i).ref);
    elseif RRMP(i) >.5
        eeg = eeg-data(i).Parietal;
        cb = cb-data(i).Parietal;
%         hip = hip-data(i).Parietal;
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
     
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
    SpindleCbOutput = ExtractSpindleEvents(cb,fs);
    
%     RippleHipOutput = ExtractRippleEvents(hip,fs,emg);
    RippleOutput = ExtractRippleEvents(eeg,fs,emg);
    RippleCbOutput = ExtractRippleEvents(cb,fs,emg);

    sleep_stage_twitches{i} = sleep_scores(TwitchOutput.idx_start);
    sleep_stage_spindles{i} = sleep_scores(SpindleOutput.idx_start);
    sleep_stage_spindlescb{i} = sleep_scores(SpindleCbOutput.idx_start);
    sleep_stage_ripples{i} = sleep_scores(RippleOutput.idx_start);
    sleep_stage_ripplescb{i} = sleep_scores(RippleCbOutput.idx_start);
%     sleep_stage_rippleship{i} = sleep_scores(RippleHipOutput.idx_start);


    idx_spindles = SpindleOutput.idx_event;
    idx_cbspindles = SpindleCbOutput.idx_event;
    idx_ripples = RippleOutput.idx_event;
    idx_cbripples = RippleCbOutput.idx_event;
%     idx_hipripples = RippleHipOutput.idx_event;
    
%     figure(i+100)
%     pie(sleep_stage_spindles{i})

    tv = createtimevector(eeg,fs);
    Twitch_start_times = tv(TwitchOutput.idx_start);
    Spindle_start_times = tv(SpindleOutput.idx_start);
    SpindleCb_start_times = tv(SpindleCbOutput.idx_start);
    Ripple_start_times = tv(RippleOutput.idx_start);
    RippleCb_start_times = tv(RippleCbOutput.idx_start);
%     RippleHip_start_times = tv(RippleHipOutput.idx_start);
    
    keep_all_event_times(i).name = data(i).name;
    keep_all_event_times(i).TwitchOutput = TwitchOutput;
    keep_all_event_times(i).SpindleOutput = SpindleOutput;
    keep_all_event_times(i).SpindleCbOutput = SpindleCbOutput;
    keep_all_event_times(i).RippleOutput = RippleOutput;
    keep_all_event_times(i).RippleCbOutput = RippleCbOutput;
    keep_all_event_times(i).sleep_scores = data(i).sleep_scores;
    

    % only keep events during sleep
    idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
    %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
    % idx_to_del = [find(sleep_stage_twitches{i} == 'Wake'),find(sleep_stage_twitches{i} == 'REM')];
    Twitch_start_times(idx_to_del) = [];


    idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
    %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
    % idx_to_del = find(sleep_stage_spindles{i} == 'Wake');
    Spindle_start_times(idx_to_del) = [];
    idx_spindles(idx_to_del) = [];
    
    idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
%         idx_to_del = find(sleep_stage_spindlescb{i} == 'Wake');
    SpindleCb_start_times(idx_to_del) = [];
    idx_cbspindles(idx_to_del) = [];

    idx_to_del = [find(sleep_stage_ripples{i}=='Wake'),find(sleep_stage_ripples{i}=='No score'),find(sleep_stage_ripples{i}=='Unknown'),find(sleep_stage_ripples{i}=='Undefined'),find(sleep_stage_ripples{i}=='Movement')];
%         idx_to_del = find(sleep_stage_spindlescb{i} == 'Wake');
    Ripple_start_times(idx_to_del) = [];
    idx_ripples(idx_to_del) = [];

    idx_to_del = [find(sleep_stage_ripplescb{i}=='Wake'),find(sleep_stage_ripplescb{i}=='No score'),find(sleep_stage_ripplescb{i}=='Unknown'),find(sleep_stage_ripplescb{i}=='Undefined'),find(sleep_stage_ripplescb{i}=='Movement')];
%         idx_to_del = find(sleep_stage_spindlescb{i} == 'Wake');
    RippleCb_start_times(idx_to_del) = [];
    idx_cbripples(idx_to_del) = [];

%     idx_to_del = [find(sleep_stage_rippleship{i}=='Wake'),find(sleep_stage_rippleship{i}=='No score'),find(sleep_stage_rippleship{i}=='Unknown'),find(sleep_stage_rippleship{i}=='Undefined'),find(sleep_stage_rippleship{i}=='Movement')];
% %         idx_to_del = find(sleep_stage_spindlescb{i} == 'Wake');
%     RippleHip_start_times(idx_to_del) = [];
%     idx_hipripples(idx_to_del) = [];

%     amount_of_spindles(i) = (length(SpindleOutput.idx_start)*fs*60)/length(eeg);
%     amount_of_cbspindles(i) = (length(SpindleCbOutput.idx_start)*fs*60)/length(eeg);
%     amount_of_twitches(i) = (length(TwitchOutput.idx_start)*fs*60)/length(eeg);

    amount_of_spindles(i) = (length(Spindle_start_times));
    amount_of_cbspindles(i) = (length(SpindleCb_start_times));
    amount_of_twitches(i) = (length(Twitch_start_times));
    amount_of_ripples(i) = (length(Ripple_start_times));
    amount_of_ripplescb(i) = (length(RippleCb_start_times));

%     amount_of_rippleship(i) = (length(RippleHip_start_times));

    % Downsample signal and get Wavelet coherence
    downSampleFactor = 10;
    x = fillmissing(eeg,"constant",0);
    x = resample(x,1,downSampleFactor);
    y = fillmissing(cb,"constant",0);
    y = resample(y,1,downSampleFactor);
    flim = [0 30];
    stepsize = 0.1;
    fsTemp = fs/downSampleFactor;
    [wcoh_data,f_cwt,coi,wtx,wty,wcoh_data_raw,wcs] = wcoherence_staf(x,y,fsTemp,flim,stepsize);
    tvTemp = createtimevector(wcoh_data(1,:),fsTemp);
    spindle_band_idx = f_cwt>9&f_cwt<16;
    so_idx = f_cwt>0.3 &f_cwt<1.25;

    % Get mean coherence value from during M1 spindles
    % Get mean coherence value from during M1 spindles
    % Get mean coherence value from during M1 spindles
    clear wcoh_spindle wcoh_so_spindle amplitude_spindle amplitude_spindlecb mscoh_spindle
    for ispindle = 1:length(idx_spindles)
        original_idx = idx_spindles{ispindle};
        amplitude_spindle(ispindle) = max(SpindleOutput.amplitude_signal_for_threshold(original_idx));
        idx_current_spindle = unique(round(idx_spindles{ispindle}./downSampleFactor));
        wcoh_spindle(ispindle) = mean(mean(wcoh_data(spindle_band_idx,idx_current_spindle),'omitnan'),'omitnan');
        wcoh_so_spindle(ispindle) = mean(mean(wcoh_data(so_idx,idx_current_spindle),'omitnan'),'omitnan');
        amount_of_coherence(ispindle) = sum(sum(wcoh_data(spindle_band_idx,idx_current_spindle)>.7));
        amount_of_so_coherence(ispindle) = sum(sum(wcoh_data(so_idx,idx_current_spindle)>.7));
        
        % Compute coherence
        signal1 = fillmissing(eeg(original_idx),'constant',0);
        signal2 = fillmissing(cb(original_idx),'constant',0);
        window = hamming(256);
        noverlap = 128;
        nfft = 256;
        fmin = 9;
        fmax = 16;
        [cxy, f] = mscohere(signal1, signal2, window, noverlap, nfft, fs);

        % Find the indices corresponding to the desired frequency band
        freq_band_idx = (f >= fmin) & (f <= fmax);

        % Average coherence in the specified frequency band
        avg_coherence = mean(cxy(freq_band_idx));
        mscoh_spindle(ispindle) = avg_coherence;
    end
    amplitude_spindlecb(1) = nan;
    for icbspindle = 1:length(idx_cbspindles)
        original_idx = idx_cbspindles{icbspindle};
        amplitude_spindlecb(icbspindle) = max(SpindleCbOutput.amplitude_signal_for_threshold(original_idx));
    end
    mean_spindle_coherence(i) = mean(wcoh_spindle,'omitnan');
    mean_spindle_coherence_mscoh(i) = mean(mscoh_spindle,'omitnan');
    mean_so_spindle_coherence(i) = mean(wcoh_so_spindle,'omitnan');
    mean_ampl_spindle(i) = mean(amplitude_spindle,'omitnan');
    mean_ampl_spindlecb(i) = mean(amplitude_spindlecb,'omitnan');
    mean_amount_of_spindle_coherence(i) = mean(amount_of_coherence,'omitnan');
    mean_amount_of_so_coherence_in_spindle(i) = mean(amount_of_so_coherence,'omitnan');
    
    mean_ripple_freq(i) = length(Ripple_start_times)/length(tv);
    mean_ripple_freq_of_ripple(i) = mean(RippleOutput.fftStrongestFreq);
    mean_ripplecb_freq(i) = length(RippleCb_start_times)/length(tv);
    mean_ripplecb_freq_of_ripple(i) = mean(RippleCbOutput.fftStrongestFreq);
    
    % get spindle coherence snippets
    spindle_snippets = ExtractSnippetAroundEvent(Spindle_start_times,wcoh_data,tvTemp,4*fsTemp);
    mean_spindle_snippets{i} = GetMeanFromSnippetCell(spindle_snippets);

    try
    duration_of_spindles(i) = sum(SpindleOutput.logical_vector_spindle)/length(SpindleOutput.idx_start);
    duration_of_cbspindles(i) = sum(SpindleCbOutput.logical_vector_spindle)/length(SpindleCbOutput.idx_start);

    mean_spindle_freq(i) = mean(SpindleOutput.fftStrongestFreq);
    mean_cbspindle_freq(i) = mean(SpindleCbOutput.fftStrongestFreq);
    
    fraction_low_freq_spindle(i) = length(find(SpindleOutput.fftStrongestFreq<13))/length(SpindleOutput.idx_start);
    fraction_low_freq_cbspindle(i) = length(find(SpindleCbOutput.fftStrongestFreq<13))/length(SpindleCbOutput.idx_start);

    catch
    end
    
    % Add zeta scores for paires of events
    zetascoreSpindleSpindleCb(i) = getZetaScore(Spindle_start_times,SpindleCb_start_times,fs);
    zetascoreSpindleTwitch(i) = getZetaScore(Spindle_start_times,Twitch_start_times,fs);
    zetascoreSpindleCbTwitch(i) = getZetaScore(SpindleCb_start_times,Twitch_start_times,fs);
    zetascoreRippleleRippleCb(i) = getZetaScore(Ripple_start_times,RippleCb_start_times,fs);
    zetascoreRippleTwitch(i) = getZetaScore(Ripple_start_times,Twitch_start_times,fs);
    zetascoreRippleCbTwitch(i) = getZetaScore(RippleCb_start_times,Twitch_start_times,fs);
    
    % save value of distance between baseline and peak from psth
    psth_corSpindleSpindleCb(i) = getPSTHValue(Spindle_start_times,SpindleCb_start_times);
    psth_corSpindleTwitch(i) = getPSTHValue(Spindle_start_times,Twitch_start_times);
    psth_corSpindleCbTwitch(i) = getPSTHValue(SpindleCb_start_times,Twitch_start_times);
    psth_corRippleleRippleCb(i) = getPSTHValue(Ripple_start_times,RippleCb_start_times);
    psth_corRippleTwitch(i) = getPSTHValue(Ripple_start_times,Twitch_start_times);
    psth_corRippleCbTwitch(i) = getPSTHValue(RippleCb_start_times,Twitch_start_times);

    % Get phase lock values of events to SO of Eeg/Cb
    frequencyBand = [0.3 1.25];
    phaseLockValueSpindleEeg(i) = findPhaseLockValue(Spindle_start_times,eeg,fs,frequencyBand);
    phaseLockValueSpindleCbEeg(i) = findPhaseLockValue(SpindleCb_start_times,eeg,fs,frequencyBand);
    phaseLockValueRippleEeg(i) = findPhaseLockValue(Ripple_start_times,eeg,fs,frequencyBand);
    phaseLockValueRippleCbEeg(i) = findPhaseLockValue(RippleCb_start_times,eeg,fs,frequencyBand);
    phaseLockValueTwitchEeg(i) =  findPhaseLockValue(Twitch_start_times,eeg,fs,frequencyBand);
    phaseLockValueSpindleCb(i) = findPhaseLockValue(Spindle_start_times,cb,fs,frequencyBand);
    phaseLockValueSpindleCbCb(i) = findPhaseLockValue(SpindleCb_start_times,cb,fs,frequencyBand);
    phaseLockValueRippleCb(i) = findPhaseLockValue(Ripple_start_times,cb,fs,frequencyBand);
    phaseLockValueRippleCbCb(i) = findPhaseLockValue(RippleCb_start_times,cb,fs,frequencyBand);
    phaseLockValueTwitchCb(i) =  findPhaseLockValue(Twitch_start_times,cb,fs,frequencyBand);
    
    data(i).amount_of_nrem_spindles = amount_of_spindles(i);
    data(i).amount_of_cbspindles = amount_of_cbspindles(i);
    data(i).amount_of_twitches = amount_of_twitches(i);
    data(i).amount_of_ripples = amount_of_ripples(i);
    data(i).amount_of_ripplescb = amount_of_ripplescb(i);

    data(i).starttime_of_nrem_spindles = Spindle_start_times;
    data(i).starttime_of_cbspindles = SpindleCb_start_times;
    data(i).starttime_of_twitches = Twitch_start_times;
    data(i).starttime_of_ripples = Ripple_start_times;
    data(i).starttime_of_ripplescb = RippleCb_start_times;
    


    [SpindleOutput,SpindleCbOutput] = CompareTwoOutputs(SpindleOutput,'ctxM_spindle',SpindleCbOutput,'cb_spindle',4*fs);
    try
    amount_of_spindles_with_cb_spindle(i) = (length(SpindleOutput.OutputWithcb_spindle.idx_start)*fs*60);
    catch
    amount_of_spindles_with_cb_spindle(i) = 0;
    end

    [SpindleOutput,TwitchOutput] = CompareTwoOutputs(SpindleOutput,'ctxM_spindle',TwitchOutput,'twitch',4*fs);
    try
    amount_of_spindles_with_twitches(i) = (length(SpindleOutput.OutputWithtwitch.idx_start)*fs*60);
    catch
    amount_of_spindles_with_twitches(i) = 0;
    end

end
%%
sessionnr = [data.session];
hournr = [data.hour];

CR_perc = [data.CR_perc];
CR_perc_inc = [data.CR_perc_inc];
CR_ampl = [data.CR_ampl];
CR_ampl_inc = [data.CR_ampl_inc];

% figure(1), scatter(sessionnr,amount_of_rem)
% figure(2), scatter(sessionnr,amount_of_nrem)
% figure(3), scatter(sessionnr,amount_of_spindles)
% figure(111), scatter(sessionnr,amount_of_cbspindles)
% figure(4), scatter(sessionnr,CR_perc)
% figure(5), scatter(sessionnr,CR_perc_inc)
% figure(400), scatter(sessionnr,CR_ampl)
% figure(500), scatter(sessionnr,CR_ampl_inc)
% 
% figure(50),scatter(sessionnr,amount_of_spindles_with_cb_spindle)
% figure(60),scatter(sessionnr,amount_of_spindles_with_twitches)

fgi = 101;
% figure(fgi), scatter(hournr,amount_of_rem), fgi = fgi+1;
% figure(fgi), scatter(hournr,amount_of_nrem), fgi = fgi+1;
% figure(fgi), scatter(hournr,amount_of_spindles), fgi = fgi+1;
% figure(fgi), scatter(hournr,amount_of_cbspindles), fgi = fgi+1;
% 
% figure(fgi), scatter(hournr,duration_of_spindles), fgi = fgi+1;
% figure(fgi), scatter(hournr,duration_of_cbspindles), fgi = fgi+1;
% 
% figure(fgi), scatter(hournr,mean_spindle_freq), fgi = fgi+1;
% figure(fgi), scatter(hournr,mean_cbspindle_freq), fgi = fgi+1;
% 
% figure(fgi), scatter(hournr,fraction_low_freq_spindle), fgi = fgi+1;
% figure(fgi), scatter(hournr,fraction_low_freq_cbspindle), fgi = fgi+1;
% 
% figure(fgi), scatter(hournr,mean_spindle_coherence), fgi = fgi+1;
% figure(fgi), scatter(sessionnr,mean_spindle_coherence), fgi = fgi+1;

saveFig = 0;
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\EBC';

figure(fgi), plotWithCorrelation(mean_spindle_coherence,CR_ampl); fgi = fgi + 1;
xlabel('Spindle coherence'),ylabel('CR ampl')
figName = ['Mean_spindle_coherence_versus_CR_ampl_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_spindle_coherence,CR_perc); fgi = fgi + 1;
xlabel('Spindle coherence'),ylabel('CR perc')
figName = ['Mean_spindle_coherence_versus_CR_perc_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_so_spindle_coherence,CR_ampl); fgi = fgi + 1;
xlabel('Slow osclliation around spindle coherence'),ylabel('CR ampl')
figName = ['Mean_so_spindle_coherence_versus_CR_ampl_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_so_spindle_coherence,CR_perc); fgi = fgi + 1;
xlabel('Slow osclliation around spindle coherence'),ylabel('CR perc')
figName = ['Mean_so_spindle_coherence_versus_CR_perc_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_ampl_spindle,CR_ampl); fgi = fgi + 1;
xlabel('Spindle amplitude'),ylabel('CR ampl')
figName = ['Mean_spindle_ampl_versus_CR_ampl_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_ampl_spindle,CR_perc); fgi = fgi + 1;
xlabel('Spindle amplitude'),ylabel('CR perc')
figName = ['Mean_spindle_ampl_versus_CR_perc_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_ampl_spindlecb,CR_ampl); fgi = fgi + 1;
xlabel('Spindle amplitude cb during spindle'),ylabel('CR ampl')
figName = ['Mean_cb_spindle_ampl_versus_CR_ampl_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end

figure(fgi), plotWithCorrelation(mean_ampl_spindlecb,CR_perc); fgi = fgi + 1;
xlabel('Spindle amplitude cb during spindle'),ylabel('CR perc')
figName = ['Mean_cb_spindle_ampl_versus_CR_perc_downSampled_',num2str(downSampleFactor),'x'];
figPath = fullfile(folderPath,figName);
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(figPath); end


all_mice = [data.Mouse];
num_of_mice = length(unique(all_mice));
toc
%%
clc
mousenrs = [data.Mouse];
sessionnr = [data.session];
hournr = [data.hour];
unique_mousenrs = unique(mousenrs);
matrix_amount_of_spindles = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_CR_perc = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_CR_perc_inc = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_CR_ampl = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_CR_ampl_inc = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_amount_of_ripples = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_amount_of_ripplescb = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_spindle_coherence = nan(length(unique_mousenrs),length(unique(sessionnr)));
matrix_spindle_so_coherence = nan(length(unique_mousenrs),length(unique(sessionnr)));
        
sum_amount_of_spindles = nan(1,length(data));
sum_amount_of_cbspindles= nan(1,length(data));
sum_amount_of_twitches= nan(1,length(data));
sum_amount_of_spindles_with_cb_spindle= nan(1,length(data));
sum_amount_of_spindles_with_twitches= nan(1,length(data));
sum_amount_of_rem = nan(1,length(data));
sum_amount_of_nrem = nan(1,length(data));
        
all_mean_dur_spin = nan(1,length(data));
all_mean_dur_cbspin = nan(1,length(data));
all_mean_freq_spin = nan(1,length(data));
all_mean_freq_cbspin = nan(1,length(data));
all_mean_frac_low_freq_spin = nan(1,length(data));
all_mean_frac_low_freq_cbspin = nan(1,length(data));

amount_of_spindles_ = amount_of_spindles.*fraction_low_freq_spindle;
amount_of_cbspindles_ = amount_of_cbspindles.*fraction_low_freq_cbspindle;

% maxHours = 10;
for im=1:length(unique_mousenrs)
    idx_mouse = find(mousenrs==unique_mousenrs(im));
    sessionnrs_for_this_mouse = sort(unique(sessionnr(idx_mouse)));
    
    for is = 1:length(sessionnrs_for_this_mouse)
        clear idx_to_use
        idx_this_session = find(sessionnr(idx_mouse)==sessionnrs_for_this_mouse(is));
        idx_to_use = idx_mouse(idx_this_session);
%         if length(idx_to_use) > maxHours
%             idx_to_use = idx_to_use(1:maxHours-1);
%         end

%         idx_to_skip =[];
%         for iii=1:length(idx_to_use)
%             if data(idx_to_use(iii)).hour == 1 %|| data(idx_to_use(iii)).hour == 2 %|| data(idx_to_use(iii)).hour == 3
%             else
%                 idx_to_skip = [idx_to_skip, iii];
%             end
%         end
%         idx_to_use(idx_to_skip) = [];

        spindle_sum = sum(amount_of_spindles_(idx_to_use),'omitnan');
        if spindle_sum == 0
            spindle_sum = nan;
        end
        matrix_amount_of_spindles(im,is) = spindle_sum;

        spindlecb_sum = sum(amount_of_cbspindles_(idx_to_use),'omitnan');
        if spindlecb_sum == 0
            spindlecb_sum = nan;
        end
        matrix_amount_of_cbspindles(im,is) = spindlecb_sum;

        twitch_sum = sum(amount_of_twitches(idx_to_use),'omitnan');
        if twitch_sum == 0
            twitch_sum = nan;
        end
        matrix_amount_of_twitches(im,is) = twitch_sum;

        cb_and_m1_spindle_sum = sum(amount_of_spindles_with_cb_spindle(idx_to_use),'omitnan');
        if cb_and_m1_spindle_sum == 0
            cb_and_m1_spindle_sum = nan;
        end
        matrix_amount_of_spindles_with_cb_spindle(im,is) = cb_and_m1_spindle_sum;

        m1_spindle_and_twitch_sum = sum(amount_of_spindles_with_twitches(idx_to_use),'omitnan');
        if m1_spindle_and_twitch_sum == 0
            m1_spindle_and_twitch_sum = nan;
        end
        matrix_amount_of_spindles_with_twitches(im,is) = m1_spindle_and_twitch_sum;

        nrem_sum = mean(amount_of_nrem(idx_to_use),'omitnan');
        if nrem_sum == 0
            nrem_sum = nan;
        end
        matrix_amount_of_nrem(im,is) = nrem_sum;

        rem_sum = mean(amount_of_rem(idx_to_use),'omitnan');
        if rem_sum == 0
            rem_sum = nan;
        end
        matrix_amount_of_rem(im,is) = rem_sum;

        mean_dur_spin = mean(duration_of_spindles(idx_to_use),'omitnan');
        if mean_dur_spin == 0
            mean_dur_spin = nan;
        end
        matrix_duration_of_spindles(im,is) = mean_dur_spin;

        mean_dur_cbspin = mean(duration_of_cbspindles(idx_to_use),'omitnan');
        if mean_dur_cbspin == 0
            mean_dur_cbspin = nan;
        end
        matrix_duration_of_cbspindles(im,is) = mean_dur_cbspin;

        mean_freq_spin = mean(mean_spindle_freq(idx_to_use),'omitnan');
        if mean_freq_spin == 0
            mean_freq_spin = nan;
        end
        matrix_mean_spindle_freq(im,is) = mean_freq_spin;

        mean_freq_cbspin = mean(mean_cbspindle_freq(idx_to_use),'omitnan');
        if mean_freq_cbspin == 0
            mean_freq_cbspin = nan;
        end
        matrix_mean_cbspindle_freq(im,is) = mean_freq_cbspin;   

        mean_frac_low_freq_spin = mean(fraction_low_freq_spindle(idx_to_use),'omitnan');
        if mean_frac_low_freq_spin == 0
            mean_frac_low_freq_spin = nan;
        end
        matrix_fraction_low_freq_spindle(im,is) = mean_frac_low_freq_spin;

        mean_frac_low_freq_cbspin = mean(fraction_low_freq_cbspindle(idx_to_use),'omitnan');
        if mean_frac_low_freq_cbspin == 0
            mean_frac_low_freq_cbspin = nan;
        end
        matrix_fraction_low_freq_cbspindle(im,is) = mean_frac_low_freq_cbspin;

        ripple_sum = sum(amount_of_ripples(idx_to_use),'omitnan');
        if ripple_sum == 0
            ripple_sum = nan;
        end
        matrix_amount_of_ripples(im,is) = ripple_sum;

        ripplecb_sum = sum(amount_of_ripplescb(idx_to_use),'omitnan');
        if ripplecb_sum == 0
            ripplecb_sum = nan;
        end
        matrix_amount_of_ripplescb(im,is) = ripplecb_sum;

        matrix_spindle_coherence(im,is) = mean(mean_spindle_coherence(idx_to_use),'omitnan');
        matrix_spindle_so_coherence(im,is) = mean(mean_so_spindle_coherence(idx_to_use),'omitnan');

        correcting_factor = 0;
        for iii=1:length(idx_to_use)
            correcting_factor = correcting_factor + length(find(data(idx_to_use(iii)).sleep_scores=='REM'))+length(find(data(idx_to_use(iii)).sleep_scores=='NREM'))+length(find(data(idx_to_use(iii)).sleep_scores=='Wake'));
        end
        correcting_factor = 1;
%         correcting_factor = length(idx_to_use);
        
        matrix_CR_perc(im,is) = CR_perc(idx_to_use(1));
        matrix_CR_perc_inc(im,is) = CR_perc_inc(idx_to_use(1));
        matrix_CR_ampl(im,is) = CR_ampl(idx_to_use(1));
        matrix_CR_ampl_inc(im,is) = CR_ampl_inc(idx_to_use(1));

        sum_amount_of_spindles(idx_to_use) = spindle_sum/correcting_factor;
        sum_amount_of_cbspindles(idx_to_use) = spindlecb_sum/correcting_factor;
        sum_amount_of_twitches(idx_to_use) = twitch_sum/correcting_factor;
        sum_amount_of_spindles_with_cb_spindle(idx_to_use) = cb_and_m1_spindle_sum/correcting_factor;
        sum_amount_of_spindles_with_twitches(idx_to_use) = m1_spindle_and_twitch_sum/correcting_factor;

        sum_amount_of_rem(idx_to_use) = rem_sum;
        sum_amount_of_nrem(idx_to_use) = nrem_sum;

        all_mean_dur_spin(idx_to_use) = mean_dur_spin;
        all_mean_dur_cbspin(idx_to_use) = mean_dur_cbspin;
        all_mean_freq_spin(idx_to_use) = mean_freq_spin;
        all_mean_freq_cbspin(idx_to_use) = mean_freq_cbspin;
        all_mean_frac_low_freq_spin(idx_to_use) = mean_frac_low_freq_spin;
        all_mean_frac_low_freq_cbspin(idx_to_use) = mean_frac_low_freq_cbspin;


        
    end
end

% figure, plotmeanandsem(matrix_amount_of_spindles)
figure, plotmeanandsem(matrix_CR_perc)
figure, plotmeanandsem(matrix_CR_perc_inc)
figure, plotmeanandsem(matrix_CR_ampl)
figure, plotmeanandsem(matrix_CR_ampl_inc)
figure, plotmeanandsem(matrix_spindle_coherence)

%%
close all
CR_perc = [data.CR_perc];
CR_perc_inc = [data.CR_perc_inc];
CR_ampl = [data.CR_ampl];
CR_ampl_inc = [data.CR_ampl_inc];

% idx_to_skip = find(CR_perc == 100);
% CR_perc(idx_to_skip) = nan;
% CR_perc_inc(idx_to_skip) = nan;
% CR_ampl(idx_to_skip) = nan;
% CR_ampl_inc(idx_to_skip) = nan;
% sum_amount_of_spindles(idx_to_skip) = nan;
% sum_amount_of_twitches(idx_to_skip) = nan;
% sum_amount_of_cbspindles(idx_to_skip) = nan;
% sum_amount_of_spindles_with_cb_spindle(idx_to_skip) = nan;
% 
% figure(6), plotWithCorrelation(sum_amount_of_spindles,CR_perc)
% xlabel('Spindle count'),ylabel('CR perc')
% figure(7), plotWithCorrelation(sum_amount_of_spindles,CR_perc_inc)
% xlabel('Spindle count'),ylabel('CR perc increase')
% figure(8), plotWithCorrelation(sum_amount_of_spindles,CR_ampl)
% xlabel('Spindle count'),ylabel('CR ampl')
% figure(9), plotWithCorrelation(sum_amount_of_spindles,CR_ampl_inc)
% xlabel('Spindle count'),ylabel('CR ampl increase')
% 
% figure(10), plotWithCorrelation(sum_amount_of_twitches,CR_perc)
% xlabel('Twitch count'),ylabel('CR perc')
% figure(11), plotWithCorrelation(sum_amount_of_twitches,CR_perc_inc)
% xlabel('Twitch count'),ylabel('CR perc increase')
% figure(12), plotWithCorrelation(sum_amount_of_twitches,CR_ampl)
% xlabel('Twitch count'),ylabel('CR ampl')
% figure(13), plotWithCorrelation(sum_amount_of_twitches,CR_ampl_inc)
% xlabel('Twitch count'),ylabel('CR ampl increase')
% 
% figure(14), plotWithCorrelation(sum_amount_of_cbspindles,CR_perc)
% xlabel('Cb spindle count'),ylabel('CR perc')
% figure(15), plotWithCorrelation(sum_amount_of_cbspindles,CR_perc_inc)
% xlabel('Cb spindle count'),ylabel('CR perc increase')
% figure(16), plotWithCorrelation(sum_amount_of_cbspindles,CR_ampl)
% xlabel('Cb spindle count'),ylabel('CR ampl')
% figure(17), plotWithCorrelation(sum_amount_of_cbspindles,CR_ampl_inc)
% xlabel('Cb spindle count'),ylabel('CR ampl increase')
% 
% 
% figure(18), plotWithCorrelation(sum_amount_of_spindles_with_cb_spindle,CR_perc)
% xlabel('Amount of spindles in both cb and m1'),ylabel('CR perc')
% figure(19), plotWithCorrelation(sum_amount_of_spindles_with_cb_spindle,CR_perc_inc)
% xlabel('Amount of spindles in both cb and m1'),ylabel('CR perc increase')
% figure(20), plotWithCorrelation(sum_amount_of_spindles_with_cb_spindle,CR_ampl)
% xlabel('Amount of spindles in both cb and m1'),ylabel('CR ampl')
% figure(21), plotWithCorrelation(sum_amount_of_spindles_with_cb_spindle,CR_ampl_inc)
% xlabel('Amount of spindles in both cb and m1'),ylabel('CR ampl increase')
% 
% figure(18), plotWithCorrelation(sum_amount_of_spindles_with_twitches,CR_perc)
% xlabel('Amount of m1 spindles with twitches'),ylabel('CR perc')
% figure(19), plotWithCorrelation(sum_amount_of_spindles_with_twitches,CR_perc_inc)
% xlabel('Amount of m1 spindles with twitches'),ylabel('CR perc increase')
% figure(20), plotWithCorrelation(sum_amount_of_spindles_with_twitches,CR_ampl)
% xlabel('Amount of m1 spindles with twitches'),ylabel('CR ampl')
% figure(21), plotWithCorrelation(sum_amount_of_spindles_with_twitches,CR_ampl_inc)
% xlabel('Amount of m1 spindles with twitches'),ylabel('CR ampl increase')
% 
% figure(21), plotWithCorrelation(sum_amount_of_rem,CR_perc)
% xlabel('Amount of rem sleep'),ylabel('CR perc')
% figure(22), plotWithCorrelation(sum_amount_of_rem,CR_perc_inc)
% xlabel('Amount of rem sleep'),ylabel('CR perc increase')
% figure(23), plotWithCorrelation(sum_amount_of_rem,CR_ampl)
% xlabel('Amount of rem sleep'),ylabel('CR ampl')
% figure(24), plotWithCorrelation(sum_amount_of_rem,CR_ampl_inc)
% xlabel('Amount of rem sleep'),ylabel('CR ampl increase')
% 
% figure(25), plotWithCorrelation(sum_amount_of_nrem,CR_perc)
% xlabel('Amount of nrem sleep'),ylabel('CR perc')
% figure(26), plotWithCorrelation(sum_amount_of_nrem,CR_perc_inc)
% xlabel('Amount of nrem sleep'),ylabel('CR perc increase')
% figure(27), plotWithCorrelation(sum_amount_of_nrem,CR_ampl)
% xlabel('Amount of nrem sleep'),ylabel('CR ampl')
% figure(28), plotWithCorrelation(sum_amount_of_nrem,CR_ampl_inc)
% xlabel('Amount of nrem sleep'),ylabel('CR ampl increase')
% 
% 
% figure(29), plotWithCorrelation(all_mean_dur_spin,CR_perc)
% xlabel('Mean spindle duration'),ylabel('CR perc')
% figure(30), plotWithCorrelation(all_mean_dur_spin,CR_perc_inc)
% xlabel('Mean spindle duration'),ylabel('CR perc increase')
% figure(31), plotWithCorrelation(all_mean_dur_spin,CR_ampl)
% xlabel('Mean spindle duration'),ylabel('CR ampl')
% figure(32), plotWithCorrelation(all_mean_dur_spin,CR_ampl_inc)
% xlabel('Mean spindle duration'),ylabel('CR ampl increase')
% 
% figure(33), plotWithCorrelation(all_mean_dur_cbspin,CR_perc)
% xlabel('Mean cb spindle duration'),ylabel('CR perc')
% figure(34), plotWithCorrelation(all_mean_dur_cbspin,CR_perc_inc)
% xlabel('Mean cb spindle duration'),ylabel('CR perc increase')
% figure(35), plotWithCorrelation(all_mean_dur_cbspin,CR_ampl)
% xlabel('Mean cb spindle duration'),ylabel('CR ampl')
% figure(36), plotWithCorrelation(all_mean_dur_cbspin,CR_ampl_inc)
% xlabel('Mean cb spindle duration'),ylabel('CR ampl increase')
% 
% figure(37), plotWithCorrelation(all_mean_freq_spin,CR_perc)
% xlabel('Mean freq of spindle'),ylabel('CR perc')
% figure(38), plotWithCorrelation(all_mean_freq_spin,CR_perc_inc)
% xlabel('Mean freq of spindle'),ylabel('CR perc increase')
% figure(39), plotWithCorrelation(all_mean_freq_spin,CR_ampl)
% xlabel('Mean freq of spindle'),ylabel('CR ampl')
% figure(40), plotWithCorrelation(all_mean_freq_spin,CR_ampl_inc)
% xlabel('Mean freq of spindle'),ylabel('CR ampl increase')
% 
% figure(41), plotWithCorrelation(all_mean_freq_cbspin,CR_perc)
% xlabel('Mean freq of cb spindle'),ylabel('CR perc')
% figure(42), plotWithCorrelation(all_mean_freq_cbspin,CR_perc_inc)
% xlabel('Mean freq of cb spindle'),ylabel('CR perc increase')
% figure(43), plotWithCorrelation(all_mean_freq_cbspin,CR_ampl)
% xlabel('Mean freq of cb spindle'),ylabel('CR ampl')
% figure(44), plotWithCorrelation(all_mean_freq_cbspin,CR_ampl_inc)
% xlabel('Mean freq of cb spindle'),ylabel('CR ampl increase')
% 
% figure(45), plotWithCorrelation(all_mean_frac_low_freq_spin,CR_perc)
% xlabel('Fraction low freq spindles'),ylabel('CR perc')
% figure(46), plotWithCorrelation(all_mean_frac_low_freq_spin,CR_perc_inc)
% xlabel('Fraction low freq spindles'),ylabel('CR perc increase')
% figure(47), plotWithCorrelation(all_mean_frac_low_freq_spin,CR_ampl)
% xlabel('Fraction low freq spindles'),ylabel('CR ampl')
% figure(48), plotWithCorrelation(all_mean_frac_low_freq_spin,CR_ampl_inc)
% xlabel('Fraction low freq spindles'),ylabel('CR ampl increase')
% 
% figure(49), plotWithCorrelation(all_mean_frac_low_freq_cbspin,CR_perc)
% xlabel('Fraction low freq cb spindles'),ylabel('CR perc')
% figure(50), plotWithCorrelation(all_mean_frac_low_freq_cbspin,CR_perc_inc)
% xlabel('Fraction low freq cb spindles'),ylabel('CR perc increase')
% figure(51), plotWithCorrelation(all_mean_frac_low_freq_cbspin,CR_ampl)
% xlabel('Fraction low freq cb spindles'),ylabel('CR ampl')
% figure(52), plotWithCorrelation(all_mean_frac_low_freq_cbspin,CR_ampl_inc)
% xlabel('Fraction low freq cb spindles'),ylabel('CR ampl increase')
% fgi = 100;
% figure(fgi), plotWithCorrelation(mean_spindle_coherence,CR_ampl_inc); fgi = fgi + 1;
% xlabel('Spindle coherence'),ylabel('CR ampl increase')
% figure(fgi), plotWithCorrelation(mean_spindle_coherence,CR_perc); fgi = fgi + 1;
% xlabel('Spindle coherence'),ylabel('CR perc')
% 
% figure, plotWithCorrelation(sum_amount_of_spindles,sum_amount_of_cbspindles)

%% Convert to one value per session
close all
mouseNrs = [data.Mouse];
sessionnr = [data.session];
hourNr = [data.hour];
% CR_ampl = [data.CR_ampl];
% CR_ampl_inc = [data.CR_ampl_inc];
% CR_perc = [data.CR_perc];
% CR_perc_inc = [data.CR_perc_inc];

CR_ampl = [data.Retest_ampl];
CR_ampl_inc = [data.Retest_ampl_inc];
CR_perc = [data.Retest_perc];
CR_perc_inc = [data.Retest_perc_inc];

CR_perc = [data.Onset];
CR_perc_inc = [data.PeakTime];
CR_perc = [data.LastRetestPerc];

[matrixValues,matrixCR_ampl,matrixCR_ampl_inc,matrixCR_perc,matrixCR_perc_inc] = plotCorrPerSession(amount_of_spindles, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_spindles');
plotCorrPerSession(amount_of_cbspindles, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_cbspindles');
plotCorrPerSession(amount_of_twitches, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_twitches');
% plotCorrPerSession(amount_of_ripples, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_ripples');
% plotCorrPerSession(amount_of_ripplescb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_ripplescb');
% plotCorrPerSession(amount_of_rem, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_rem');
% plotCorrPerSession(amount_of_nrem, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'amount_of_nrem');

plotCorrPerSession(mean_spindle_coherence, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_spindle_coherence');
% plotCorrPerSession(mean_spindle_coherence_mscoh, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_spindle_coherence');
plotCorrPerSession(mean_so_spindle_coherence, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_so_spindle_coherence');
% plotCorrPerSession(mean_ripple_freq, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ripple_freq');
% plotCorrPerSession(mean_ripple_freq_of_ripple, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ripple_freq_of_ripple');
% plotCorrPerSession(mean_ripplecb_freq, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ripplecb_freq');
% plotCorrPerSession(mean_ripplecb_freq_of_ripple, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ripplecb_freq_of_ripple');
% plotCorrPerSession(mean_ampl_spindle, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ampl_spindle');
% plotCorrPerSession(mean_ampl_spindlecb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_ampl_spindlecb');
% plotCorrPerSession(mean_amount_of_spindle_coherence, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_amount_of_spindle_coherence');
% plotCorrPerSession(mean_amount_of_so_coherence_in_spindle, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'mean_amount_of_so_coherence_in_spindle');

% plotCorrPerSession(zetascoreSpindleSpindleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreSpindleSpindleCb');
% plotCorrPerSession(zetascoreSpindleTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreSpindleTwitch');
% plotCorrPerSession(zetascoreSpindleCbTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreSpindleCbTwitch');
% plotCorrPerSession(zetascoreRippleleRippleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreRippleleRippleCb');
% plotCorrPerSession(zetascoreRippleTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreRippleTwitch');
% plotCorrPerSession(zetascoreRippleCbTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'zetascoreRippleCbTwitch');

% plotCorrPerSession(psth_corSpindleSpindleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corSpindleSpindleCb');
% plotCorrPerSession(psth_corSpindleTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corSpindleTwitch');
% plotCorrPerSession(psth_corSpindleCbTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corSpindleCbTwitch');
% plotCorrPerSession(psth_corRippleleRippleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corRippleleRippleCb');
% plotCorrPerSession(psth_corRippleTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corRippleTwitch');
% plotCorrPerSession(psth_corRippleCbTwitch, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'psth_corRippleCbTwitch');

% plotCorrPerSession(phaseLockValueSpindleEeg, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueSpindleEeg');
% plotCorrPerSession(phaseLockValueSpindleCbEeg, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueSpindleCbEeg');
% plotCorrPerSession(phaseLockValueRippleEeg, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueRippleEeg');
% plotCorrPerSession(phaseLockValueRippleCbEeg, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueRippleCbEeg');
% plotCorrPerSession(phaseLockValueTwitchEeg, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueTwitchEeg');
% plotCorrPerSession(phaseLockValueSpindleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueSpindleCb');
% plotCorrPerSession(phaseLockValueSpindleCbCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueSpindleCbCb');
% plotCorrPerSession(phaseLockValueRippleCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueRippleCb');
% plotCorrPerSession(phaseLockValueRippleCbCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueRippleCbCb');
% plotCorrPerSession(phaseLockValueTwitchCb, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,'phaseLockValueTwitchCb');

%% Split up events per sleep stage (nrem 1/2, 3, and rem)
clc

for i=1:length(data)
    sleep_scores = data(i).sleep_scores;
    sleep_scores(sleep_scores=='NREM1') = 'NREM2';

    amount_of_rem(i) = sum(sleep_scores=='REM');
    amount_of_nrem12(i) = sum(sleep_scores=='NREM2');
    amount_of_nrem3(i) = sum(sleep_scores=='NREM3');
    amount_of_good_recording(i) = sum(sleep_scores=='REM')+sum(sleep_scores=='NREM')+sum(sleep_scores=='Wake');

    % Spindles MC
    if isempty(keep_all_event_times(i).SpindleOutput)
        continue
    end
    spindle_idx = [keep_all_event_times(i).SpindleOutput.idx_start];

    [nrem12_spindles,nrem3_spindles,rem_spindles] = splitUpEventsPerSleepStage(spindle_idx,keep_all_event_times(i).sleep_scores);
    
    data(i).amount_of_nrem12_spindles = length(nrem12_spindles);
    data(i).amount_of_nrem3_spindles = length(nrem3_spindles);
    data(i).amount_of_rem_spindles = length(rem_spindles);
    data(i).freq_of_nrem12_spindles = (60*data(i).fs*length(nrem12_spindles))./amount_of_nrem12(i);
    data(i).freq_of_nrem3_spindles = (60*data(i).fs*length(nrem3_spindles))./amount_of_nrem3(i);
    data(i).freq_of_rem_spindles = (60*data(i).fs*length(rem_spindles))./amount_of_rem(i);
    

    % Spindles CB
    if isempty(keep_all_event_times(i).SpindleCbOutput)
        continue
    end
    spindlecb_idx = [keep_all_event_times(i).SpindleCbOutput.idx_start];

    [nrem12_spindlescb,nrem3_spindlescb,rem_spindlescb] = splitUpEventsPerSleepStage(spindlecb_idx,keep_all_event_times(i).sleep_scores);
    
    data(i).amount_of_nrem12_spindlescb = length(nrem12_spindlescb);
    data(i).amount_of_nrem3_spindlescb = length(nrem3_spindlescb);
    data(i).amount_of_rem_spindlescb = length(rem_spindlescb);
    data(i).freq_of_nrem12_spindlescb = (60*data(i).fs*length(nrem12_spindlescb))./amount_of_nrem12(i);
    data(i).freq_of_nrem3_spindlescb = (60*data(i).fs*length(nrem3_spindlescb))./amount_of_nrem3(i);
    data(i).freq_of_rem_spindlescb = (60*data(i).fs*length(rem_spindlescb))./amount_of_rem(i);

    % Twitch
    if isempty(keep_all_event_times(i).TwitchOutput)
        continue
    end
    twitch_idx = [keep_all_event_times(i).TwitchOutput.idx_start];

    [nrem12_twitch,nrem3_twitch,rem_twitch] = splitUpEventsPerSleepStage(twitch_idx,keep_all_event_times(i).sleep_scores);
    data(i).amount_of_nrem12_twitch = length(nrem12_twitch);
    data(i).amount_of_nrem3_twitch = length(nrem3_twitch);
    data(i).amount_of_rem_twitch = length(rem_twitch);
    data(i).freq_of_nrem12_twitch = (60*data(i).fs*length(nrem12_twitch))./amount_of_nrem12(i);
    data(i).freq_of_nrem3_twitch = (60*data(i).fs*length(nrem3_twitch))./amount_of_nrem3(i);
    data(i).freq_of_rem_twitch = (60*data(i).fs*length(rem_twitch))./amount_of_rem(i);


end


%% FUNCTIONS

function [nrem12_events, nrem3_events,rem_events] = splitUpEventsPerSleepStage(events_idx,sleep_scores)
    sleep_scores(sleep_scores=='NREM1') = 'NREM2';

    sleep_stage_events = sleep_scores(events_idx);

    nrem12_events = events_idx(find(sleep_stage_events == 'NREM2'));
    nrem3_events = events_idx(find(sleep_stage_events == 'NREM3'));
    rem_events = events_idx(find(sleep_stage_events == 'REM'));

    
    
end
function [matrixValues,matrixCR_ampl,matrixCR_ampl_inc,matrixCR_perc,matrixCR_perc_inc] = plotCorrPerSession(vector_input, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,mouseNrs,sessionnr,hourNr,vector_name)
% %1
% CheckCorrWithEBC(vector_input, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,[vector_name,' pooled']);

% % 2
% sessionNrToUse = 3;
% idx_to_use = find(sessionnr == sessionNrToUse);
% hourNrToUse = 3;
% idx_to_use = find(hourNr==hourNrToUse);
idx_to_use = find(sessionnr==5);
disp(['N=',num2str(length(idx_to_use))])
% CheckCorrWithEBC(vector_input(idx_to_use), CR_ampl(idx_to_use), CR_ampl_inc(idx_to_use), CR_perc(idx_to_use), CR_perc_inc(idx_to_use),[vector_name,' selection']);
[meanVectorValues, matrixValues, vectorValues]  = getSessionValues(vector_input(idx_to_use),mouseNrs(idx_to_use),sessionnr(idx_to_use));
[meanCR_ampl,matrixCR_ampl, vectorCR_ampl]  = getSessionValues(CR_ampl(idx_to_use),mouseNrs(idx_to_use),sessionnr(idx_to_use));
[meanCR_ampl_inc,matrixCR_ampl_inc, vectorCR_ampl_inc]  = getSessionValues(CR_ampl_inc(idx_to_use),mouseNrs(idx_to_use),sessionnr(idx_to_use));
[mean_CR_perc,matrixCR_perc, vectorCR_perc]  = getSessionValues(CR_perc(idx_to_use),mouseNrs(idx_to_use),sessionnr(idx_to_use));
[mean_CR_perc_inc,matrixCR_perc_inc, vectorCR_perc_inc]  = getSessionValues(CR_perc_inc(idx_to_use),mouseNrs(idx_to_use),sessionnr(idx_to_use));
CheckCorrWithEBC(vectorValues, vectorCR_ampl, vectorCR_ampl_inc, vectorCR_perc, vectorCR_perc_inc,[vector_name, ' selection']);

% 3
[meanVectorValues, matrixValues, vectorValues]  = getSessionValues(vector_input,mouseNrs,sessionnr);
[meanCR_ampl,matrixCR_ampl, vectorCR_ampl]  = getSessionValues(CR_ampl,mouseNrs,sessionnr);
[meanCR_ampl_inc,matrixCR_ampl_inc, vectorCR_ampl_inc]  = getSessionValues(CR_ampl_inc,mouseNrs,sessionnr);
[mean_CR_perc,matrixCR_perc, vectorCR_perc]  = getSessionValues(CR_perc,mouseNrs,sessionnr);
[mean_CR_perc_inc,matrixCR_perc_inc, vectorCR_perc_inc]  = getSessionValues(CR_perc_inc,mouseNrs,sessionnr);
CheckCorrWithEBC(vectorValues, vectorCR_ampl, vectorCR_ampl_inc, vectorCR_perc, vectorCR_perc_inc,vector_name);
% disp(['N=',num2str(length(vectorValues))])

% 4 mean comparison
CheckCorrWithEBC(meanVectorValues, meanCR_ampl, meanCR_ampl_inc, mean_CR_perc, mean_CR_perc_inc,[vector_name,' mean comparison']);

% 5 plot mean values to check for trend
[~, matrixValues, ~]  = getSessionValues(vector_input,mouseNrs,sessionnr);
[~,matrixCR_ampl, ~]  = getSessionValues(CR_ampl,mouseNrs,sessionnr);
[~,matrixCR_ampl_inc, ~]  = getSessionValues(CR_ampl_inc,mouseNrs,sessionnr);
[~,matrixCR_perc, ~]  = getSessionValues(CR_perc,mouseNrs,sessionnr);
[~,matrixCR_perc_inc, ~]  = getSessionValues(CR_perc_inc,mouseNrs,sessionnr);
plotTrendMatrices(matrixValues,matrixCR_ampl,matrixCR_ampl_inc,matrixCR_perc,matrixCR_perc_inc,vector_name);

end

function [mean_matrixValues, matrixValues, vectorValues] = getSessionValues(input,mouseNrs,sessionnr)
unique_mousenrs = unique(mouseNrs);
matrixValues = nan(length(unique_mousenrs),length(unique(sessionnr)));
counter = 0;
for im=1:length(unique_mousenrs)
    
    idx_mouse = find(mouseNrs==unique_mousenrs(im));
    sessionnrs_for_this_mouse = sort(unique(sessionnr(idx_mouse)));

    for is = 1:length(sessionnrs_for_this_mouse)
        clear idx_to_use
        idx_this_session = find(sessionnr(idx_mouse)==sessionnrs_for_this_mouse(is));
        idx_to_use = idx_mouse(idx_this_session);

        matrixValues(im,is) = mean(input(idx_to_use),'omitnan');
        counter = counter + 1;
        vectorValues(counter) = mean(input(idx_to_use),'omitnan');

    end
end
mean_matrixValues = mean(matrixValues,1,'omitnan');
end

function [R p] = CheckCorrWithEBC(vector_input, CR_ampl, CR_ampl_inc, CR_perc, CR_perc_inc,vector_name)
screenSize = get(0, 'ScreenSize');

% Define the figure width and height
figWidth = 500;
figHeight = 400;

% Calculate the position for the figure to be at the bottom of the screen
% [left, bottom, width, height]
figPosition = [screenSize(3)/2 - figWidth/2, 0, figWidth, figHeight];

% Create the figure with the specified position
figure('Position', figPosition);

n_sub = 2;
n_pl = 1;
comp_with{1} = CR_ampl;
comp_with{2} = CR_ampl_inc;
comp_with{3} = CR_perc;
comp_with{4} = CR_perc_inc;
titles{1} = 'CR_ampl';
titles{2} = 'CR ampl inc';
titles{3} = 'CR perc';
titles{4} = 'CR perc inc';

for i=1:length(comp_with)
    subplot(n_sub,n_sub,i)
    [R(i), p(i)] = plotWithCorrelation(vector_input,comp_with{i});
    ylabel(replace(titles{i},'_',' '))
end
if nargin == 6
    sgtitle(replace(vector_name,'_',' '))
end
end

function zetascore = getZetaScore(input1,input2,fs)
intResampNum = 50;
intPlot =0;
dblUseMaxDur = 5*fs;
[~,sZETA,~,~] = zetatest(input1,input2,dblUseMaxDur,intResampNum,intPlot);
zetascore = sZETA.dblZETA;
end

function psth_cor = getPSTHValue(input1,input2)
n_sec = 5;
in_plot = 0;
in_norm = 1;
idx_baseline = 25:75;
idx_peak = 125:175;
try
psth_line = PETH_plot(input1,input2,n_sec,in_plot,in_norm);
psth_cor = abs(mean(psth_line(idx_peak))-mean(psth_line(idx_baseline)));
catch
    psth_cor = nan;
end

end

function plotTrendMatrices(matrixValues,matrixCR_ampl,matrixCR_ampl_inc,matrixCR_perc,matrixCR_perc_inc,titleName)
screenSize = get(0, 'ScreenSize');

% Define the figure width and height
figWidth = 500;
figHeight = 400;

% Calculate the position for the figure to be at the bottom of the screen
% [left, bottom, width, height]
figPosition = [screenSize(3)/2 - figWidth/2, 0, figWidth, figHeight];

% Create the figure with the specified position
figure('Position', figPosition);

n_sub = 2;
comp_with{1} = matrixCR_ampl;
comp_with{2} = matrixCR_ampl_inc;
comp_with{3} = matrixCR_perc./100;
comp_with{4} = matrixCR_perc_inc./100;
titles{1} = 'CR_ampl';
titles{2} = 'CR ampl inc';
titles{3} = 'CR perc';
titles{4} = 'CR perc inc';
% maxMatrixValues = max(max(matrixValues));
% matrixValues = matrixValues./maxMatrixValues;

for i=1:length(comp_with)
    subplot(n_sub,n_sub,i)
    xvector = 1:length(mean(comp_with{i}));
    plotmeanandstd(comp_with{i},xvector,1,[1 0 0]);
    plotmeanandstd(matrixValues,xvector,1,[0 0 1]);
    ylabel(replace(titles{i},'_',' '))
end
sgtitle(replace(titleName,'_',' '))
end
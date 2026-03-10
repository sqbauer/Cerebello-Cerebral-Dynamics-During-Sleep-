clearvars -except data*
tic
try
    data_all;
catch
    data_all = data;
end

% set up fixed varables
clc
close all
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 20;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
sleep_stages{1} = "NREM1";
sleep_stages{2} = "NREM2";
sleep_stages{3} = "NREM3";
sleep_stages{4} = "REM";
sleep_stages{5} = "Wake";
Mouse_nrs = unique([data_all.Mouse]);
rand_color(1,:) = [0 0.4470 0.7410];
rand_color(2,:) = [0.9290 0.6940 0.1250];
rand_color(3,:) = [0.4940 0.1840 0.5560];
rand_color(4,:) = [0.4660 0.6740 0.1880];
rand_color(5,:) = [0.3010 0.7450 0.9330];
rand_color(6,:) = [0.1 0.4470 0.7410];
rand_color(7,:) = [0.9290 0.6940 0.1250]/2;
rand_color(8,:) = [0.4940 0.1840 0.5560]/2;
rand_color(9,:) = [0.4660 0.6740 0.1880]/2;
rand_color(10,:) = [0.3010 0.7450 0.9330]/2;
psth_size = 501;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];
maxLagValue = 500;
keep_all_amount_of_spindles = [];
keep_all_amount_of_cbspindles = [];
keep_all_spindle_freq = [];
keep_all_cbspindle_freq = [];
keep_all_spindle_dur = [];
keep_all_cbspindle_dur = [];
keep_all_idx_counter = 0;
keep_all_nan_size = 301;
NFFT = 128;
% NFFT = 32;
counter_new = 1;
for imouse = Mouse_nrs
    %  initiate to loop over all blocks of 1 individual mouse
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct maxLagValue lags NFFT all_mean_dircoh_M1_cb all_mean_dircoh_cb_M1 ...
        keep_all* counter_new all_mean_snippets_wcoh 
    
    clear mean_block_lagMaxC_M1_spindle mean_block_lagMaxC_cb_spindle ...
        mean_cc_block_cb_spindle mean_cc_block_M1_spindle  ...
        dircoh* mean_dircoh* mean_cwt*

    % create variables to increase speed of the code
    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1:length(data)
        try
            warning off
        keep_all_idx_counter = keep_all_idx_counter+1;
        mouse_counter = mouse_counter +1;
        [emg, eeg, cb, hip, fs, ref_signal, emg_raw] = giveSleepSignalsCathrinPaper(data,i);

        % Make signal clean by removing movement parts and 
        eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
        emgClean = makeSleepSignalClean(emg,data(i).sleep_scores);
        cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
        hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);
        refClean = makeSleepSignalClean(ref_signal,data(i).sleep_scores);

        emgClean(1:10*fs) = nan;
        eegClean(1:10*fs) = nan;
        cbClean(1:10*fs) = nan;
        fsClean = fs;
        
        % time vector
        tv = createtimevector(eeg,fs);

        % extract spindles and twitches
        SpindleOutput = ExtractSpindleEvents(eegClean,fs);
%         SpindleOutput = ExtractSpindleEvents(hipClean,fs);
        SpindleCbOutput = ExtractSpindleEvents(cbClean,fs);
        SpindleHipOutput = ExtractSpindleEvents(hipClean,fs);
        %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emgClean,fs,MinPeakDistance,twitch_n_std);
        RippleOutput = ExtractRippleEvents(eegClean,fs,emg);
        RippleCbOutput = ExtractRippleEvents(cbClean,fs,emg);
        RippleHipOutput = ExtractRippleEvents(hipClean,fs,emg);
        RippleEMGOutput = ExtractRippleEvents(emg,fs,emg);
        SpindleRefOutput = ExtractSpindleEvents(refClean,fs);

        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;

        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        SpindleCb_start_times = tv(SpindleCbOutput.idx_start)';
        SpindleHip_start_times = tv(SpindleHipOutput.idx_start)';
        SpindleRef_start_times = tv(SpindleRefOutput.idx_start)';
        Ripple_start_times = tv(RippleOutput.idx_start)';
        RippleCb_start_times = tv(RippleCbOutput.idx_start)';
        RippleHip_start_times = tv(RippleHipOutput.idx_start)';
        RippleEMG_start_times = tv(RippleEMGOutput.idx_start)';
        
        spindle_onset = SpindleOutput.idx_start;
        spindle_offset = SpindleOutput.idx_end;
        cbspindle_onset = SpindleCbOutput.idx_start;
        cbspindle_offset = SpindleCbOutput.idx_end;

        [Spindle_start_times_with_cb_spindle, CbSpindle_start_times_with_spindle]=CheckForCloseEvents(Spindle_start_times,SpindleCb_start_times,10);
        lia = ismember(Spindle_start_times,Spindle_start_times_with_cb_spindle);
        Spindle_start_times_M1_only = Spindle_start_times(lia==0);
        sleep_stage_spindle_start_times_M1_only = data(i).sleep_scores(SpindleOutput.idx_start(find(lia==0)));

        %randomize spindle start times
%         Spindle_start_times = shuffle_events_sb(Spindle_start_times);

                % resample to 200 Hz for the directed coherence
%                 newFS = 200;
% %                 newFS = fs;
%                 downSampleFactor = fs/newFS;
%                 eegDownSampled = resample(eeg,newFS,fs);
%                 emgDownSampled = resample(emg,newFS,fs);
%                 cbDownSampled = resample(cb,newFS,fs);
%                 fsDownSampled = fs/downSampleFactor;

                downSampleFactor = 5;
                eegDownSampled = resample(eeg,1,downSampleFactor);
                emgDownSampled = resample(emg,1,downSampleFactor);
                hipDownSampled = resample(hip,1,downSampleFactor);
                cbDownSampled = resample(cb,1,downSampleFactor);
                fsDownSampled = fs/downSampleFactor;

        % time vector
        tv = createtimevector(eeg,fs);

        %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Twitch_start_times = tv(SpindleOutput2.idx_start)';
        %     data(i).Twitch_start_times = Twitch_start_times;
        %     data(i).Spindle_start_times = Spindle_start_times;
        
        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);
        sleep_stage_spindlescb{i} = data(i).sleep_scores(SpindleCbOutput.idx_start);
        sleep_stage_spindleship{i} = data(i).sleep_scores(SpindleHipOutput.idx_start);
        sleep_stage_ripple{i} = data(i).sleep_scores(RippleOutput.idx_start);
        sleep_stage_rippleHip{i} = data(i).sleep_scores(RippleHipOutput.idx_start);
        

        % store sleep spindle characteristics
        spindleAmpl = SpindleOutput.heightOfEvents;
        spindleCbAmpl = SpindleCbOutput.heightOfEvents;
        spindleDur = SpindleOutput.duration_event;
        spindleCbDur = SpindleCbOutput.duration_event;
        spindleFreq = SpindleOutput.fftStrongestFreq;
        spindleCbFreq = SpindleCbOutput.fftStrongestFreq;
        
        idx_spindle{i} = SpindleOutput.idx_event;
        idx_spindlecb{i} = SpindleCbOutput.idx_event;
        idx_spindlehip{i} = SpindleHipOutput.idx_event;

        % save emg snippet of twitch per sleep stage
        snippets_nrem = [];
        snippets_nrem1 = [];
        snippets_nrem2 = [];
        snippets_nrem3 = [];
        duration_twitch_nrem = [];
        duration_twitch_nrem1 = [];
        duration_twitch_nrem2 = [];
        duration_twitch_nrem3 = [];
        rect_emg = rectify(emg,fs);
        isDone = 0;
        whileCounter = 0;

%         while isDone == 0
%             whileCounter = whileCounter +1;
%             randTwitchIdx = shuffle_events_sb(TwitchOutput.idx_start'); 
%             sleep_stage_twitches{i} = data(i).sleep_scores(randTwitchIdx);
%             Twitch_start_times = tv(randTwitchIdx)';
%         % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        % idx_to_del = [find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM1'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        % idx_to_del = [find(sleep_stage_twitches{i}=='REM'),find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM1'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        % idx_to_del = [find(sleep_stage_twitches{i}=='REM'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%         idx_to_del = [find(sleep_stage_twitches{i}=='REM'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%                 idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];
%         if length(Twitch_start_times) > 5 || whileCounter > 10
%             isDone = 1;
%         end
%         end


        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];
        idx_spindle{i}(idx_to_del) = [];
        spindleAmpl(idx_to_del) = [];
        spindleFreq(idx_to_del) = [];
        spindleDur(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindle_start_times_M1_only=='Wake'),find(sleep_stage_spindle_start_times_M1_only=='No score'),find(sleep_stage_spindle_start_times_M1_only=='Unknown'),find(sleep_stage_spindle_start_times_M1_only=='Undefined'),find(sleep_stage_spindle_start_times_M1_only=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        sleep_stage_spindle_start_times_M1_only(idx_to_del) = [];
        

        idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleCb_start_times(idx_to_del) = [];
        idx_spindlecb{i}(idx_to_del) = [];
        spindleCbAmpl(idx_to_del) = [];
        spindleCbFreq(idx_to_del) = [];
        spindleCbDur(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindleship{i}=='Wake'),find(sleep_stage_spindleship{i}=='No score'),find(sleep_stage_spindleship{i}=='Unknown'),find(sleep_stage_spindleship{i}=='Undefined'),find(sleep_stage_spindleship{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleHip_start_times(idx_to_del) = [];
        idx_spindlehip{i}(idx_to_del) = [];

%         idx_to_del = [find(sleep_stage_ripple{i}=='No score'),find(sleep_stage_ripple{i}=='Unknown'),find(sleep_stage_ripple{i}=='Undefined'),find(sleep_stage_ripple{i}=='Movement')];
%         %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
%         Ripple_start_times(idx_to_del) = [];

        % store frequency of twitches 
        amountNrem1 = length(find(data(i).sleep_scores=="NREM1"));
        amountNrem2 = length(find(data(i).sleep_scores=="NREM2"));
        amountNrem3 = length(find(data(i).sleep_scores=="NREM3"));
        amountNrem2 = amountNrem1+amountNrem2;
        amountRem = length(find(data(i).sleep_scores=="REM"));
        
        amountTwitchNrem1 = length(find(sleep_stage_twitches{i}=="NREM1"));
        amountTwitchNrem2 = length(find(sleep_stage_twitches{i}=="NREM2"));
        amountTwitchNrem3 = length(find(sleep_stage_twitches{i}=="NREM3"));
        amountTwitchNrem2 = amountTwitchNrem1 + amountTwitchNrem2;
        amountTwitchRem = length(find(sleep_stage_twitches{i}=="REM"));

        if amountNrem2 == 0 
            twitchFreqNrem2(i) = nan; 
        else 
            twitchFreqNrem2(i) = amountTwitchNrem2*fs*60/amountNrem2;
        end
        
        if amountNrem3 == 0 
            twitchFreqNrem3(i) = nan; 
        else 
            twitchFreqNrem3(i) = amountTwitchNrem3*fs*60/amountNrem3;
        end

        if amountRem == 0
            twitchFreqRem(i) = nan; 
        else 
            twitchFreqRem(i) = amountTwitchRem*fs*60/amountRem;
        end

        % store amplitude of different sleep states
        idxREM = find(data(i).sleep_scores=="REM");
        idxNREM1 = find(data(i).sleep_scores=="NREM1");
        idxNREM2 = find(data(i).sleep_scores=="NREM2");
        idxNREM3 = find(data(i).sleep_scores=="NREM3");
        idxNREM2 = sort([idxNREM1, idxNREM2]);
        idxWake = find(data(i).sleep_scores=="Wake");
        
        ampl_eeg = abs(hilbert(eeg));
        ampl_cb = abs(hilbert(cb));
        ampl_hip = abs(hilbert(hip));
        
        m_ampl_eeg(i,1) = mean(ampl_eeg(idxREM),'omitnan');
        m_ampl_eeg(i,2) = mean(ampl_eeg(idxNREM2),'omitnan');
        m_ampl_eeg(i,3) = mean(ampl_eeg(idxNREM3),'omitnan');
        m_ampl_eeg(i,4) = mean(ampl_eeg(idxWake),'omitnan');
        
        s_ampl_eeg(i,1) = std(ampl_eeg(idxREM),'omitnan');
        s_ampl_eeg(i,2) = std(ampl_eeg(idxNREM2),'omitnan');
        s_ampl_eeg(i,3) = std(ampl_eeg(idxNREM3),'omitnan');
        s_ampl_eeg(i,4) = std(ampl_eeg(idxWake),'omitnan');

        m_ampl_cb(i,1) = mean(ampl_cb(idxREM),'omitnan');
        m_ampl_cb(i,2) = mean(ampl_cb(idxNREM2),'omitnan');
        m_ampl_cb(i,3) = mean(ampl_cb(idxNREM3),'omitnan');
        m_ampl_cb(i,4) = mean(ampl_cb(idxWake),'omitnan');
        
        s_ampl_cb(i,1) = std(ampl_cb(idxREM),'omitnan');
        s_ampl_cb(i,2) = std(ampl_cb(idxNREM2),'omitnan');
        s_ampl_cb(i,3) = std(ampl_cb(idxNREM3),'omitnan');
        s_ampl_cb(i,4) = std(ampl_cb(idxWake),'omitnan');

        m_ampl_hip(i,1) = mean(ampl_hip(idxREM),'omitnan');
        m_ampl_hip(i,2) = mean(ampl_hip(idxNREM2),'omitnan');
        m_ampl_hip(i,3) = mean(ampl_hip(idxNREM3),'omitnan');
        m_ampl_hip(i,4) = mean(ampl_hip(idxWake),'omitnan');

        s_ampl_hip(i,1) = std(ampl_hip(idxREM),'omitnan');
        s_ampl_hip(i,2) = std(ampl_hip(idxNREM2),'omitnan');
        s_ampl_hip(i,3) = std(ampl_hip(idxNREM3),'omitnan');
        s_ampl_hip(i,4) = std(ampl_hip(idxWake),'omitnan');
        
        % Stor the spindle characteristics
        mouse_spindleFreq(i) = mean(spindleFreq,'omitnan');
        mouse_spindleCbFreq(i) = mean(spindleCbFreq,'omitnan');
        mouse_spindleAmpl(i) = mean(spindleAmpl,'omitnan');
        mouse_spindleCbAmpl(i) = mean(spindleCbAmpl,'omitnan');
        mouse_spindleDur(i) = mean(spindleDur,'omitnan');
        mouse_spindleCbDur(i) = mean(spindleCbDur,'omitnan');
        
        % store mean cwt for different sleep stages
        flim = [0 30];
        stepsize = 0.1;
        fvector = flim(1):stepsize:flim(2);
        
        idxNREM12 = [idxNREM1,idxNREM2];
        cwt_data_m1 = spectrogram_cwt_sb(eeg,fs,flim,stepsize);
        cwt_data_cb = spectrogram_cwt_sb(cb,fs,flim,stepsize);
        cwt_data_hip = spectrogram_cwt_sb(hip,fs,flim,stepsize);

        mean_cwt_nrem12_m1(i,:) = mean(cwt_data_m1(:,idxNREM12),2);
        mean_cwt_nrem3_m1(i,:) = mean(cwt_data_m1(:,idxNREM3),2);
        mean_cwt_rem_m1(i,:) = mean(cwt_data_m1(:,idxREM),2);
        mean_cwt_wake_m1(i,:) = mean(cwt_data_m1(:,idxWake),2);
        mean_cwt_nrem12_cb(i,:) = mean(cwt_data_cb(:,idxNREM12),2);
        mean_cwt_nrem3_cb(i,:) = mean(cwt_data_cb(:,idxNREM3),2);
        mean_cwt_rem_cb(i,:) = mean(cwt_data_cb(:,idxREM),2);
        mean_cwt_wake_cb(i,:) = mean(cwt_data_cb(:,idxWake),2);
        mean_cwt_nrem12_hip(i,:) = mean(cwt_data_hip(:,idxNREM12),2);
        mean_cwt_nrem3_hip(i,:) = mean(cwt_data_hip(:,idxNREM3),2);
        mean_cwt_rem_hip(i,:) = mean(cwt_data_hip(:,idxREM),2);
        mean_cwt_wake_hip(i,:) = mean(cwt_data_hip(:,idxWake),2);
        
        idxTwitch = find(TwitchOutput.logical_vector_twitch==1);
        idxTwitchnrem12 = intersect(idxNREM12,idxTwitch);
        idxTwitchnrem3 = intersect(idxNREM3,idxTwitch);
        idxTwitchrem = intersect(idxREM,idxTwitch);
        idxTwitchwake = intersect(idxWake,idxTwitch);

        mean_cwt_twitch_eeg(i,:) = mean(cwt_data_m1(:,idxTwitch),2);
        mean_cwt_twitch_eeg_nrem12(i,:) = mean(cwt_data_m1(:,idxTwitchnrem12),2);
        mean_cwt_twitch_eeg_nrem3(i,:) = mean(cwt_data_m1(:,idxTwitchnrem3),2);
        mean_cwt_twitch_eeg_rem(i,:) = mean(cwt_data_m1(:,idxTwitchrem),2);
        mean_cwt_twitch_eeg_wake(i,:) = mean(cwt_data_m1(:,idxTwitchwake),2);

        mean_cwt_twitch_cb(i,:) = mean(cwt_data_cb(:,idxTwitch),2);
        mean_cwt_twitch_cb_nrem12(i,:) = mean(cwt_data_cb(:,idxTwitchnrem12),2);
        mean_cwt_twitch_cb_nrem3(i,:) = mean(cwt_data_cb(:,idxTwitchnrem3),2);
        mean_cwt_twitch_cb_rem(i,:) = mean(cwt_data_cb(:,idxTwitchrem),2);
        mean_cwt_twitch_cb_wake(i,:) = mean(cwt_data_cb(:,idxTwitchwake),2);

        mean_cwt_twitch_hip(i,:) = mean(cwt_data_hip(:,idxTwitch),2);
        mean_cwt_twitch_hip_nrem12(i,:) = mean(cwt_data_hip(:,idxTwitchnrem12),2);
        mean_cwt_twitch_hip_nrem3(i,:) = mean(cwt_data_hip(:,idxTwitchnrem3),2);
        mean_cwt_twitch_hip_rem(i,:) = mean(cwt_data_hip(:,idxTwitchrem),2);
        mean_cwt_twitch_hip_wake(i,:) = mean(cwt_data_hip(:,idxTwitchwake),2);

        clear cwt_data_*
        flim = [0 50];
        stepsize = 0.1;
        fvector2 = flim(1):stepsize:flim(2);
        cwt_data_emg = spectrogram_cwt_sb(emg_raw,fs,flim,stepsize);

        mean_cwt_twitch_emg(i,:) = mean(cwt_data_emg(:,idxTwitch),2);
        mean_cwt_twitch_emg_nrem12(i,:) = mean(cwt_data_emg(:,idxTwitchnrem12),2);
        mean_cwt_twitch_emg_nrem3(i,:) = mean(cwt_data_emg(:,idxTwitchnrem3),2);
        mean_cwt_twitch_emg_rem(i,:) = mean(cwt_data_emg(:,idxTwitchrem),2);
        mean_cwt_twitch_emg_wake(i,:) = mean(cwt_data_emg(:,idxTwitchwake),2);
        clear cwt_data_*

        % store amount of twitches and spindles
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);
        amount_of_cbspindles(i) = length(SpindleCb_start_times);
        amount_of_ripples(i) = length(Ripple_start_times);

        % keep_all_event_times(keep_all_idx_counter).Twitch_start_times = Twitch_start_times;
        % keep_all_event_times(keep_all_idx_counter).TwitchOutput = TwitchOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).Spindle_start_times = Spindle_start_times;
        % keep_all_event_times(keep_all_idx_counter).SpindleOutput = SpindleOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).SpindleCb_start_times = SpindleCb_start_times;
        % keep_all_event_times(keep_all_idx_counter).SpindleCbOutput = SpindleCbOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).SpindleHip_start_times = SpindleHip_start_times;
        % keep_all_event_times(keep_all_idx_counter).SpindleHipOutput = SpindleHipOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).Ripple_start_times = Ripple_start_times;
        % keep_all_event_times(keep_all_idx_counter).RippleOutput = RippleOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).RippleCb_start_times = RippleCb_start_times;
        % keep_all_event_times(keep_all_idx_counter).RippleCbOutput= RippleCbOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).RippleHip_start_times = RippleHip_start_times;
        % keep_all_event_times(keep_all_idx_counter).RippleHipOutput = RippleHipOutput;
        % 
        % keep_all_event_times(keep_all_idx_counter).sleep_scores = data(i).sleep_scores;
        % keep_all_event_times(keep_all_idx_counter).tv = tv;
        


        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);
        if length(SpindleCb_start_times) > 10 && length(Spindle_start_times) > 10 && length(Twitch_start_times) > 5 %&& length(RippleHip_start_times) > 5 
%             [psth_line_spindle_m1_cb(i,:), xvector] = PETH_plot(Twitch_start_times,SpindleCb_start_times,n_sec,0,1);

            psth_line_spindle_m1_cb(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_m1_ripple_m1(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_cb_ripple_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_spindle_m1_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_spindle_cb_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_m1(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_m1(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_ripple_m1_ripple_cb(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_m1_only_spindle_cb(i,:) = nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_cb_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_ripple_cb_ripple_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_ripple_m1_ripple_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_m1_hip(i,:) = nan(1,keep_all_nan_size);

                        [psth_line_spindle_m1_cb(i,:), xvector] = PETH_plot(Spindle_start_times,SpindleCb_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_ripple_m1(i,:), xvector] = PETH_plot(Spindle_start_times,Ripple_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_ripple_hip(i,:), xvector] = PETH_plot(Spindle_start_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_hip(i,:), xvector] = PETH_plot(Spindle_start_times,SpindleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_ripple_cb(i,:), xvector] = PETH_plot(SpindleCb_start_times,RippleCb_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_ripple_hip(i,:), xvector] = PETH_plot(SpindleCb_start_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_hip(i,:), xvector] = PETH_plot(SpindleCb_start_times,SpindleHip_start_times,n_sec,0,1);
                        [psth_line_twitch_ripple_m1(i,:), xvector] = PETH_plot(Twitch_start_times,Ripple_start_times,n_sec,0,1);
                        [psth_line_twitch_ripple_hip(i,:), xvector] = PETH_plot(Twitch_start_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_twitch_ripple_cb(i,:), xvector] = PETH_plot(Twitch_start_times,RippleCb_start_times,n_sec,0,1);
                        [psth_line_twitch_spindle_m1(i,:), xvector] = PETH_plot(Twitch_start_times,Spindle_start_times,n_sec,0,1);
                        [psth_line_twitch_spindle_cb(i,:), xvector] = PETH_plot(Twitch_start_times,SpindleCb_start_times,n_sec,0,1);
                        [psth_line_twitch_spindle_hip(i,:), xvector] = PETH_plot(Twitch_start_times,SpindleHip_start_times,n_sec,0,1);
                        
                        [psth_line_ripple_m1_ripple_cb(i,:), xvector] = PETH_plot(Ripple_start_times,RippleCb_start_times,n_sec,0,1);                
                        [psth_line_ripple_m1_ripple_hip(i,:), xvector] = PETH_plot(Ripple_start_times,RippleHip_start_times,n_sec,0,1);                
                        [psth_line_ripple_cb_ripple_hip(i,:), xvector] = PETH_plot(RippleCb_start_times,RippleHip_start_times,n_sec,0,1);                
                        
                        [psth_line_spindle_m1_only_spindle_cb(i,:), xvector] = PETH_plot(Spindle_start_times_M1_only,SpindleCb_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_ref(i,:), xvector] = PETH_plot(Spindle_start_times,SpindleRef_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_ref(i,:), xvector] = PETH_plot(SpindleCb_start_times,SpindleRef_start_times,n_sec,0,1);
                        [psth_line_spindle_hip_ref(i,:), xvector] = PETH_plot(SpindleHip_start_times,SpindleRef_start_times,n_sec,0,1);
    
        keep_all_event_times(keep_all_idx_counter).mousenr = data(i).Mouse;
        keep_all_event_times(keep_all_idx_counter).name = data(i).name;
        
        keep_all_event_times(keep_all_idx_counter).Twitch_start_times = Twitch_start_times;
        keep_all_event_times(keep_all_idx_counter).TwitchOutput = TwitchOutput;
        
        keep_all_event_times(keep_all_idx_counter).Spindle_start_times = Spindle_start_times;
        keep_all_event_times(keep_all_idx_counter).SpindleOutput = SpindleOutput;
        
        keep_all_event_times(keep_all_idx_counter).SpindleCb_start_times = SpindleCb_start_times;
        keep_all_event_times(keep_all_idx_counter).SpindleCbOutput = SpindleCbOutput;

        keep_all_event_times(keep_all_idx_counter).SpindleHip_start_times = SpindleHip_start_times;
        keep_all_event_times(keep_all_idx_counter).SpindleHipOutput = SpindleHipOutput;

        keep_all_event_times(keep_all_idx_counter).Ripple_start_times = Ripple_start_times;
        keep_all_event_times(keep_all_idx_counter).RippleOutput = RippleOutput;

        keep_all_event_times(keep_all_idx_counter).RippleCb_start_times = RippleCb_start_times;
        keep_all_event_times(keep_all_idx_counter).RippleCbOutput= RippleCbOutput;
        
        keep_all_event_times(keep_all_idx_counter).RippleHip_start_times = RippleHip_start_times;
        keep_all_event_times(keep_all_idx_counter).RippleHipOutput = RippleHipOutput;

        keep_all_event_times(keep_all_idx_counter).sleep_scores = data(i).sleep_scores;
        keep_all_event_times(keep_all_idx_counter).tv = tv;
        

                        numSeconds = 20;

            snippet_M1_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,eeg,tv,numSeconds*fs);
            snippet_cb_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,cb,tv,numSeconds*fs);

            clear cc lagMaxC
            for ii=1:length(SpindleCb_start_times)
                %                 M1_temp = snippet_M1_around_cb_spindle(ii,:);
                %                 cb_temp = snippet_cb_around_cb_spindle(ii,:);
                idx = idx_spindlecb{i}{ii};
                M1_temp = eeg(idx);
                cb_temp = cb(idx);
                %                 [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, NFFT,fs);
                %                 dircoh_M1_cb_cb_spindle(ii,:) = I12;
                %                 dircoh_cb_M1_cb_spindle(ii,:) = I21;

                [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
                [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
            end
            mean_cc_block_cb_spindle(i,:) = mean(abs(cc),'omitnan');
            mean_block_lagMaxC_cb_spindle(i) = mean(lagMaxC,'omitnan');

            %                    snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(eeg,fs,9,16,5),tv,numSeconds*fs);
            %                    snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(cb,fs,9,16,5),tv,numSeconds*fs);
            tvDownSampled = createtimevector(eegDownSampled,fsDownSampled);

            % snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            % snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
% %             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            % snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Twitch_start_times,hipDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            % snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Twitch_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            % snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Ripple_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            % snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Ripple_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times_M1_only,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times_M1_only,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
            
        % All Ripples    
        % idx_to_del = [find(sleep_stage_rippleHip=='Wake'),find(sleep_stage_rippleHip=='No score'),find(sleep_stage_rippleHip=='Unknown'),find(sleep_stage_rippleHip=='Undefined'),find(sleep_stage_rippleHip=='Movement')];
        % NREM12 Ripples    
        idx_to_del = [find(sleep_stage_rippleHip{i}=='NREM3'),find(sleep_stage_rippleHip{i}=='REM'),find(sleep_stage_rippleHip{i}=='Wake'),find(sleep_stage_rippleHip{i}=='No score'),find(sleep_stage_rippleHip{i}=='Unknown'),find(sleep_stage_rippleHip{i}=='Undefined'),find(sleep_stage_rippleHip{i}=='Movement')];
        % % NREM3 Ripples   
        % idx_to_del = [find(sleep_stage_rippleHip{i}=='REM'),find(sleep_stage_rippleHip{i}=='NREM1'),find(sleep_stage_rippleHip{i}=='NREM2'),find(sleep_stage_rippleHip{i}=='Wake'),find(sleep_stage_rippleHip{i}=='No score'),find(sleep_stage_rippleHip{i}=='Unknown'),find(sleep_stage_rippleHip{i}=='Undefined'),find(sleep_stage_rippleHip{i}=='Movement')];
        
        sleep_stage_rippleHip(idx_to_del) = [];
        RippleHip_start_times(idx_to_del) = [];


            numSeconds = 10;
            snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(RippleHip_start_times,eeg,tv,numSeconds*fs);
            snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(RippleHip_start_times,hip,tv,numSeconds*fs);

            clear cc lagMaxC
            for ii=1:size(snippet_M1_around_M1_spindle,1)
                disp(num2str(ii))
                                M1_temp = snippet_M1_around_M1_spindle(ii,:);
                                cb_temp = snippet_cb_around_M1_spindle(ii,:);

                                [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, 256,fs);
                                dircoh_M1_cb_M1_spindle(ii,:) = I12;
                                dircoh_cb_M1_M1_spindle(ii,:) = I21;
                                dircoh_diff_spindle(ii,:) = I12-I21;

                [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
                [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
            end
            mean_cc_block_M1_spindle(i,:) = mean(abs(cc),'omitnan');
            mean_block_lagMaxC_M1_spindle(i) = mean(lagMaxC,'omitnan');
                        mean_dircoh_M1_cb_M1_spindle(i,:) = mean(dircoh_M1_cb_M1_spindle,'omitnan');
                        mean_dircoh_cb_M1_M1_spindle(i,:) = mean(dircoh_cb_M1_M1_spindle,'omitnan');
                        mean_dircoh_diff_spindle(i,:) = mean(dircoh_diff_spindle,'omitnan');

            cbClean = fillmissing(cbClean,'constant',0);
            eegClean = fillmissing(eegClean,'constant',0);
            resampleFactorClean = 10;
            cbDownSampled = resample(cb,1,resampleFactorClean);
            eegDownSampled = resample(eeg,1,resampleFactorClean);
            hipDownSampled = resample(hip,1,resampleFactorClean);
            fsClean = fs/resampleFactorClean;
            
%             [wcoh_data,cws_data,fwc] = wcoherence_staf(eegDownSampled,cbDownSampled,fsClean,[0 30],0.1);
%             [wcoh_data,cws_data,fwc] = wcoherence_staf(hipDownSampled,cbDownSampled,fsClean,[0 30],0.1);
            [wcoh_data,cws_data,fwc] = wcoherence_staf(eegDownSampled,cbDownSampled,fsClean,[0 30],0.1);
%             [wcoh_data,cws_data,fwc] = wcoherence_staf(eegDownSampled,cbDownSampled,fsClean,[0 30],0.1);
            tvTemp = createtimevector(wcoh_data(1,:),fsClean);
%             snippets_wcoh = ExtractSnippetAroundEvent(Spindle_start_times,wcoh_data,tvTemp,4*fsClean);  
            snippets_wcoh = ExtractSnippetAroundEvent(Spindle_start_times,wcoh_data,tvTemp,4*fsClean);  
%             snippets_wcoh = ExtractSnippetAroundEvent(Spindle_start_times_M1_only./resampleFactorClean,wcoh_data,tv,4*fsClean);  
    	    
            [I12,I21,coh,ph12,ph21,phcoh,freqvec2] = dircoh(eegDownSampled, cbDownSampled, 256,fsClean);
            dircoh_M1_cb(i,:) = I12;
            dircoh_cb_M1(i,:) = I21;
        else
            disp('Follow else path')
            psth_line_spindle_m1_cb(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_m1_ripple_m1(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_cb_ripple_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_spindle_m1_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_spindle_cb_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_m1(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_hip(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_ripple_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_m1(i,:)= nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_cb(i,:)= nan(1,keep_all_nan_size);
            psth_line_ripple_m1_ripple_cb(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_m1_only_spindle_cb(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_m1_ref(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_cb_ref(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_hip_ref(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_cb_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_spindle_m1_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_ripple_m1_ripple_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_ripple_cb_ripple_hip(i,:) = nan(1,keep_all_nan_size);
            psth_line_twitch_spindle_hip(i,:) = nan(1,keep_all_nan_size);

            mean_cc_block_cb_spindle(i,:) = nan(1,1001);
            mean_block_lagMaxC_cb_spindle(i) = nan;
            mean_cc_block_M1_spindle(i,:) = nan(1,1001);
            mean_block_lagMaxC_M1_spindle(i) = nan;

            mean_dircoh_M1_cb_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
            mean_dircoh_cb_M1_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
            mean_dircoh_diff_spindle(i,:) = nan(1,(NFFT/2)+1);

            dircoh_M1_cb(i,:) = nan(1,129);
            dircoh_cb_M1(i,:) = nan(1,129);
            
            snippets_wcoh{1} = nan(301,308);
            snippets_wcoh{2} = nan(301,308);
            snippets_wcoh{3} = nan(301,308);

        end
        keep_all_twitch{counter_new} = Twitch_start_times;
        keep_all_cb_spindles{counter_new} = SpindleCb_start_times;
        keep_all_spindles{counter_new} = Spindle_start_times;
        counter_new = counter_new+1;
        catch me
            if contains(me.message,'stop')
                error(me.message)
            else
                disp(me.message)
            end
            amount_of_spindles(i) = 0;
            amount_of_twitches(i) = 0;
            amount_of_cbspindles(i) = 0;
            continue
        end
        try
        % frequency
        mouse_spindle_freq(i) = mean(SpindleOutput.fftStrongestFreq);
        mouse_cb_spindle_freq(i) = mean(SpindleCbOutput.fftStrongestFreq);
        
        % duration
        mouse_spindle_dur(i) = mean(SpindleOutput.duration_event);
        mouse_cb_spindle_dur(i) = mean(SpindleCbOutput.duration_event);
        
        % fraction low freq
        mouse_fraction_low_freq_spindles(i) = length(find(SpindleOutput.fftStrongestFreq<13))/length(SpindleOutput.idx_start);
        mouse_fraction_low_freq_cbspindles(i) = length(find(SpindleCbOutput.fftStrongestFreq<13))/length(SpindleCbOutput.idx_start);
        

        mouse_mean_snippet_wcoh{i} = GetMeanFromSnippetCell(snippets_wcoh);

        keep_all_spindle_freq = [keep_all_spindle_freq, SpindleOutput.fftStrongestFreq];
        keep_all_cbspindle_freq = [keep_all_spindle_freq, SpindleOutput.fftStrongestFreq];
        
        keep_all_spindle_dur = [keep_all_spindle_freq, SpindleCbOutput.duration_event];
        keep_all_cbspindle_dur = [keep_all_spindle_freq, SpindleCbOutput.duration_event];
        
        catch me 
            warning(me.message)
        end
    end
    mean_psth_line_spindle_m1_cb(imouse,:) = mean(psth_line_spindle_m1_cb,'omitnan');
    mean_psth_line_spindle_m1_ripple_m1(imouse,:) = mean(psth_line_spindle_m1_ripple_m1,'omitnan');
    mean_psth_line_spindle_cb_ripple_cb(imouse,:) = mean(psth_line_spindle_cb_ripple_cb,'omitnan');
    mean_psth_line_spindle_m1_ripple_hip(imouse,:) = mean(psth_line_spindle_m1_ripple_hip,'omitnan');
    mean_psth_line_spindle_cb_ripple_hip(imouse,:) = mean(psth_line_spindle_cb_ripple_hip,'omitnan');
    mean_psth_line_twitch_ripple_hip(imouse,:) = mean(psth_line_twitch_ripple_hip,'omitnan');
    mean_psth_line_twitch_ripple_m1(imouse,:) = mean(psth_line_twitch_ripple_m1,'omitnan');
    mean_psth_line_twitch_ripple_cb(imouse,:) = mean(psth_line_twitch_ripple_cb,'omitnan');
    mean_psth_line_twitch_spindle_m1(imouse,:) = mean(psth_line_twitch_spindle_m1,'omitnan');
    mean_psth_line_twitch_spindle_cb(imouse,:) = mean(psth_line_twitch_spindle_cb,'omitnan');
    mean_psth_line_ripple_m1_ripple_cb(imouse,:) = mean(psth_line_ripple_m1_ripple_cb,'omitnan');
    mean_psth_line_spindle_m1_only_spindle_cb(imouse,:) = mean(psth_line_spindle_m1_only_spindle_cb,'omitnan');
    mean_psth_line_twitch_spindle_hip(imouse,:) = mean(psth_line_twitch_spindle_hip,'omitnan');
    mean_psth_line_spindle_cb_hip(imouse,:) = mean(psth_line_spindle_cb_hip,'omitnan');
    mean_psth_line_ripple_cb_ripple_hip(imouse,:) = mean(psth_line_ripple_cb_ripple_hip,'omitnan');
    mean_psth_line_ripple_m1_ripple_hip(imouse,:) = mean(psth_line_ripple_m1_ripple_hip,'omitnan');
    mean_psth_line_spindle_m1_hip(imouse,:) = mean(psth_line_spindle_m1_hip,'omitnan');
    mean_psth_line_spindle_m1_ref(imouse,:) = mean(psth_line_spindle_m1_ref,'omitnan');
    mean_psth_line_spindle_cb_ref(imouse,:) = mean(psth_line_spindle_cb_ref,'omitnan');
    mean_psth_line_spindle_hip_ref(imouse,:) = mean(psth_line_spindle_hip_ref,'omitnan');

    mean_cc_mouse_M1_spindle(imouse,:) = mean(mean_cc_block_M1_spindle,'omitnan');
    mean_cc_mouse_cb_spindle(imouse,:) = mean(mean_cc_block_cb_spindle,'omitnan');
    mean_mouse_lagMaxC_M1_spindle(imouse) = mean(mean_block_lagMaxC_M1_spindle,'omitnan');
    mean_mouse_lagMaxC_cb_spindle(imouse) = mean(mean_block_lagMaxC_cb_spindle,'omitnan');
        mean_mouse_mean_dircoh_M1_cb_M1_spindle(imouse,:) = mean(mean_dircoh_M1_cb_M1_spindle,'omitnan');
        mean_mouse_mean_dircoh_cb_M1_M1_spindle(imouse,:) = mean(mean_dircoh_cb_M1_M1_spindle,'omitnan');
%         mean_mouse_mean_dircoh_diff_spindle(imouse,:) = mean(mean_dircoh_diff_spindle,'omitnan');
        mean_mouse_mean_dircoh_diff_spindle(imouse,:) = mean_mouse_mean_dircoh_M1_cb_M1_spindle(imouse,:)-mean_mouse_mean_dircoh_cb_M1_M1_spindle(imouse,:);
%         figure(19400)
%         plotmeanandstd(mean_dircoh_M1_cb_M1_spindle,freqvec,1,'b','M1 --> Cb')
%         plotmeanandstd(mean_dircoh_cb_M1_M1_spindle,freqvec,1,'r','Cb --> M1')
%         
%         filePath = ['\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Directed coherence twitch\Mouse examples\Dircoh_around_m1_spindle_for_mouse_',num2str(imouse)];
%         MakeSuitableForIllustratorAndSaveFigure(filePath)
%         close

    %     mean_mouse_mean_dircoh_M1_cb_cb_spindle(imouse,:) = mean(mean_dircoh_M1_cb_cb_spindle,'omitnan');
    %     mean_mouse_mean_dircoh_cb_M1_cb_spindle(imouse,:) = mean(mean_dircoh_cb_M1_cb_spindle,'omitnan');
    %     mean_mouse_matrix_cb_M1{imouse} = GetMeanFromSnippetCell(mean_block_matrix_cb_M1);
    %     mean_mouse_matrix_M1_cb{imouse} = GetMeanFromSnippetCell(mean_block_matrix_M1_cb);
    all_mean_dircoh_M1_cb(imouse,:) = mean(dircoh_M1_cb,"omitnan");
    all_mean_dircoh_cb_M1(imouse,:) = mean(dircoh_cb_M1,"omitnan");
    all_mean_snippets_wcoh{imouse} = GetMeanFromSnippetCell(mouse_mean_snippet_wcoh);
    xvector_all(imouse,:) = xvector;
    
    keep_all_mean_amount_of_spindles(imouse) = mean(amount_of_spindles);
    keep_all_mean_amount_of_cbspindles(imouse) = mean(amount_of_cbspindles);
    
    keep_all_amount_of_spindles = [keep_all_amount_of_spindles, amount_of_spindles];
    keep_all_amount_of_cbspindles = [keep_all_amount_of_cbspindles, amount_of_cbspindles];
    
    keep_all_mean_cb_spindle_freq(imouse) = mean(mouse_cb_spindle_freq,'omitnan');
    keep_all_mean_spindle_freq(imouse) = mean(mouse_spindle_freq,'omitnan');

    keep_all_mean_cb_spindle_dur(imouse) = mean(mouse_cb_spindle_dur,'omitnan');
    keep_all_mean_spindle_dur(imouse) = mean(mouse_spindle_dur,'omitnan');

    keep_all_mean_fraction_low_freq_spindles(imouse) = mean(mouse_fraction_low_freq_spindles,'omitnan');
    keep_all_mean_fraction_low_freq_cbspindles(imouse) = mean(mouse_fraction_low_freq_cbspindles,'omitnan');

    meanTwitchFreqRem(imouse) = mean(twitchFreqRem,'omitnan');
    meanTwitchFreqNrem2(imouse) = mean(twitchFreqNrem2,'omitnan');
    meanTwitchFreqNrem3(imouse) = mean(twitchFreqNrem3,'omitnan');
    
    mean_m_ampl_eeg(imouse,:) = mean(m_ampl_eeg,'omitnan');
    mean_m_ampl_cb(imouse,:) = mean(m_ampl_cb,'omitnan');
    mean_m_ampl_hip(imouse,:) = mean(m_ampl_hip,'omitnan');

    mean_s_ampl_eeg(imouse,:) = mean(s_ampl_eeg,'omitnan');
    mean_s_ampl_cb(imouse,:) = mean(s_ampl_cb,'omitnan');
    mean_s_ampl_hip(imouse,:) = mean(s_ampl_hip,'omitnan');
    
    meanSpindleAmpl(imouse) = mean(mouse_spindleAmpl,'omitnan');
    meanSpindleFreq(imouse) = mean(mouse_spindleFreq,'omitnan');
    meanSpindleDur(imouse) = mean(mouse_spindleDur,'omitnan');
    
    meanSpindleCbAmpl(imouse) = mean(mouse_spindleCbAmpl,'omitnan');
    meanSpindleCbFreq(imouse) = mean(mouse_spindleCbFreq,'omitnan');
    meanSpindleCbDur(imouse) = mean(mouse_spindleCbDur,'omitnan');
    

    mean_mouse_cwt_nrem12_m1(imouse,:) = mean(mean_cwt_nrem12_m1,'omitnan');
    mean_mouse_cwt_nrem3_m1(imouse,:) = mean(mean_cwt_nrem3_m1,'omitnan');
    mean_mouse_cwt_rem_m1(imouse,:) = mean(mean_cwt_rem_m1,'omitnan');
    mean_mouse_cwt_wake_m1(imouse,:) = mean(mean_cwt_wake_m1,'omitnan');
    mean_mouse_cwt_nrem12_cb(imouse,:) = mean(mean_cwt_nrem12_cb,'omitnan');
    mean_mouse_cwt_nrem3_cb(imouse,:) = mean(mean_cwt_nrem3_cb,'omitnan');
    mean_mouse_cwt_rem_cb(imouse,:) = mean(mean_cwt_rem_cb,'omitnan');
    mean_mouse_cwt_wake_cb(imouse,:) = mean(mean_cwt_wake_cb,'omitnan');
    mean_mouse_cwt_nrem12_hip(imouse,:) = mean(mean_cwt_nrem12_hip,'omitnan');
    mean_mouse_cwt_nrem3_hip(imouse,:) = mean(mean_cwt_nrem3_hip,'omitnan');
    mean_mouse_cwt_rem_hip(imouse,:) = mean(mean_cwt_rem_hip,'omitnan');
    mean_mouse_cwt_wake_hip(imouse,:) = mean(mean_cwt_wake_hip,'omitnan');

    mean_mouse_cwt_twitch_emg(imouse,:) = mean(mean_cwt_twitch_emg,'omitnan');
    mean_mouse_cwt_twitch_emg_nrem12(imouse,:) = mean(mean_cwt_twitch_emg_nrem12,'omitnan');
    mean_mouse_cwt_twitch_emg_nrem3(imouse,:) = mean(mean_cwt_twitch_emg_nrem3,'omitnan');
    mean_mouse_cwt_twitch_emg_rem(imouse,:) = mean(mean_cwt_twitch_emg_rem,'omitnan');
    mean_mouse_cwt_twitch_emg_wake(imouse,:) = mean(mean_cwt_twitch_emg_wake,'omitnan');

    mean_mouse_cwt_twitch_eeg(imouse,:) = mean(mean_cwt_twitch_eeg,'omitnan');
    mean_mouse_cwt_twitch_eeg_nrem12(imouse,:) = mean(mean_cwt_twitch_eeg_nrem12,'omitnan');
    mean_mouse_cwt_twitch_eeg_nrem3(imouse,:) = mean(mean_cwt_twitch_eeg_nrem3,'omitnan');
    mean_mouse_cwt_twitch_eeg_rem(imouse,:) = mean(mean_cwt_twitch_eeg_rem,'omitnan');
    mean_mouse_cwt_twitch_eeg_wake(imouse,:) = mean(mean_cwt_twitch_eeg_wake,'omitnan');

    mean_mouse_cwt_twitch_cb(imouse,:) = mean(mean_cwt_twitch_cb,'omitnan');
    mean_mouse_cwt_twitch_cb_nrem12(imouse,:) = mean(mean_cwt_twitch_cb_nrem12,'omitnan');
    mean_mouse_cwt_twitch_cb_nrem3(imouse,:) = mean(mean_cwt_twitch_cb_nrem3,'omitnan');
    mean_mouse_cwt_twitch_cb_rem(imouse,:) = mean(mean_cwt_twitch_cb_rem,'omitnan');
    mean_mouse_cwt_twitch_cb_wake(imouse,:) = mean(mean_cwt_twitch_cb_wake,'omitnan');

    mean_mouse_cwt_twitch_hip(imouse,:) = mean(mean_cwt_twitch_hip,'omitnan');
    mean_mouse_cwt_twitch_hip_nrem12(imouse,:) = mean(mean_cwt_twitch_hip_nrem12,'omitnan');
    mean_mouse_cwt_twitch_hip_nrem3(imouse,:) = mean(mean_cwt_twitch_hip_nrem3,'omitnan');
    mean_mouse_cwt_twitch_hip_rem(imouse,:) = mean(mean_cwt_twitch_hip_rem,'omitnan');
    mean_mouse_cwt_twitch_hip_wake(imouse,:) = mean(mean_cwt_twitch_hip_wake,'omitnan');
 
end
data = data_all;
clear data_all;

keep_all_mean_amount_of_spindles(keep_all_mean_amount_of_spindles==0) = nan;
keep_all_mean_amount_of_cbspindles(keep_all_mean_amount_of_cbspindles==0) = nan;
% keep_all_mean_amount_of_spindles(Mouse_nrs==6) = nan;
% keep_all_mean_amount_of_spindles(Mouse_nrs==8) = nan;
% keep_all_mean_amount_of_cbspindles(Mouse_nrs==6) = nan;
% keep_all_mean_amount_of_cbspindles(Mouse_nrs==8) = nan;

figure
plotWithCorrelation(keep_all_mean_amount_of_spindles,keep_all_mean_amount_of_cbspindles)

figure
plotWithCorrelation(keep_all_amount_of_spindles,keep_all_amount_of_cbspindles)

%
figure(imouse+1)
plotmeanandsem(mean_psth_line_spindle_m1_cb,xvector,rand_color(2,:));

figure(imouse+100)
plotmeanandsem(mean_psth_line_spindle_m1_hip,xvector,rand_color(2,:));

figure(imouse+101)
plotmeanandsem(mean_psth_line_spindle_cb_hip,xvector,rand_color(2,:));

% figure(imouse+2)
% subplot(2,1,1)
% plotmedianandsem(mean_cc_mouse_M1_spindle,lags);
% 
% subplot(2,1,2)
% plotmedianandsem(mean_cc_mouse_cb_spindle,lags);

figure(imouse+3)
plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');
xlim([0 30])
% filePath = ['\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Directed coherence twitch\Dircoh_around_m1_spindle_for_7_mice'];
% MakeSuitableForIllustratorAndSaveFigure(filePath)


% figure
% plotmeanandstd(mean_dircoh_M1_cb_M1_spindle,freqvec,1,'b','M1 --> Cb');
% plotmeanandstd(mean_dircoh_cb_M1_M1_spindle,freqvec,1,'r','Cb --> M1');
% xlim([0 30])
% [signigicant_points, p_values] = findSigDatapoints(mean_mouse_mean_dircoh_M1_cb_M1_spindle,mean_mouse_mean_dircoh_cb_M1_M1_spindle);
% % filePath = ['\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Directed coherence twitch\Dircoh_around_m1_spindle_for_mouse_nr_',num2str(imouse)];
% % MakeSuitableForIllustratorAndSaveFigure(filePath)

%% Plot twitch frequencies per sleep state
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;

colorcodesTwitch(1,:) = color_rem;
% colorcodesTwitch(2,:) = [11 114 185]./255;
colorcodesTwitch(2,:) = color_nrem2;
colorcodesTwitch(3,:) = color_nrem3;

meanTwitchFreqNrem2(meanTwitchFreqNrem2 == 0) = nan;
meanTwitchFreqRem(meanTwitchFreqRem == 0) = nan;

saveFig = 0;


matrixToPlot(1,:) = meanTwitchFreqNrem2;
matrixToPlot(3,:) = meanTwitchFreqNrem3;
matrixToPlot(2,:) = meanTwitchFreqRem;
matrixToPlot(matrixToPlot==0) = nan;
figure(1)
bar_iqr_sb(matrixToPlot',colorcodesTwitch)

figure(2)
boxplot_sb(matrixToPlot,colorcodesTwitch)

% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_freq_per_sleep_State';
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Twitch_freq_per_state';
figure(1)
figName = 'bar_iqr_twitch_freq';
if saveFig ==1
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))
end

figure(2) 
figName = 'boxplot_paired';
if saveFig ==1
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))
end
% [h,p]= ttest(meanTwitchFreqNrem2,meanTwitchFreqRem)

toggleSessionLog(folderPath, true,1);
fprintf('%s\n',['Mean freq REM twitch <', num2str(mean(meanTwitchFreqRem,'omitnan')),'> and std <',num2str(std(meanTwitchFreqRem,'omitnan')),'> and sem <',num2str(std(meanTwitchFreqRem,'omitnan')./(sqrt(length(meanTwitchFreqRem)))),'>'])
fprintf('%s\n',['Mean freq NREM2 twitch <', num2str(mean(meanTwitchFreqNrem2,'omitnan')),'> and std <',num2str(std(meanTwitchFreqNrem2,'omitnan')),'> and sem <',num2str(std(meanTwitchFreqNrem2,'omitnan')./(sqrt(length(meanTwitchFreqNrem2)))),'>'])
fprintf('%s\n',['Mean freq NREM3 twitch <', num2str(mean(meanTwitchFreqNrem3,'omitnan')),'> and std <',num2str(std(meanTwitchFreqNrem3,'omitnan')),'> and sem <',num2str(std(meanTwitchFreqNrem3,'omitnan')./(sqrt(length(meanTwitchFreqNrem3)))),'>'])
toggleSessionLog(folderPath, false,1);


%% plot amplitudes per sleep state. REM - NREM2 - NREM3 - Wake
mean_m_ampl_eeg(mean_m_ampl_eeg==0)= nan;
mean_m_ampl_cb(mean_m_ampl_cb==0)= nan;
mean_m_ampl_hip(mean_m_ampl_hip==0)= nan;

figure
boxplot_sb(mean_m_ampl_cb')

%% Save fig for dircoh and wcoh 
% figure, 
% plot(normalize(mean_mouse_mean_dircoh_M1_cb_M1_spindle,2)','b')
% hold on
% plot(normalize(mean_mouse_mean_dircoh_cb_M1_M1_spindle,2)','r')
saveFig = 0;
close all
figure
plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');
xlim([0 30])
if saveFig == 1
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Coh_around_REM_twitch\Dircoh_around_twitch';
MakeSuitableForIllustratorAndSaveFigure(figPath);
end

% figure(imouse+4)
% hold off
% plotmeanandsem(all_mean_dircoh_M1_cb,freqvec2,'b','M1 --> Cb');
% plotmeanandsem(all_mean_dircoh_cb_M1,freqvec2,'r','Cb --> M1');
% 
% xlim([0 50])
% plot(freqvec2,all_mean_dircoh_cb_M1,'Color',[.3 .3 .3])
% plot(freqvec2,all_mean_dircoh_M1_cb,'Color',[.7 .7 .7])
toc
% close all
mean_of_all_mean_snippets_wcoh = GetMeanFromSnippetCell(all_mean_snippets_wcoh);
figure, imagesc(mean_of_all_mean_snippets_wcoh)
clim([.4 .5])
if saveFig == 1
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Coh_around_REM_twitch\Imagesc_Wcoh_around_twitch';
MakeSuitableForIllustratorAndSaveFigure(figPath);
end
% clim([0.2 0.41])
% figPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\240318 Labtalk 2\Coherence_spindle\Mean_wcoherence_around_spindle';
% figPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\240318 Labtalk 2\Coherence_spindle\Mean_wcoherence_around_spindle_randomized_spindle_times';
% MakeSuitableForIllustratorAndSaveFigure(figPath)

figure
plotmeanandsem(mean_mouse_mean_dircoh_diff_spindle,freqvec)
xlim([0 30])
ylim([-.1 .1])
if saveFig == 1
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Coh_around_REM_twitch\Dircoh_diff_around_twitch';
MakeSuitableForIllustratorAndSaveFigure(figPath);
end


%% plot all psth figures
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_2500';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_n_sec_2';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_to_overwrite';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Quantify_ripples\PSTH_Ripples';
save_fig = 0;

close all
mean_psth_line_spindle_cb_ripple_cb(2,:) = nan;
mean_psth_line_spindle_cb_ripple_cb(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_cb_ripple_cb','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_cb_ripple_cb,xvector,rand_color(2,:));
title('spindle cb ripple cb')
ylim([0 1])
figName = 'Spindle_cb_ripple_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_spindle_cb_ripple_hip(2,:) = nan;
mean_psth_line_spindle_cb_ripple_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_cb_ripple_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_cb_ripple_hip,xvector,rand_color(2,:));
title('spindle cb ripple hip')
figName = 'Spindle_cb_ripple_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_spindle_m1_cb(2,:) = nan;
mean_psth_line_spindle_m1_cb(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_m1_cb','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_m1_cb,xvector,rand_color(5,:));
title('spindle m1 spindle cb')
figName = 'Spindle_m1_spindle_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


mean_psth_line_spindle_m1_ripple_hip(2,:) = nan;
mean_psth_line_spindle_m1_ripple_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_m1_ripple_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_m1_ripple_hip,xvector,rand_color(2,:));
title('spindle m1 ripple hip')
figName = 'Spindle_m1_ripple_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


mean_psth_line_spindle_m1_ripple_m1(2,:) = nan;
mean_psth_line_spindle_m1_ripple_m1(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_m1_ripple_m1','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_m1_ripple_m1,xvector,rand_color(2,:));
title('spindle m1 ripple m1')
figName = 'Spindle_m1_ripple_m1';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


mean_psth_line_twitch_ripple_cb(2,:) = nan;
mean_psth_line_twitch_ripple_cb(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_ripple_cb','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_ripple_cb,xvector,rand_color(2,:));
title('twitch ripple cb')
figName = 'twitch_ripple_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


mean_psth_line_twitch_ripple_hip(2,:) = nan;
mean_psth_line_twitch_ripple_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_ripple_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_ripple_hip,xvector,rand_color(2,:));
title('twitch ripple hip')
figName = 'twitch_ripple_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_twitch_ripple_m1(2,:) = nan;
mean_psth_line_twitch_ripple_m1(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_ripple_m1','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_ripple_m1,xvector,rand_color(2,:));
title('twitch ripple m1')
figName = 'twitch_ripple_m1';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_twitch_spindle_m1(2,:) = nan;
mean_psth_line_twitch_spindle_m1(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_spindle_m1','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_spindle_m1,xvector,rand_color(2,:));
title('twitch spindle m1')
figName = 'twitch_spindle_m1';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_twitch_spindle_cb(2,:) = nan;
mean_psth_line_twitch_spindle_cb(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_spindle_cb','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_spindle_cb,xvector,rand_color(4,:));
title('twitch spindle cb')
figName = 'twitch_spindle_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


mean_psth_line_ripple_m1_ripple_cb(2,:) = nan;
mean_psth_line_ripple_m1_ripple_cb(4,:) = nan;
figure
% plot(xvector,mean_psth_line_ripple_m1_ripple_cb','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_ripple_m1_ripple_cb,xvector,rand_color(2,:));
title('ripple m1 ripple cb')
figName = 'ripple_m1_ripple_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)


psth_line_spindle_m1_only_spindle_cb(2,:) = nan;
psth_line_spindle_m1_only_spindle_cb(4,:) = nan;
figure
% plot(xvector,psth_line_spindle_m1_only_spindle_cb','Color',[.6 .6 .6])
plotmeanandsem(psth_line_spindle_m1_only_spindle_cb,xvector,rand_color(2,:));
title('test spindle m1 only spindle cb')
figName = 'test_spindle_m1_only_spindle_cb';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_twitch_spindle_hip(2,:) = nan;
mean_psth_line_twitch_spindle_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_twitch_spindle_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_twitch_spindle_hip,xvector,rand_color(2,:));
title('twitch spindle hip')
figName = 'twitch_spindle_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_spindle_cb_hip(2,:) = nan;
mean_psth_line_spindle_cb_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_cb_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_cb_hip,xvector,rand_color(2,:));
title('spindle cb spindle hip')
figName = 'spindle_cb_spindle_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_ripple_cb_ripple_hip(2,:) = nan;
mean_psth_line_ripple_cb_ripple_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_ripple_cb_ripple_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_ripple_cb_ripple_hip,xvector,rand_color(2,:));
title('ripple cb ripple hip')
figName = 'ripple_cb_ripple_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_ripple_m1_ripple_hip(2,:) = nan;
mean_psth_line_ripple_m1_ripple_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_ripple_m1_ripple_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_ripple_m1_ripple_hip,xvector,rand_color(2,:));
title('ripple m1 ripple hip')
figName = 'ripple_m1_ripple_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

mean_psth_line_spindle_m1_hip(2,:) = nan;
mean_psth_line_spindle_m1_hip(4,:) = nan;
figure
% plot(xvector,mean_psth_line_spindle_m1_hip','Color',[.6 .6 .6])
plotmeanandsem(mean_psth_line_spindle_m1_hip,xvector,rand_color(2,:));
title('spindle m1 spindle hip')
figName = 'spindle_m1_spindle_hip';
MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName),save_fig)

% mean_psth_line_ripple_emg_ripple_cb(2,:) = nan;
% mean_psth_line_ripple_emg_ripple_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_emg_ripple_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_emg_ripple_cb,xvector,rand_color(2,:));
% title('ripple emg ripple cb')
% figName = 'ripple_emg_ripple_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_ripple_emg_ripple_m1(2,:) = nan;
% mean_psth_line_ripple_emg_ripple_m1(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_emg_ripple_m1','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_emg_ripple_m1,xvector,rand_color(2,:));
% title('ripple emg ripple m1')
% figName = 'ripple_emg_ripple_m1';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_ripple_emg_ripple_hip(2,:) = nan;
% mean_psth_line_ripple_emg_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_emg_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_emg_ripple_hip,xvector,rand_color(2,:));
% title('ripple emg ripple hip')
% figName = 'ripple_emg_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))

%% show point plot to check significance of dircoh in spindle freq band
mean_mouse_mean_dircoh_M1_cb_M1_spindle(2,:) = nan;
mean_mouse_mean_dircoh_M1_cb_M1_spindle(4,:) = nan;
mean_mouse_mean_dircoh_M1_cb_M1_spindle(5,:) = nan;
mean_mouse_mean_dircoh_cb_M1_M1_spindle(2,:) = nan;
mean_mouse_mean_dircoh_cb_M1_M1_spindle(4,:) = nan;
mean_mouse_mean_dircoh_cb_M1_M1_spindle(5,:) = nan;

figure
plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');

idx_spindle = find(freqvec<16);
idx_spindle2 = find(freqvec(idx_spindle)>9);
m1_cb_spindle = max(mean_mouse_mean_dircoh_M1_cb_M1_spindle(:,idx_spindle2),[],2);
cb_m1_spindle = max(mean_mouse_mean_dircoh_cb_M1_M1_spindle(:,idx_spindle2),[],2);
aaa(1,:) = m1_cb_spindle;
aaa(2,:) = cb_m1_spindle;
colorcodes_pointplot(1,:) = [0 0 1];
colorcodes_pointplot(2,:) = [1 0 0];

pointplot_sb(aaa,colorcodes_pointplot)
ylim([0 0.35])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Dircoh_spindle_freq_pointplot_random';
% MakeSuitableForPptAndSaveFigure(figPath);

idx_spindle = find(freqvec<4);
idx_spindle2 = find(freqvec(idx_spindle)>1);
m1_cb_spindle = max(mean_mouse_mean_dircoh_M1_cb_M1_spindle(:,idx_spindle2),[],2);
cb_m1_spindle = max(mean_mouse_mean_dircoh_cb_M1_M1_spindle(:,idx_spindle2),[],2);
aaa(1,:) = m1_cb_spindle;
aaa(2,:) = cb_m1_spindle;
colorcodes_pointplot(1,:) = [0 0 1];
colorcodes_pointplot(2,:) = [1 0 0];
 
pointplot_sb(aaa,colorcodes_pointplot)
ylim([0 0.4])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Dircoh_slow_freq_pointplot_random';
% MakeSuitableForPptAndSaveFigure(figPath);

%% figure with freq and duration 
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Spindle dur freq and fraction';

close all
colorcodes(2,:) = [0.224040030824219,0.667832727013717,0.844392156527205];
colorcodes(1,:) = rand_color(2,:);
save_fig = 1;

matrix(1,:) = keep_all_mean_spindle_freq;
matrix(2,:) = keep_all_mean_cb_spindle_freq;
matrix(matrix ==0) = nan;

figure(1)
boxplot_sb(matrix,colorcodes)
[h,p]= ttest(matrix(1,:),matrix(2,:));
% text(1.5,12,['p = ', num2str(p)],'HorizontalAlignment','center')
text(1.5,12,['mean mc = ', num2str(mean(matrix(1,:),'omitnan')),' - sem mc = ', num2str(std(matrix(1,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')
text(1.5,11,['mean cb = ', num2str(mean(matrix(2,:),'omitnan')),' - sem mc = ', num2str(std(matrix(2,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')

figName = 'SpindleFreqM1AndCer';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath,save_fig)

matrix(1,:) = keep_all_mean_spindle_dur/fs;
matrix(2,:) = keep_all_mean_cb_spindle_dur/fs;
matrix(matrix ==0) = nan;

figure(2)
boxplot_sb(matrix,colorcodes)

[h,p]= ttest(matrix(1,:),matrix(2,:));
% text(1.5,.85,['p = ', num2str(p)],'HorizontalAlignment','center')
text(1.5,.85,['mean mc = ', num2str(mean(matrix(1,:),'omitnan')),' - sem mc = ', num2str(std(matrix(1,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')
text(1.5,.8,['mean cb = ', num2str(mean(matrix(2,:),'omitnan')),' - sem mc = ', num2str(std(matrix(2,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')
figName = 'SpindleDurM1AndCer';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath,save_fig)

matrix(1,:) = keep_all_mean_fraction_low_freq_spindles;
matrix(2,:) = keep_all_mean_fraction_low_freq_cbspindles;
matrix(matrix ==0) = nan;

figure(3)
boxplot_sb(matrix,colorcodes)

[h,p]= ttest(matrix(1,:),matrix(2,:));
% text(1.5,.88,['p = ', num2str(p)],'HorizontalAlignment','center')
text(1.5,.88,['mean mc = ', num2str(mean(matrix(1,:),'omitnan')),' - sem mc = ', num2str(std(matrix(1,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')
text(1.5,.8,['mean cb = ', num2str(mean(matrix(2,:),'omitnan')),' - sem mc = ', num2str(std(matrix(2,:),'omitnan')./sqrt(7))],'HorizontalAlignment','center')
figName = 'SpindleFractionLowFreqM1AndCer';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath,save_fig)

% use as template when p value should be included in figure
% [h,p]= ttest(input_matrix(1,:),input_matrix(2,:));
% text(1.5,15,['p = ', num2str(p)],'HorizontalAlignment','center')
% ylim([8 16])
%% plot psth for single mouse
figure
plotmeanandstd(psth_line_spindle_m1_cb,xvector,1,rand_color(2,:));

for i=1:size(psth_line_spindle_m1_cb,1)
    plot(xvector,psth_line_spindle_m1_cb(i,:),'k')
end
ylim([0 1])
%% Save figures
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_m1_spindles_around_twitches';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_cb_spindles_around_m1_spindles';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_cb_spindles_around_twitches';

% for i=Mouse_nrs
%     figure(i)
%     figPath = fullfile(folderPath,['Mouse_nr_',num2str(i)]);
%     MakeSuitableForIllustratorAndSaveFigure(figPath)
% end

figure(i+1)
figPath = fullfile(folderPath,'PSTH_plot_mean_of_all_with_sem');
MakeSuitableForIllustratorAndSaveFigure(figPath)

%% general figures
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures';

figure(i+2)
figPath = fullfile(folderPath,'Mean_cross_correlation_around_M1_and_cb_spindle');
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(i+3)
figPath = fullfile(folderPath,'Directed_coherence_between_M1_and_cb_over_signal_around_spindles');
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(i+4)
legend off
figPath = fullfile(folderPath,'Directed_coherence_between_M1_and_cb_over_complete_signal');
MakeSuitableForIllustratorAndSaveFigure(figPath)



%% Test directionality xcorr

n = 0:15;
x = 0.84.^n;
y = circshift(x,5);
[c,lags] = xcorr(x,y);
figure
subplot(2,1,1)
plot(x,'DisplayName','x')
hold on
plot(y,'DisplayName','y')

subplot(2,1,2)
stem(lags,c)

%% save spectrogram per sleep state for m1, cb, and hip
clc
mousenrs = [data.Mouse];
saveFig = 0;

colorcode_rem = [104 70 119]./255;
colorcode_wake = [236 30 36]./255;
colorcode_nrem12 = [35 35 67]./255;
colorcode_nrem3 = [116 40 41]./255;

colorcode_m1 = [235 176 32]./255;
colorcode_cb = [55 169 213]./255;
colorcode_hip = [20 177 75]./255;

folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Mean_spectrogram_per_sleep_state';

% mean_mouse_cwt_nrem12_m1_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem12_m1);
% mean_mouse_cwt_nrem3_m1_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem3_m1);
% mean_mouse_cwt_rem_m1_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_rem_m1);
% mean_mouse_cwt_wake_m1_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_wake_m1);
% mean_mouse_cwt_nrem12_cb_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem12_cb);
% mean_mouse_cwt_nrem3_cb_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem3_cb);
% mean_mouse_cwt_rem_cb_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_rem_cb);
% mean_mouse_cwt_wake_cb_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_wake_cb);
% mean_mouse_cwt_nrem12_hip_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem12_hip);
% mean_mouse_cwt_nrem3_hip_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_nrem3_hip);
% mean_mouse_cwt_rem_hip_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_rem_hip);
% mean_mouse_cwt_wake_hip_per_mouse =getMeanPerMouse(mousenrs,mean_mouse_cwt_wake_hip);

figure
plotmeanandsem(mean_mouse_cwt_nrem12_m1,fvector,colorcode_nrem12);
plotmeanandsem(mean_mouse_cwt_nrem3_m1,fvector,colorcode_nrem3);
plotmeanandsem(mean_mouse_cwt_rem_m1,fvector,colorcode_rem);
plotmeanandsem(mean_mouse_cwt_wake_m1,fvector,colorcode_wake);
figName = 'Mean_cwt_M1_all_sleep_states';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

figure
plotmeanandsem(mean_mouse_cwt_nrem12_cb,fvector,colorcode_nrem12);
plotmeanandsem(mean_mouse_cwt_nrem3_cb,fvector,colorcode_nrem3);
plotmeanandsem(mean_mouse_cwt_rem_cb,fvector,colorcode_rem);
plotmeanandsem(mean_mouse_cwt_wake_cb,fvector,colorcode_wake);
figName = 'Mean_cwt_CB_all_sleep_states';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

figure
plotmeanandsem(mean_mouse_cwt_nrem12_hip,fvector,colorcode_nrem12);
plotmeanandsem(mean_mouse_cwt_nrem3_hip,fvector,colorcode_nrem3);
plotmeanandsem(mean_mouse_cwt_rem_hip,fvector,colorcode_rem);
plotmeanandsem(mean_mouse_cwt_wake_hip,fvector,colorcode_wake);
figName = 'Mean_cwt_HIP_all_sleep_states';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

%%
clc
mousenrs = [data.Mouse];
saveFig = 0;

colorcode_rem = [104 70 119]./255;
colorcode_wake = [236 30 36]./255;
colorcode_nrem12 = [35 35 67]./255;
colorcode_nrem3 = [116 40 41]./255;

colorcode_m1 = [235 176 32]./255;
colorcode_cb = [55 169 213]./255;
colorcode_hip = [20 177 75]./255;

folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Mean_spectrogram_around_twitch';
if ~isfolder(folderPath)
    mkdir(folderPath)
end

figure
% plotmeanandsem(mean_mouse_cwt_twitch_emg,fvector2,[.5 .5 .5])
plotmeanandsem(mean_mouse_cwt_twitch_emg_nrem12,fvector2,colorcode_nrem12,'NREM12')
plotmeanandsem(mean_mouse_cwt_twitch_emg_nrem3,fvector2,colorcode_nrem3,'NREM3')
plotmeanandsem(mean_mouse_cwt_twitch_emg_rem,fvector2,colorcode_rem,'REM')
% plotmeanandsem(mean_mouse_cwt_twitch_emg_wake,fvector2,colorcode_wake,'Wake')
figName = 'Mean_emg_cwt_around_twitch';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

figure
% plotmeanandsem(mean_mouse_cwt_twitch_eeg,fvector,[.5 .5 .5])
plotmeanandsem(mean_mouse_cwt_twitch_eeg_nrem12,fvector,colorcode_nrem12,'NREM12')
plotmeanandsem(mean_mouse_cwt_twitch_eeg_nrem3,fvector,colorcode_nrem3,'NREM3')
plotmeanandsem(mean_mouse_cwt_twitch_eeg_rem,fvector,colorcode_rem,'REM')
% plotmeanandsem(mean_mouse_cwt_twitch_eeg_wake,fvector,colorcode_wake,'Wake')
figName = 'Mean_eeg_cwt_around_twitch';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

figure
% plotmeanandsem(mean_mouse_cwt_twitch_cb,fvector,[.5 .5 .5])
plotmeanandsem(mean_mouse_cwt_twitch_cb_nrem12,fvector,colorcode_nrem12,'NREM12')
plotmeanandsem(mean_mouse_cwt_twitch_cb_nrem3,fvector,colorcode_nrem3,'NREM3')
plotmeanandsem(mean_mouse_cwt_twitch_cb_rem,fvector,colorcode_rem,'REM')
% plotmeanandsem(mean_mouse_cwt_twitch_cb_wake,fvector,colorcode_wake,'Wake')
figName = 'Mean_cb_cwt_around_twitch';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))

figure
% plotmeanandsem(mean_mouse_cwt_twitch_hip,fvector,[.5 .5 .5])
plotmeanandsem(mean_mouse_cwt_twitch_hip_nrem12,fvector,colorcode_nrem12,'NREM12')
plotmeanandsem(mean_mouse_cwt_twitch_hip_nrem3,fvector,colorcode_nrem3,'NREM3')
plotmeanandsem(mean_mouse_cwt_twitch_hip_rem,fvector,colorcode_rem,'REM')
% plotmeanandsem(mean_mouse_cwt_twitch_hip_wake,fvector,colorcode_wake,'Wake')
figName = 'Mean_hip_cwt_around_twitch';
figPath = fullfile(folderPath,figName);
if saveFig == 1
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end
title(replace(figName,'_',' '))


%% FUNCTIONS

function makebarplot(matrix,sleep_stages,color_matrix)
% matrix(matrix == 0)= nan;
hold off
NEG = median(matrix,'omitnan')-prctile(matrix,25);
POS = prctile(matrix,75)-median(matrix,'omitnan');
for ib = 1:length(sleep_stages)
    h = bar(sleep_stages(ib),median(matrix(:,ib),'omitnan'));
    set(h,"FaceColor",color_matrix(ib,:))
    hold on
    errorbar(ib,median(matrix(:,ib),'omitnan'),NEG(ib),POS(ib),'k.');
end
end



% 
clearvars -except data* keep_all_event_times all_event_times

tic
try
    data_all;
catch
    data_all = data;
end
try
    all_event_times;
catch
    all_event_times = keep_all_event_times;
end

% set up fixed varables
clc
close all
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 5;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
sleep_stages{1} = "NREM1";
sleep_stages{2} = "NREM2";
sleep_stages{3} = "NREM3";
sleep_stages{4} = "REM";
sleep_stages{5} = "Wake";
Mouse_nrs = unique([data_all.Mouse]);
rand_color(1,:) = [0 0.4470 0.7410];
rand_color(2,:) = [0.9290 0.6940 0.1250]; % color M1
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
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205]; % Cb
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
    keep_all_event_times = all_event_times(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct maxLagValue lags NFFT all_mean_dircoh_M1_cb all_mean_dircoh_cb_M1 ...
        keep_all* counter_new all_mean_snippets_wcoh all_event_times%freqvec 
    
    % create variables to increase speed of the code
    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1:length(data)
        try
        keep_all_idx_counter = keep_all_idx_counter+1;
        mouse_counter = mouse_counter +1;
        fs = data(i).fs;
        windowSizeToCheck = 5*fs;
        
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

        emgClean(1:10*fs) = nan;
        eegClean(1:10*fs) = nan;
        cbClean(1:10*fs) = nan;
        fsClean = fs;
        
        % time vector
        tv = createtimevector(eeg,fs);

        % extract spindles and twitches
        SpindleOutput = keep_all_event_times(i).SpindleOutput;
%         SpindleOutput = ExtractSpindleEvents(hipClean,fs);
        SpindleCbOutput = keep_all_event_times(i).SpindleCbOutput;
        SpindleHipOutput = keep_all_event_times(i).SpindleHipOutput;
        %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = keep_all_event_times(i).TwitchOutput;
        RippleOutput = keep_all_event_times(i).RippleOutput;
        RippleCbOutput = keep_all_event_times(i).RippleCbOutput;
        RippleHipOutput = keep_all_event_times(i).RippleHipOutput;

        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;


        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        Spindle_end_times = tv(SpindleOutput.idx_end)';
        SpindleCb_start_times = tv(SpindleCbOutput.idx_start)';
        SpindleCb_end_times = tv(SpindleCbOutput.idx_end)';
        SpindleHip_start_times = tv(SpindleHipOutput.idx_start)';
        Ripple_start_times = tv(RippleOutput.idx_start)';
        RippleCb_start_times = tv(RippleCbOutput.idx_start)';
        RippleHip_start_times = tv(RippleHipOutput.idx_start)';
        
        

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

        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];
        Spindle_end_times(idx_to_del) = [];
        idx_spindle{i}(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleCb_start_times(idx_to_del) = [];
        SpindleCb_end_times(idx_to_del) = [];
        idx_spindlecb{i}(idx_to_del) = [];

                idx_to_del = [find(sleep_stage_spindleship{i}=='Wake'),find(sleep_stage_spindleship{i}=='No score'),find(sleep_stage_spindleship{i}=='Unknown'),find(sleep_stage_spindleship{i}=='Undefined'),find(sleep_stage_spindleship{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleHip_start_times(idx_to_del) = [];
        idx_spindlehip{i}(idx_to_del) = [];

%         idx_to_del = [find(sleep_stage_ripple{i}=='No score'),find(sleep_stage_ripple{i}=='Unknown'),find(sleep_stage_ripple{i}=='Undefined'),find(sleep_stage_ripple{i}=='Movement')];
%         %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
%         Ripple_start_times(idx_to_del) = [];

        % store amount of twitches and spindles
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);
        amount_of_cbspindles(i) = length(SpindleCb_start_times);
        amount_of_ripples(i) = length(Ripple_start_times);


%         keep_all_event_times(keep_all_idx_counter).Twitch_start_times = Twitch_start_times;
%         keep_all_event_times(keep_all_idx_counter).TwitchOutput = TwitchOutput;
%         
%         keep_all_event_times(keep_all_idx_counter).Spindle_start_times = Spindle_start_times;
%         keep_all_event_times(keep_all_idx_counter).SpindleOutput = SpindleOutput;
%         
%         keep_all_event_times(keep_all_idx_counter).SpindleCb_start_times = SpindleCb_start_times;
%         keep_all_event_times(keep_all_idx_counter).SpindleCbOutput = SpindleCbOutput;
% 
%         keep_all_event_times(keep_all_idx_counter).Ripple_start_times = Ripple_start_times;
%         keep_all_event_times(keep_all_idx_counter).RippleOutput = RippleOutput;
% 
%         keep_all_event_times(keep_all_idx_counter).RippleCb_start_times = RippleCb_start_times;
%         keep_all_event_times(keep_all_idx_counter).RippleCbOutput= RippleCbOutput;
%         
%         keep_all_event_times(keep_all_idx_counter).RippleHip_start_times = RippleHip_start_times;
%         keep_all_event_times(keep_all_idx_counter).RippleHipOutput = RippleHipOutput;


        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);
        if length(SpindleCb_start_times) > 10 && length(Spindle_start_times) > 10 && length(Twitch_start_times) > 10 && length(RippleHip_start_times) > 5 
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
                        [psth_line_spindle_m1_offset_ripple_m1(i,:), xvector] = PETH_plot(Spindle_end_times,Ripple_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_ripple_hip(i,:), xvector] = PETH_plot(Spindle_start_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_offset_ripple_hip(i,:), xvector] = PETH_plot(Spindle_end_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_m1_hip(i,:), xvector] = PETH_plot(Spindle_start_times,SpindleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_ripple_cb(i,:), xvector] = PETH_plot(SpindleCb_start_times,RippleCb_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_offset_ripple_cb(i,:), xvector] = PETH_plot(SpindleCb_end_times,RippleCb_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_ripple_hip(i,:), xvector] = PETH_plot(SpindleCb_start_times,RippleHip_start_times,n_sec,0,1);
                        [psth_line_spindle_cb_offset_ripple_hip(i,:), xvector] = PETH_plot(SpindleCb_end_times,RippleHip_start_times,n_sec,0,1);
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
                        [~, xvector] = PETH_plot(RippleCb_start_times,RippleHip_start_times,n_sec,0,1);                
                        
%                         [psth_line_spindle_m1_only_spindle_cb(i,:), xvector] = PETH_plot(Spindle_start_times_M1_only,SpindleCb_start_times,n_sec,0,1);

                        numSeconds = 20;


%                         numRand = 100;
%                         [psth_line_spindle_m1_cb(i,:),~, xvector] = peth_plot_with_randomize(Spindle_start_times,SpindleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_spindle_m1(i,:),~, xvector] = peth_plot_with_randomize(Twitch_start_times,Spindle_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_spindle_cb(i,:),~, xvector] = peth_plot_with_randomize(Twitch_start_times,SpindleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);


%                         numRand = 100;
%                         [psth_line_spindle_m1_cb(i,:), xvector] = peth_plot_with_randomize(Spindle_start_times,SpindleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_m1_ripple_m1(i,:), xvector] = peth_plot_with_randomize(Spindle_start_times,Ripple_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_m1_ripple_hip(i,:), xvector] = peth_plot_with_randomize(Spindle_start_times,RippleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_m1_hip(i,:), xvector] = peth_plot_with_randomize(Spindle_start_times,SpindleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_cb_ripple_cb(i,:), xvector] = peth_plot_with_randomize(SpindleCb_start_times,RippleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_cb_ripple_hip(i,:), xvector] = peth_plot_with_randomize(SpindleCb_start_times,RippleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_spindle_cb_hip(i,:), xvector] = peth_plot_with_randomize(SpindleCb_start_times,SpindleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_ripple_m1(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,Ripple_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_ripple_hip(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,RippleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_ripple_cb(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,RippleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_spindle_m1(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,Spindle_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_spindle_cb(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,SpindleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         [psth_line_twitch_spindle_hip(i,:), xvector] = peth_plot_with_randomize(Twitch_start_times,SpindleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);
%                         
%                         [psth_line_ripple_m1_ripple_cb(i,:), xvector] = peth_plot_with_randomize(Ripple_start_times,RippleCb_start_times,n_sec,0,1,rand_color(1,:),numRand);                
%                         [psth_line_ripple_m1_ripple_hip(i,:), xvector] = peth_plot_with_randomize(Ripple_start_times,RippleHip_start_times,n_sec,0,1,rand_color(1,:),numRand);                
%                         [psth_line_ripple_cb_ripple_hip(i,:), xvector] = peth_plot_with_randomize(RippleCb_start_times,RippleHip_start_times,n_sec,0,1,rand_color(1,:),numRand); 

%             snippet_M1_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,eeg,tv,numSeconds*fs);
%             snippet_cb_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,cb,tv,numSeconds*fs);

%             clear cc lagMaxC
%             for ii=1:length(SpindleCb_start_times)
%                 %                 M1_temp = snippet_M1_around_cb_spindle(ii,:);
%                 %                 cb_temp = snippet_cb_around_cb_spindle(ii,:);
%                 idx = idx_spindlecb{i}{ii};
%                 M1_temp = eeg(idx);
%                 cb_temp = cb(idx);
%                 %                 [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, NFFT,fs);
%                 %                 dircoh_M1_cb_cb_spindle(ii,:) = I12;
%                 %                 dircoh_cb_M1_cb_spindle(ii,:) = I21;
% 
%                 [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
%                 [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
%             end
%             mean_cc_block_cb_spindle(i,:) = mean(abs(cc),'omitnan');
%             mean_block_lagMaxC_cb_spindle(i) = mean(lagMaxC,'omitnan');

            %                    snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(eeg,fs,9,16,5),tv,numSeconds*fs);
            %                    snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(cb,fs,9,16,5),tv,numSeconds*fs);
            tvDownSampled = createtimevector(eegDownSampled,fsDownSampled);

%             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
% %             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Twitch_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Twitch_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Ripple_start_times,eegDownSampled,tvDownSampled,numSeconds*fsDownSampled);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Ripple_start_times,cbDownSampled,tvDownSampled,numSeconds*fsDownSampled);

            clear cc lagMaxC
%             for ii=1:size(snippet_M1_around_M1_spindle,1)
%                                 M1_temp = snippet_M1_around_M1_spindle(ii,:);
%                                 cb_temp = snippet_cb_around_M1_spindle(ii,:);
% 
%                                 [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, NFFT,fsDownSampled);
%                                 dircoh_M1_cb_M1_spindle(ii,:) = I12;
%                                 dircoh_cb_M1_M1_spindle(ii,:) = I21;
% 
%                 [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
%                 [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
%             end
%             mean_cc_block_M1_spindle(i,:) = mean(abs(cc),'omitnan');
%             mean_block_lagMaxC_M1_spindle(i) = mean(lagMaxC,'omitnan');
%                         mean_dircoh_M1_cb_M1_spindle(i,:) = mean(dircoh_M1_cb_M1_spindle,'omitnan');
%                         mean_dircoh_cb_M1_M1_spindle(i,:) = mean(dircoh_cb_M1_M1_spindle,'omitnan');

%             cbClean = fillmissing(cbClean,'constant',0);
%             eegClean = fillmissing(eegClean,'constant',0);
%             resampleFactorClean = 10;
%             cbDownSampled = resample(cb,1,resampleFactorClean);
%             eegDownSampled = resample(eeg,1,resampleFactorClean);
%             fsClean = fs/resampleFactorClean;

%             [wcoh_data,cws_data,fwc] = wcoherence_staf(eegDownSampled,cbDownSampled,fsClean,[0 30],0.1);
%             snippets_wcoh = ExtractSnippetAroundEvent(Spindle_start_times./resampleFactorClean,wcoh_data,tv,4*fsClean);  
    	    
%             [I12,I21,coh,ph12,ph21,phcoh,freqvec2] = dircoh(eegDownSampled, cbDownSampled, 256,fsClean);
%             dircoh_M1_cb(i,:) = I12;
%             dircoh_cb_M1(i,:) = I21;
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
            psth_line_spindle_m1_offset_ripple_m1(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_m1_offset_ripple_hip(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_cb_offset_ripple_cb(i,:)=nan(1,keep_all_nan_size);
            psth_line_spindle_cb_offset_ripple_hip(i,:)=nan(1,keep_all_nan_size);


%             mean_cc_block_cb_spindle(i,:) = nan(1,1001);
%             mean_block_lagMaxC_cb_spindle(i) = nan;
%             mean_cc_block_M1_spindle(i,:) = nan(1,1001);
%             mean_block_lagMaxC_M1_spindle(i) = nan;
% 
%                         mean_dircoh_M1_cb_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
%                         mean_dircoh_cb_M1_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
% 
%             dircoh_M1_cb(i,:) = nan(1,129);
%             dircoh_cb_M1(i,:) = nan(1,129);
            
%             snippets_wcoh{1} = nan(301,308);
%             snippets_wcoh{2} = nan(301,308);
%             snippets_wcoh{3} = nan(301,308);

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
        

%         mouse_mean_snippet_wcoh{i} = GetMeanFromSnippetCell(snippets_wcoh);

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

        mean_psth_line_spindle_m1_offset_ripple_m1(imouse,:) = mean(psth_line_spindle_m1_offset_ripple_m1,'omitnan');
        mean_psth_line_spindle_m1_offset_ripple_hip(imouse,:) = mean(psth_line_spindle_m1_offset_ripple_hip,'omitnan');
        mean_psth_line_spindle_cb_offset_ripple_cb(imouse,:) = mean(psth_line_spindle_cb_offset_ripple_cb,'omitnan');
        mean_psth_line_spindle_cb_offset_ripple_hip(imouse,:) = mean(psth_line_spindle_cb_offset_ripple_hip,'omitnan');


%     
%     mean_cc_mouse_M1_spindle(imouse,:) = mean(mean_cc_block_M1_spindle,'omitnan');
%     mean_cc_mouse_cb_spindle(imouse,:) = mean(mean_cc_block_cb_spindle,'omitnan');
%     mean_mouse_lagMaxC_M1_spindle(imouse) = mean(mean_block_lagMaxC_M1_spindle,'omitnan');
%     mean_mouse_lagMaxC_cb_spindle(imouse) = mean(mean_block_lagMaxC_cb_spindle,'omitnan');
%         mean_mouse_mean_dircoh_M1_cb_M1_spindle(imouse,:) = mean(mean_dircoh_M1_cb_M1_spindle,'omitnan');
%         mean_mouse_mean_dircoh_cb_M1_M1_spindle(imouse,:) = mean(mean_dircoh_cb_M1_M1_spindle,'omitnan');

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
%     all_mean_dircoh_M1_cb(imouse,:) = mean(dircoh_M1_cb,"omitnan");
%     all_mean_dircoh_cb_M1(imouse,:) = mean(dircoh_cb_M1,"omitnan");
%     all_mean_snippets_wcoh{imouse} = GetMeanFromSnippetCell(mouse_mean_snippet_wcoh);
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

    clear mean_block_lagMaxC_M1_spindle mean_block_lagMaxC_cb_spindle ...
        mean_cc_block_cb_spindle mean_cc_block_M1_spindle mean_dircoh_* ...
        dircoh*

end
data = data_all;
keep_all_event_times = all_event_times;
clear data_all all_event_times;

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

% figure(imouse+2)
% subplot(2,1,1)
% plotmedianandsem(mean_cc_mouse_M1_spindle,lags);
% 
% subplot(2,1,2)
% plotmedianandsem(mean_cc_mouse_cb_spindle,lags);

% figure(imouse+3)
% plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
% plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');
% [signigicant_points, p_values] = findSigDatapoints(mean_mouse_mean_dircoh_M1_cb_M1_spindle,mean_mouse_mean_dircoh_cb_M1_M1_spindle);

% filePath = ['\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Directed coherence twitch\Dircoh_around_m1_spindle_for_all_mice'];
% MakeSuitableForIllustratorAndSaveFigure(filePath)

% figure, 
% plot(mean_mouse_mean_dircoh_M1_cb_M1_spindle','b')
% hold on
% plot(mean_mouse_mean_dircoh_cb_M1_M1_spindle','r')

% figure
% plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
% plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');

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
% mean_of_all_mean_snippets_wcoh = GetMeanFromSnippetCell(all_mean_snippets_wcoh);
% figure, imagesc(mean_of_all_mean_snippets_wcoh)
% clim([0.3 0.55])

%% plot all psth figures
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_2500';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_n_sec_2';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_n_sec_20';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_to_overwrite';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\All_PSTH_combinations_n_sec_20_vs_random';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Quantify_ripples\PSTH_Ripples';

matrix = mean_psth_line_spindle_m1_ripple_hip;
% idx_baseline = 50:250;
% idx_peak = 250:350;
idx_baseline = 25:125;
idx_peak = 140:160;
ylimMax = 5;

colorcode_modulation = [0 153 184]./255;
colorcode_baseline = [213 181 255]./255;
colorcode_cb = twitch_color;
colorcode_m1 = rand_color(2,:);

% close all
% mean_psth_line_spindle_cb_ripple_cb(2,:) = nan;
% mean_psth_line_spindle_cb_ripple_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_cb_ripple_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_cb_ripple_cb,xvector,twitch_color);
% title('spindle cb ripple cb')
% % ylim([0 ylimMax])
% figName = 'Spindle_cb_ripple_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_cb_ripple_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'Spindle_cb_ripple_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_cb_ripple_hip(2,:) = nan;
% mean_psth_line_spindle_cb_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_cb_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_cb_ripple_hip,xvector,rand_color(2,:));
% % ylim([0 ylimMax])
% title('spindle cb ripple hip')
% figName = 'Spindle_cb_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_cb_ripple_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% % ylim([0 ylimMax])
% figName = 'Spindle_cb_ripple_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_m1_cb(2,:) = nan;
% mean_psth_line_spindle_m1_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_m1_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_m1_cb,xvector,rand_color(5,:));
% % ylim([0 ylimMax])
% title('spindle m1 spindle cb')
% figName = 'Spindle_m1_spindle_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_m1_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% % ylim([0 ylimMax])
% figName = 'Spindle_m1_spindle_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_m1_ripple_hip(2,:) = nan;
% mean_psth_line_spindle_m1_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_m1_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_m1_ripple_hip,xvector,rand_color(2,:));
% title('spindle m1 ripple hip')
% figName = 'Spindle_m1_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_m1_ripple_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% % ylim([0 ylimMax])
% figName = 'Spindle_m1_ripple_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_m1_ripple_m1(2,:) = nan;
% mean_psth_line_spindle_m1_ripple_m1(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_m1_ripple_m1','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_m1_ripple_m1,xvector,rand_color(2,:));
% title('spindle m1 ripple m1')
% figName = 'Spindle_m1_ripple_m1';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_m1_ripple_m1,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'Spindle_m1_ripple_m1_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_twitch_ripple_cb(2,:) = nan;
% mean_psth_line_twitch_ripple_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_twitch_ripple_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_twitch_ripple_cb,xvector,twitch_color);
% title('twitch ripple cb')
% figName = 'twitch_ripple_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_twitch_ripple_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'twitch_ripple_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_twitch_ripple_hip(2,:) = nan;
% mean_psth_line_twitch_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_twitch_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_twitch_ripple_hip,xvector,rand_color(2,:));
% title('twitch ripple hip')
% figName = 'twitch_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_twitch_ripple_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'twitch_ripple_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_twitch_ripple_m1(2,:) = nan;
% mean_psth_line_twitch_ripple_m1(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_twitch_ripple_m1','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_twitch_ripple_m1,xvector,rand_color(2,:));
% title('twitch ripple m1')
% figName = 'twitch_ripple_m1';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_twitch_ripple_m1,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'twitch_ripple_m1_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_twitch_spindle_m1(2,:) = nan;
% mean_psth_line_twitch_spindle_m1(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_twitch_spindle_m1','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_twitch_spindle_m1,xvector,rand_color(2,:));
% title('twitch spindle m1')
% figName = 'twitch_spindle_m1';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_twitch_spindle_m1,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'twitch_spindle_m1_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_twitch_spindle_cb(2,:) = nan;
% mean_psth_line_twitch_spindle_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_twitch_spindle_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_twitch_spindle_cb,xvector,rand_color(4,:));
% title('twitch spindle cb')
% figName = 'twitch_spindle_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_twitch_spindle_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'twitch_spindle_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_ripple_m1_ripple_cb(2,:) = nan;
% mean_psth_line_ripple_m1_ripple_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_m1_ripple_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_m1_ripple_cb,xvector,rand_color(2,:));
% title('ripple m1 ripple cb')
% figName = 'ripple_m1_ripple_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_ripple_m1_ripple_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'ripple_m1_ripple_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_ripple_m1_ripple_hip(2,:) = nan;
% mean_psth_line_ripple_m1_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_m1_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_m1_ripple_hip,xvector,rand_color(2,:));
% title('ripple m1 ripple hip')
% figName = 'ripple_m1_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_ripple_m1_ripple_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'ripple_m1_ripple_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_ripple_cb_ripple_hip(2,:) = nan;
% mean_psth_line_ripple_cb_ripple_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_ripple_cb_ripple_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_ripple_cb_ripple_hip,xvector,rand_color(2,:));
% title('ripple cb ripple hip')
% figName = 'ripple_cb_ripple_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_ripple_cb_ripple_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'ripple_cb_ripple_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_m1_hip(2,:) = nan;
% mean_psth_line_spindle_m1_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_m1_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_m1_hip,xvector,rand_color(2,:));
% title('spindle m1 spindle hip')
% figName = 'spindle_m1_spindle_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_m1_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'spindle_m1_spindle_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_cb_hip(2,:) = nan;
% mean_psth_line_spindle_cb_hip(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_cb_hip','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_cb_hip,xvector,rand_color(2,:));
% title('spindle cb spindle hip')
% figName = 'spindle_cb_spindle_hip';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_cb_hip,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'spindle_cb_spindle_hip_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))


% mean_psth_line_spindle_m1_offset_ripple_m1(2,:) = nan;
% mean_psth_line_spindle_m1_offset_ripple_m1(4,:) = nan;
% figure
% % plot(xvector,mean_psth_line_spindle_m1_offset_ripple_m1','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_m1_offset_ripple_m1,xvector,rand_color(2,:));
% title('spindle m1 offset ripple m1')
% figName = 'spindle_m1_offset_ripple_m1';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_m1_offset_ripple_m1,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'spindle_m1_offset_ripple_m1_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))

% mean_psth_line_spindle_cb_offset_ripple_cb(2,:) = nan;
% mean_psth_line_spindle_cb_offset_ripple_cb(4,:) = nan;
% figure
% plot(xvector,mean_psth_line_spindle_cb_offset_ripple_cb','Color',[.6 .6 .6])
% plotmeanandsem(mean_psth_line_spindle_cb_offset_ripple_cb,xvector,twitch_color);
% title('spindle cb offset ripple cb')
% figName = 'spindle_cb_offset_ripple_cb';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))
% [baseline_value,peak_modulation] = getPeakValue(mean_psth_line_spindle_cb_offset_ripple_cb,idx_baseline,idx_peak);
% pointplot_sb([baseline_value;peak_modulation],[colorcode_baseline;colorcode_modulation])
% figName = 'spindle_cb_offset_ripple_cb_point';
% MakeSuitableForPptAndSaveFigure(fullfile(folderPath,figName))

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

% mean_psth_line_spindle_m1_offset_ripple_m1(2,:) = nan;
% mean_psth_line_spindle_m1_offset_ripple_m1(4,:) = nan;
% figure
% plotmeanandsem(mean_psth_line_spindle_m1_offset_ripple_m1,xvector,rand_color(2,:));
% title('spindle m1 offset ripple m1')
% figName = 'spindle_m1_offset_ripple_m1';
% MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_m1_offset_ripple_hip(2,:) = nan;
% mean_psth_line_spindle_m1_offset_ripple_hip(4,:) = nan;
% figure
% plotmeanandsem(mean_psth_line_spindle_m1_offset_ripple_hip,xvector,rand_color(2,:));
% title('spindle m1 offset ripple hip')
% figName = 'spindle_m1_offset_ripple_hip';
% MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))
%                         
% mean_psth_line_spindle_cb_offset_ripple_cb(2,:) = nan;
% mean_psth_line_spindle_cb_offset_ripple_cb(4,:) = nan;
% figure
% plotmeanandsem(mean_psth_line_spindle_cb_offset_ripple_cb,xvector,rand_color(2,:));
% title('spindle cb offset ripple cb')
% figName = 'spindle_cb_offset_ripple_cb';
% MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))
% 
% mean_psth_line_spindle_cb_offset_ripple_hip(2,:) = nan;
% mean_psth_line_spindle_cb_offset_ripple_hip(4,:) = nan;
% figure
% plotmeanandsem(mean_psth_line_spindle_cb_offset_ripple_hip,xvector,rand_color(2,:));
% title('spindle cb offset ripple hip')
% figName = 'spindle_cb_offset_ripple_hip';
% MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName))

                        
                        


%%
mean_mouse_mean_dircoh_M1_cb_M1_spindle(2,:) = nan;
mean_mouse_mean_dircoh_M1_cb_M1_spindle(4,:) = nan;
mean_mouse_mean_dircoh_cb_M1_M1_spindle(2,:) = nan;
mean_mouse_mean_dircoh_cb_M1_M1_spindle(4,:) = nan;

figure
plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');

idx_spindle = find(freqvec<16);
idx_spindle2 = find(freqvec(idx_spindle)>9);
m1_cb_spindle = mean(mean_mouse_mean_dircoh_M1_cb_M1_spindle(:,idx_spindle2),2);
cb_m1_spindle = mean(mean_mouse_mean_dircoh_cb_M1_M1_spindle(:,idx_spindle2),2);
aaa(1,:) = m1_cb_spindle;
aaa(2,:) = cb_m1_spindle;
colorcodes_pointplot(1,:) = [0 0 1];
colorcodes_pointplot(2,:) = [1 0 0];

figure 
pointplot_sb(aaa,colorcodes_pointplot)
ylim([0 0.3])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Dircoh_spindle_freq_pointplot';
MakeSuitableForPptAndSaveFigure(figPath);

%% figure with freq and duration 
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures for draft\Spindle dur freq and fraction';

close all
colorcodes(2,:) = [0.224040030824219,0.667832727013717,0.844392156527205];
colorcodes(1,:) = rand_color(2,:);

matrix(1,:) = keep_all_mean_spindle_freq;
matrix(2,:) = keep_all_mean_cb_spindle_freq;
matrix(matrix ==0) = nan;

figure(1)
boxplot_sb(matrix,colorcodes)
[h,p]= ttest(matrix(1,:),matrix(2,:));
text(1.5,12,['p = ', num2str(p)],'HorizontalAlignment','center')
% figName = 'SpindleFreqM1AndCer';
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)

matrix(1,:) = keep_all_mean_spindle_dur/fs;
matrix(2,:) = keep_all_mean_cb_spindle_dur/fs;
matrix(matrix ==0) = nan;

figure(2)
boxplot_sb(matrix,colorcodes)

[h,p]= ttest(matrix(1,:),matrix(2,:));
text(1.5,.85,['p = ', num2str(p)],'HorizontalAlignment','center')
% figName = 'SpindleDurM1AndCer';
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)

matrix(1,:) = keep_all_mean_fraction_low_freq_spindles;
matrix(2,:) = keep_all_mean_fraction_low_freq_cbspindles;
matrix(matrix ==0) = nan;

figure(3)
boxplot_sb(matrix,colorcodes)

[h,p]= ttest(matrix(1,:),matrix(2,:));
text(1.5,.88,['p = ', num2str(p)],'HorizontalAlignment','center')
% figName = 'SpindleFractionLowFreqM1AndCer';
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)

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

%%
clc
close all
matrix = mean_psth_line_spindle_cb_offset_ripple_cb;
figure
plot(mean_psth_line_spindle_cb_offset_ripple_cb')
plotmeanandsem(mean_psth_line_spindle_cb_offset_ripple_cb)

idx_baseline = 50:250;
idx_peak = 250:350;
[baseline_value,peak_modulation,idx_peak] = getPeakValue(matrix,idx_baseline,idx_peak);
figure
pointplot_sb([baseline_value;peak_modulation])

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



tic
clear
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_29_blocks.mat')
load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_20_blocks_with_manual_twitch_times_.mat')

% datatemp = data;
% datatemp(1:11) = [];
% datatemp(5:18) = [];

% databackup = data;
% data = datatemp;
% clear datatemp
toc
%% show amounts of REM/NREM
clearvars -except data*

for i=1:length(data)

    figure(i)
    pie(data(i).sleep_scores_new)
end

%%
clc

% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\CS_around_spindle';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\CS_around_twitch';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\CS_around_ripple';

tic
close all
numRand = 100;
% n_sec = 20;
n_sec = 2;
cc = 0;
save_fig = 0;
for i=1:length(data)
    close all
    try
    [mc, emg, C_all, fs] = getDataFromMiniscope(data,i);
    if isempty(emg)
        continue
    end
%     clear lfp
%     lfp(1,:) = mc;
%     lfp(2,:) = emg;
%     lfp(3,:) = data(i).HipNew;
%     lfp(4,:) = data(i).EyeNew;
%     
%     output = EMG_LFP_ICA(lfp,fs,[],4,0.1,1);
%     mc = mc-output.ica_actual(2,:);
    
    mc_filtered = filter_staf(fillmissing(mc,"nearest"),fs,9,16,5);
    mc = makeSleepSignalClean(mc,data(i).sleep_scores);
    emg_raw = emg;
%     emg = makeEMGSignalClean(emg,data(i).sleep_scores);
    emg = makeSleepSignalClean(emg,data(i).sleep_scores,1);
    sleep_scores = data(i).sleep_scores_new;
%%
    SpindleOutput = ExtractSpindleEvents(mc,fs);
    RippleOutput = ExtractRippleEvents(mc,fs,emg);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,0.1,5,emg_raw);
    sleep_stage_twitches = data(i).sleep_scores_new(TwitchOutput.idx_start);
    idx_twitch_rem = find(sleep_stage_twitches=='REM');
    idx_twitch_nrem12 = [find(sleep_stage_twitches=='NREM1'),find(sleep_stage_twitches=='NREM2')];
    idx_twitch_nrem3 = find(sleep_stage_twitches=='NREM3');
    idx_twitch_wake = find(sleep_stage_twitches=='Wake');

    fn = fieldnames(SpindleOutput);
    nrem_counter = 0;
    rem_counter = 0;
    for is =1:length(SpindleOutput.idx_start)
        sleep_scores_temp = sleep_scores(SpindleOutput.idx_event{is}); 
%         sleep_scores_temp(sleep_scores_temp=='NREM1') = 'NREM';
%         sleep_scores_temp(sleep_scores_temp=='NREM2') = 'NREM';
%         sleep_scores_temp(sleep_scores_temp=='NREM3') = 'NREM';
        
        if length(unique(sleep_scores_temp)) == 1
            if contains(string(sleep_scores_temp(1)),'NREM1') || contains(string(sleep_scores_temp(1)),'NREM2')
                nrem_counter = nrem_counter +1;
                for ifn = 1:length(fn)
                    if length(SpindleOutput.(fn{ifn})) == length(SpindleOutput.idx_start)
                        try
                            SpindleOutputNREM12.(fn{ifn})(nrem_counter) = SpindleOutput.(fn{ifn})(is);
                        catch
                            SpindleOutputNREM12.(fn{ifn})(nrem_counter) = SpindleOutput.(fn{ifn}){is};
                        end
                    end
                end
            elseif contains(string(sleep_scores_temp(1)),'NREM3')
                nrem_counter = nrem_counter +1;
                for ifn = 1:length(fn)
                    if length(SpindleOutput.(fn{ifn})) == length(SpindleOutput.idx_start)
                        try
                            SpindleOutputNREM3.(fn{ifn})(nrem_counter) = SpindleOutput.(fn{ifn})(is);
                        catch
                            SpindleOutputNREM3.(fn{ifn})(nrem_counter) = SpindleOutput.(fn{ifn}){is};
                        end
                    end
                end
            end
        end
    end

    for is =1:length(RippleOutput.idx_start)
        sleep_scores_temp = sleep_scores(RippleOutput.idx_event{is}); 
%         sleep_scores_temp(sleep_scores_temp=='NREM1') = 'NREM';
%         sleep_scores_temp(sleep_scores_temp=='NREM2') = 'NREM';
%         sleep_scores_temp(sleep_scores_temp=='NREM3') = 'NREM';
        
        if length(unique(sleep_scores_temp)) == 1
            if contains(string(sleep_scores_temp(1)),'NREM1') || contains(string(sleep_scores_temp(1)),'NREM2')
                nrem_counter = nrem_counter +1;
                for ifn = 1:length(fn)
                    if length(RippleOutput.(fn{ifn})) == length(RippleOutput.idx_start)
                        try
                            RippleOutputNREM12.(fn{ifn})(nrem_counter) = RippleOutput.(fn{ifn})(is);
                        catch
                            RippleOutputNREM12.(fn{ifn})(nrem_counter) = RippleOutput.(fn{ifn}){is};
                        end
                    end
                end
            elseif contains(string(sleep_scores_temp(1)),'NREM3')
                nrem_counter = nrem_counter +1;
                for ifn = 1:length(fn)
                    if length(RippleOutput.(fn{ifn})) == length(RippleOutput.idx_start)
                        try
                            RippleOutputNREM3.(fn{ifn})(nrem_counter) = RippleOutput.(fn{ifn})(is);
                        catch
                            RippleOutputNREM3.(fn{ifn})(nrem_counter) = RippleOutput.(fn{ifn}){is};
                        end
                    end
                end
            end
        end
    end    

    keep_all_events(i).mousenr = data(i).mouseNr;
    keep_all_events(i).expnr = data(i).labelName;
    keep_all_events(i).rawFile = data(i).rawDataFile;
    keep_all_events(i).SpindleOutput = SpindleOutput;
    keep_all_events(i).SpindleOutputNREM12 = SpindleOutputNREM12;
    keep_all_events(i).SpindleOutputNREM3 = SpindleOutputNREM3;
    keep_all_events(i).RippleOutput = RippleOutput;
    keep_all_events(i).RippleOutputNREM12 = RippleOutputNREM12;
    keep_all_events(i).RippleOutputNREM3 = RippleOutputNREM3;
    keep_all_events(i).TwitchOutput = TwitchOutput;
    keep_all_events(i).idx_twitch_rem = idx_twitch_rem;
    keep_all_events(i).idx_twitch_nrem12 = idx_twitch_nrem12;
    keep_all_events(i).idx_twitch_nrem3 = idx_twitch_nrem3;
    
    
    
    %%
    spindleOnset = SpindleOutput.idx_start;
    spindleOffset = SpindleOutput.idx_end;
    spindlePeak = SpindleOutput.idxPeakOfEvents;
    
    spindleNREM12Onset = SpindleOutputNREM12.idx_start;
    spindleNREM12Offset = SpindleOutputNREM12.idx_end;
    spindleNREM12Peak = SpindleOutputNREM12.idxPeakOfEvents;
    
    spindleNREM3Onset = SpindleOutputNREM3.idx_start;
    spindleNREM3Offset = SpindleOutputNREM3.idx_end;
    spindleNREM3Peak = SpindleOutputNREM3.idxPeakOfEvents;

    rippleOnset = RippleOutput.idx_start;
    rippleOffset = RippleOutput.idx_end;

    rippleNREM12Onset = RippleOutputNREM12.idx_start;
    rippleNREM12Offset = RippleOutputNREM12.idx_end;

    rippleNREM3Onset = RippleOutputNREM3.idx_start;
    rippleNREM3Offset = RippleOutputNREM3.idx_end;

    twitchOnset = TwitchOutput.idx_start;
    twitchOffset = TwitchOutput.idx_end;
    twitchPeak = TwitchOutput.idxPeakOfEvents;

    twitchREMOnset = TwitchOutput.idx_start(idx_twitch_rem);
    twitchREMOffset = TwitchOutput.idx_end(idx_twitch_rem);
    twitchREMPeak = TwitchOutput.idxPeakOfEvents(idx_twitch_rem);

    twitchNREM12Onset = TwitchOutput.idx_start(idx_twitch_nrem12);
    twitchNREM12Offset = TwitchOutput.idx_end(idx_twitch_nrem12);
    twitchNREM12Peak = TwitchOutput.idxPeakOfEvents(idx_twitch_nrem12);

    twitchNREM3Onset = TwitchOutput.idx_start(idx_twitch_nrem3);
    twitchNREM3Offset = TwitchOutput.idx_end(idx_twitch_nrem3);
    twitchNREM3Peak = TwitchOutput.idxPeakOfEvents(idx_twitch_nrem3);
    
    spindleIdx = SpindleOutput.idx_start;
    twitchIdx = TwitchOutput.idx_start;
%     windowToCheck = fs*.5;
    windowToCheck = fs*20;
    [spindleIdxWTwitch, twitchIdxWSpindle] = CheckForCloseEvents(spindleIdx,twitchIdx,windowToCheck); 
    spindleToUse = ismember(spindleIdx,spindleIdxWTwitch);
    twitchToUse = ismember(twitchIdx,twitchIdxWSpindle);
    
    spindleTwitchOnset = SpindleOutput.idx_start(spindleToUse);
    spindleTwitchOffset = SpindleOutput.idx_end(spindleToUse);
    spindleTwitchPeak = SpindleOutput.idxPeakOfEvents(spindleToUse);
    
    twitchSpindleOnset = TwitchOutput.idx_start(twitchToUse);
    twitchSpindleOffset = TwitchOutput.idx_end(twitchToUse);
    twitchSpindlePeak = TwitchOutput.idxPeakOfEvents(twitchToUse);

    twitchWakeOnset = TwitchOutput.idx_start(idx_twitch_wake);
    twitchWakeOffset = TwitchOutput.idx_end(idx_twitch_wake);
    twitchWakePeak = TwitchOutput.idxPeakOfEvents(idx_twitch_wake);

    tv = createtimevector(mc,fs);
%     idx_spindle = find(SpindleOutput.logical_vector_spindle==1);
    PSTH_conv_start = NaN(size(C_all,1),301);
    PSTH_conv_end = NaN(size(C_all,1),301);
    PSTH_conv_peak = NaN(size(C_all,1),301);
    for ispindle = 1:length(SpindleOutput.idx_start)
        onset_peak(ispindle) = SpindleOutput.idxPeakOfEvents(ispindle)-SpindleOutput.idx_start(ispindle);
        peak_offset(ispindle) = SpindleOutput.idx_end(ispindle)-SpindleOutput.idxPeakOfEvents(ispindle);
        duration_spindles(ispindle) = length(SpindleOutput.idx_event{ispindle});
    end
clear PSTH_conv*
    parfor ic = 1:size(C_all,1)
        disp(num2str(ic))
        C_temp = C_all(ic,:);
        [pks,idx] = findpeaks(C_temp,"MinPeakHeight",2);
        idx_cs = idx;

%         [PSTH_conv_start(ic,:), ~] = PETH_plot(spindleOnset,idx_cs,n_sec*fs,0,1);
%         [PSTH_conv_end(ic,:), ~] = PETH_plot(spindleOffset,idx_cs,n_sec*fs,0,1);
%         [PSTH_conv_peak(ic,:), x] = PETH_plot(spindlePeak,idx_cs,n_sec*fs,0,1);

        [PSTH_conv_start(ic,:),~, x] = peth_plot_with_randomize(spindleOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_end(ic,:),~, x] = peth_plot_with_randomize(spindleOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peak(ic,:),~, x] = peth_plot_with_randomize(spindlePeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);

        [PSTH_conv_startSpNREM12(ic,:),~, x] = peth_plot_with_randomize(spindleNREM12Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endSpNREM12(ic,:),~, x] = peth_plot_with_randomize(spindleNREM12Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakSpNREM12(ic,:),~, x] = peth_plot_with_randomize(spindleNREM12Peak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startSpNREM3(ic,:),~, x] = peth_plot_with_randomize(spindleNREM3Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endSpNREM3(ic,:),~, x] = peth_plot_with_randomize(spindleNREM3Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakSpNREM3(ic,:),~, x] = peth_plot_with_randomize(spindleNREM3Peak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
%%
        [PSTH_conv_ripstart(ic,:),~, x] = peth_plot_with_randomize(rippleOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_ripend(ic,:),~, x] = peth_plot_with_randomize(rippleOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);

        [PSTH_conv_startripNREM12(ic,:),~, x] = peth_plot_with_randomize(rippleNREM12Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endripNREM12(ic,:),~, x] = peth_plot_with_randomize(rippleNREM12Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startripNREM3(ic,:),~, x] = peth_plot_with_randomize(rippleNREM3Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endripNREM3(ic,:),~, x] = peth_plot_with_randomize(rippleNREM3Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
%%        
        [PSTH_conv_startTw(ic,:),~, x] = peth_plot_with_randomize(twitchOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTw(ic,:),~, x] = peth_plot_with_randomize(twitchOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTw(ic,:),~, x] = peth_plot_with_randomize(twitchPeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startTwREM(ic,:),~, x] = peth_plot_with_randomize(twitchREMOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTwREM(ic,:),~, x] = peth_plot_with_randomize(twitchREMOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTwREM(ic,:),~, x] = peth_plot_with_randomize(twitchREMPeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startTwNREM12(ic,:),~, x] = peth_plot_with_randomize(twitchNREM12Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTwNREM12(ic,:),~, x] = peth_plot_with_randomize(twitchNREM12Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTwNREM12(ic,:),~, x] = peth_plot_with_randomize(twitchNREM12Peak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startTwNREM3(ic,:),~, x] = peth_plot_with_randomize(twitchNREM3Onset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTwNREM3(ic,:),~, x] = peth_plot_with_randomize(twitchNREM3Offset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTwNREM3(ic,:),~, x] = peth_plot_with_randomize(twitchNREM3Peak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startSpindleTwitch(ic,:),~, x] = peth_plot_with_randomize(spindleTwitchOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endSpindleTwitch(ic,:),~, x] = peth_plot_with_randomize(spindleTwitchOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakSpindleTwitch(ic,:),~, x] = peth_plot_with_randomize(spindleTwitchPeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startTwitchSpindle(ic,:),~, x] = peth_plot_with_randomize(twitchSpindleOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTwitchSpindle(ic,:),~, x] = peth_plot_with_randomize(twitchSpindleOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTwitchSpindle(ic,:),~, x] = peth_plot_with_randomize(twitchSpindlePeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        
        [PSTH_conv_startTwitchWake(ic,:),~, x] = peth_plot_with_randomize(twitchWakeOnset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_endTwitchWake(ic,:),~, x] = peth_plot_with_randomize(twitchWakeOffset',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        [PSTH_conv_peakTwitchWake(ic,:),~, x] = peth_plot_with_randomize(twitchWakePeak',idx_cs',n_sec*fs,0,1,rand(1,3),numRand);
        

        %         cs = tv(idx_cs);
        %         zscore_filtered(ic,:) = getZscorePhase2(idx_cs',mc_filtered,numRand);
        %         zscore(ic,:) = getZscorePhase2(idx_cs',mc,numRand);
        x_stored(ic,:) = x;
    end

    for ic = 1:size(C_all,1)
        disp(num2str(ic))
        C_temp = C_all(ic,:);
        cc = cc +1;
        snippet_transient_twitch_nrem12(cc,:) = mean(ExtractSnippetAroundEvent(twitchNREM12Onset,C_temp,1:length(C_temp),n_sec*fs));
        snippet_transient_twitch_nrem3(cc,:) = mean(ExtractSnippetAroundEvent(twitchNREM3Onset,C_temp,1:length(C_temp),n_sec*fs));
        snippet_transient_twitch_rem(cc,:) = mean(ExtractSnippetAroundEvent(twitchREMOnset,C_temp,1:length(C_temp),n_sec*fs));
        
        snippet_transient_spindle_nrem12(cc,:) = mean(ExtractSnippetAroundEvent(spindleNREM12Onset,C_temp,1:length(C_temp),n_sec*fs),'omitnan');
        snippet_transient_spindle_nrem3(cc,:) = mean(ExtractSnippetAroundEvent(spindleNREM3Onset,C_temp,1:length(C_temp),n_sec*fs),'omitnan');
        
        snippet_transient_ripple_nrem12(cc,:) = mean(ExtractSnippetAroundEvent(rippleNREM12Onset,C_temp,1:length(C_temp),n_sec*fs),'omitnan');
        snippet_transient_ripple_nrem3(cc,:) = mean(ExtractSnippetAroundEvent(rippleNREM3Onset,C_temp,1:length(C_temp),n_sec*fs),'omitnan');
    end

%     % Show figures
%     figure
%     ax(1) = subplot(1,1,1);
%     plot(tv,data(i).MCNew)
%     hold on
%     plot(tv,mc)
% %     plot(tv(idx_spindle),mc(idx_spindle),'.r')
% 
%     figure
%     ax(2) = subplot(1,1,1);
%     plot(tv,mc_filtered)
%     hold on
%     plot(tv,SpindleOutput.amplitude_signal_for_threshold)
% 
%     figure
%     ax(3) = subplot(1,1,1);
%     imagesc(C_all,xData=tv)
%     clim([0 25])
% 
%     linkaxes(ax,'x')

    
    x = x_stored(1,:);

    % Define your output variables and titles
PSTH_vars = {
    'PSTH_conv_start', 'Spindle onset', '_cs_around_spindle_onset_zscore';
    'PSTH_conv_end', 'Spindle offset', '_cs_around_spindle_offset_zscore';
    'PSTH_conv_peak', 'Spindle peak', '_cs_around_spindle_peak_zscore';
    'PSTH_conv_startSpNREM12', 'SpNREM12 onset', '_cs_around_spNREM12_onset_zscore';
    'PSTH_conv_endSpNREM12', 'SpNREM12 offset', '_cs_around_spNREM12_offset_zscore';
    'PSTH_conv_peakSpNREM12', 'SpNREM12 peak', '_cs_around_spNREM12_peak_zscore';
    'PSTH_conv_startSpNREM3', 'SpNREM3 onset', '_cs_around_spNREM3_onset_zscore';
    'PSTH_conv_endSpNREM3', 'SpNREM3 offset', '_cs_around_spNREM3_offset_zscore';
    'PSTH_conv_peakSpNREM3', 'SpNREM3 peak', '_cs_around_spNREM3_peak_zscore';
    
    'PSTH_conv_ripstart', 'Ripple onset', '_cs_around_ripple_onset_zscore';
    'PSTH_conv_ripend', 'Ripple offset', '_cs_around_ripple_offset_zscore';
    'PSTH_conv_startripNREM12', 'RipNREM12 onset', '_cs_around_RipNREM12_onset_zscore';
    'PSTH_conv_endripNREM12', 'RipNREM12 offset', '_cs_around_RipNREM12_offset_zscore';
    'PSTH_conv_startripNREM3', 'RipNREM3 onset', '_cs_around_RipNREM3_onset_zscore';
    'PSTH_conv_endripNREM3', 'RipNREM3 offset', '_cs_around_RipNREM3_offset_zscore';

    'PSTH_conv_startTw', 'Twitch onset', '_cs_around_twitch_onset_zscore';
    'PSTH_conv_endTw', 'Twitch offset', '_cs_around_twitch_offset_zscore';
    'PSTH_conv_peakTw', 'Twitch peak', '_cs_around_twitch_peak_zscore';
    'PSTH_conv_startTwREM', 'TwREM onset', '_cs_around_twREM_onset_zscore';
    'PSTH_conv_endTwREM', 'TwREM offset', '_cs_around_twREM_offset_zscore';
    'PSTH_conv_peakTwREM', 'TwREM peak', '_cs_around_twREM_peak_zscore';
    'PSTH_conv_startTwNREM12', 'TwNREM12 onset', '_cs_around_twNREM12_onset_zscore';
    'PSTH_conv_endTwNREM12', 'TwNREM12 offset', '_cs_around_twNREM12_offset_zscore';
    'PSTH_conv_peakTwNREM12', 'TwNREM12 peak', '_cs_around_twNREM12_peak_zscore';
    'PSTH_conv_startTwNREM3', 'TwNREM3 onset', '_cs_around_twNREM3_onset_zscore';
    'PSTH_conv_endTwNREM3', 'TwNREM3 offset', '_cs_around_twNREM3_offset_zscore';
    'PSTH_conv_peakTwNREM3', 'TwNREM3 peak', '_cs_around_twNREM3_peak_zscore';
    'PSTH_conv_startSpindleTwitch','Spindle Twitch onset', '_cs_around_spindle_twitch_onset_zscore';
    'PSTH_conv_endSpindleTwitch','Spindle Twitch offset', '_cs_around_spindle_twitch_offset_zscore';
    'PSTH_conv_peakSpindleTwitch','Spindle Twitch peak', '_cs_around_spindle_twitch_peak_zscore';
    'PSTH_conv_startTwitchSpindle','Twitch Spindle onset', '_cs_around_twitch_spindle_onset_zscore';
    'PSTH_conv_endTwitchSpindle','Twitch Spindle offset', '_cs_around_twitch_spindle_offset_zscore';
    'PSTH_conv_peakSpindleTwitch','Twitch Spindle peak', '_cs_around_twitch_spindle_peak_zscore';
    'PSTH_conv_startTwitchWake','Twitch Wake start', '_cs_around_twitch_wake_peak_zscore';
    'PSTH_conv_endTwitchWake','Twitch Wake end', '_cs_around_twitch_wake_peak_zscore';
    'PSTH_conv_peakTwitchWake','Twitch Wake peak', '_cs_around_twitch_wake_peak_zscore';
};

% Define folder paths for spindles and twitches
spindleFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_spindle';
twitchFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_twitch';
rippleFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_ripple';
% spindleFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_spindle_20_sec';
% twitchFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_twitch_20_sec';
% rippleFolderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_ripple_20_sec';
% Iterate over the variables

xvector = x;
findRespCellsInAllMatrices

% [percnrem12,percnrem3] = findSpindlePhaselocking(idx_cs,SpindleOutputNREM12,SpindleOutputNREM3,mc);
twitch_freq(i) = TwitchOutput.twitch_freq;

saveFig = 1;
if saveFig == 1
    for v = 1:size(PSTH_vars, 1)
        % Extract variable name, title, and file suffix
        varName = PSTH_vars{v, 1};
        plotTitle = PSTH_vars{v, 2};
        fileSuffix = PSTH_vars{v, 3};

        % Determine the folder path based on the variable name
        if contains(varName, 'Tw')
            folderPath = twitchFolderPath;
        elseif contains(varName, 'rip')
            folderPath = rippleFolderPath;
        else
            folderPath = spindleFolderPath;
        end

        % Access the variable dynamically
        currentPSTH = eval(varName);

        % Plot the data
        sortAndPlotPSTHMatrix(currentPSTH, x);
        title(plotTitle);

        % Generate file name and path
        figName = [data(i).abfFile, fileSuffix];
        figPath = fullfile(folderPath, figName);

        % Save the figure
        MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
    end
end

%%
% save_fig =0;
%     % Save figures for the cs around spindle
%     folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_spindle';
% 
%     sortAndPlotPSTHMatrix(PSTH_conv_start,x); title('Spindle onset');
%     figName = [data(i).abfFile,'_cs_around_spindle_onset_zscore'];
%     figPath = fullfile(folderPath,figName);
%     MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
% 
%     sortAndPlotPSTHMatrix(PSTH_conv_end,x); title('Spindle offset');
%     figName = [data(i).abfFile,'_cs_around_spindle_offset_zscore'];
%     figPath = fullfile(folderPath,figName);
%     MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
% 
%     sortAndPlotPSTHMatrix(PSTH_conv_peak,x); title('Spindle peak');
%     figName = [data(i).abfFile,'_cs_around_spindle_peak_zscore'];
%     figPath = fullfile(folderPath,figName);
%     MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
% %     
% 
%     % Save figures around twitch activity
%     folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_twitch';

%     figure
%     imagesc(zscore_filtered)
%     clim([-3 3])
% 
%     figure
%     imagesc(zscore)
%     clim([-3 3])
    catch me
%         error(me.message)
        warning('WARNING ERROR MESSAGE')
        warning('WARNING ERROR MESSAGE')
        warning('WARNING ERROR MESSAGE')
        warning(me.message)
        warning('WARNING ERROR MESSAGE')
        warning('WARNING ERROR MESSAGE')
        warning('WARNING ERROR MESSAGE')
        % rethrow(me)
    end
end
toc

%%
% add to plot all averages for all different events and save the figures!!
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagrams';
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsPerc';
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsPerc_20_sec';
plotAvgLabelsInVenn(labelsSpindle,'Spindle')
figName = ['Mean_of_all_',num2str(i),'_Spindle']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsSpindlenrem12,'Spindle NREM12')
figName = ['Mean_of_all_',num2str(i),'_Spindle_NREM12']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsSpindlenrem3,'Spindle NREM3')
figName = ['Mean_of_all_',num2str(i),'_Spindle_NREM3']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsTwitch,'Twitch')
figName = ['Mean_of_all_',num2str(i),'_Twitch']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsTwitchrem,'Twitch REM')
figName = ['Mean_of_all_',num2str(i),'_Twitch_REM']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsTwitchnrem12,'Twitch NREM12')
figName = ['Mean_of_all_',num2str(i),'_Twitch_NREM12']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsTwitchnrem3,'Twitch NREM3')
figName = ['Mean_of_all_',num2str(i),'_Twitch_NREM3']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsSpindleTwitch,'Spindle Twitch')
figName = ['Mean_of_all_',num2str(i),'_Spindle_Twitch']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
plotAvgLabelsInVenn(labelsTwitchSpindle,'Twitch Spindle')
figName = ['Mean_of_all_',num2str(i),'_Twitch_Spindle']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));

%%
plotAvgLabelsInVenn(labelsWake_REM_NREM,'Twitch')
folderPath2 = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsWake_REM_NREM';
save_fig = 1;

figName = ['VennDiagram_Resp_Cells_Twitch_Wake_REM_NREM_recording_mean_of_all'];
figPath = fullfile(folderPath2,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
close
%% Plot transient snippets
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Transients_around_event';
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;
save_fig = 0;

xvector_transient = -(n_sec/2):.001:(n_sec/2);

figure
plotmeanandsem(snippet_transient_twitch_nrem12,xvector_transient,color_nrem2)
ylim([0 6])
figName = 'Transient_around_twitch_nrem12';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_twitch_nrem3,xvector_transient,color_nrem3)
ylim([0 6])
figName = 'Transient_around_twitch_nrem3';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_twitch_rem,xvector_transient,color_rem)
ylim([0 6])
figName = 'Transient_around_twitch_rem';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_spindle_nrem12,xvector_transient,color_nrem2)
ylim([0 6])
figName = 'Transient_around_spindle_nrem12';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_spindle_nrem3,xvector_transient,color_nrem3)
ylim([0 6])
figName = 'Transient_around_spindle_nrem3';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_ripple_nrem12,xvector_transient,color_nrem2)
ylim([0 6])
figName = 'Transient_around_ripple_nrem12';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

figure
plotmeanandsem(snippet_transient_ripple_nrem3,xvector_transient,color_nrem3)
ylim([0 6])
figName = 'Transient_around_ripple_nrem3';
title(replace(figName,'_',' '))
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);


%% functions
function [idx_sorted,matrix] = sortAndPlotPSTHMatrix(matrix,xvector)


lengthRow = size(matrix,2);
halfRowIdx = round(lengthRow/2);
windowSize = lengthRow/20;
idxToSortFor = halfRowIdx-windowSize/2:halfRowIdx+windowSize/2;
idxToSortFor = round(idxToSortFor);
[~,idx_sorted] = sort(max(matrix(:,idxToSortFor),[],2),'descend');

figure

subplot(5,1,[1 2 3 4])
imagesc(matrix(idx_sorted,:),xData=xvector)
clim([-2 2])

subplot(5,1,5)
plotmeanandstd(matrix,xvector)
ylim([-2 2])

end
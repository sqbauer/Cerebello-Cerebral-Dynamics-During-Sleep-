clc
clearvars -except data*
MinPeakDistance = .1;
twitch_n_std = 5;
% sleep_states{1} = 'REM';
% sleep_states{2} = 'NREM1';
% sleep_states{3} = 'NREM2';
% sleep_states{4} = 'NREM3';
% sleep_states{5} = 'Wake';

sleep_states{1} = 'REM';
sleep_states{2} = 'NREM1';
sleep_states{3} = 'NREM3';
% sleep_states{4} = 'Wake';
colorcodes(1,:) = [147 99 168]./255;
colorcodes(2,:) = [43 112 154]./255;
colorcodes(3,:) = [52 51 96]./255;


for i=1:length(data)
    disp(num2str(i))
    clearvars -except i data MinPeakDistance twitch_n_std sleep_states twitchFreq stateDur twitchCount
    [emg, eeg, cb, hip, fs] = giveSleepSignalsCathrinPaper(data,i);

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
    %         SpindleOutput = ExtractSpindleEvents(eegClean,fs);
    %         SpindleOutput = ExtractSpindleEvents(hipClean,fs);
    %         SpindleCbOutput = ExtractSpindleEvents(cbClean,fs);
    %         SpindleHipOutput = ExtractSpindleEvents(hipClean,fs);
    %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emgClean,fs,MinPeakDistance,twitch_n_std);
    %         RippleOutput = ExtractRippleEvents(eegClean,fs,emg);
    %         RippleCbOutput = ExtractRippleEvents(cbClean,fs,emg);
    %         RippleHipOutput = ExtractRippleEvents(hipClean,fs,emg);
    %         RippleEMGOutput = ExtractRippleEvents(emg,fs,emg);

    sleep_scores = data(i).sleep_scores;
    sleep_scores(sleep_scores=='NREM2') = 'NREM1';
    sleep_score_twitch = sleep_scores(TwitchOutput.idx_start);
    for ii = 1:length(sleep_states)
       twitch_in_state = length(find(sleep_score_twitch==sleep_states{ii}));
       time_in_state = length(find(sleep_scores==sleep_states{ii}));
       if time_in_state == 0
           twitchFreq(i,ii) = 0;
           stateDur(i,ii) = 0;
           twitchCount(i,ii) = 0;
       else
           freq = twitch_in_state/time_in_state;
           freq = freq*data(i).fs*60; % convert to event / min
           twitchFreq(i,ii) = freq;
           stateDur(i,ii) = time_in_state;
           twitchCount(i,ii) = twitch_in_state;
       end
    end
end

%% make average per mouse

mouseNr = [data.Mouse];
uniqueMouseNrs = unique(mouseNr);
twitchFreq(twitchFreq==0) = nan;
for i=1:length(uniqueMouseNrs)
    idxToAverage = find(mouseNr==uniqueMouseNrs(i));
    if length(idxToAverage) == 1
    meanTwitchFreq(i,:) = twitchFreq(idxToAverage,:);
    else
    meanTwitchFreq(i,:) = mean(twitchFreq(idxToAverage,:),'omitnan');
    end
end

bar_iqr_sb(meanTwitchFreq,colorcodes)

folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Figure_spindles';
figName = 'Twitch_freq_per_sleep_state';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);



clearvars -except data
close all
clc
% filePath_scores = 'F:\Analysis files\EEG sleep analysis\scoring_data\Data0769W_scoresCC.xml';
for i=7
    fs = data(i).fs;
    tv = createtimevector(data(i).Ch_27,fs);
    eeg = data(i).Ch_27;
    emg = data(i).Ch_66;
    ss = data(i).ss;

%     scores_table = readtable(filePath_scores);
%     scores_categorical = categorical;
%     for it = 1:size(scores_table,1)
%         idx_start = round(table2array(scores_table(it,"epoch_start"))*fs);
%         if idx_start == 0
%             idx_start = 1;
%         end
%         idx_end = round(table2array(scores_table(it,"epoch_end"))*fs);
%         idx_window = idx_start:idx_end;
%         
%         scores_categorical(idx_window) = categorical(table2array(scores_table(it,"stage")));
%     end
%     if length(scores_categorical) < length(tv);
%     scores_categorical(length(scores_categorical):length(tv)) = categorical({'No score'});
%     end
%     scores_categorical(length(emg)+1:end) = [];
%     data(i).sleep_scores = scores_categorical;
    
    all_sleep_scores = unique(data(i).sleep_scores);

    idx_ss =round(ss*fs+1);
    
    
    for iss = 1:length(all_sleep_scores)
    
    TwitchOutput = ExtractTwitchesFromEMG(emg,data(i).fs,0.1,5);
    SpindleOutput = ExtractSpindleEvents(eeg,data(i).fs);
    
    idx_sleep_state = find(data(i).sleep_scores==all_sleep_scores(iss));
    sleep_state_ss = data(i).sleep_scores(idx_ss);
    idx_ss_temp = find(sleep_state_ss==all_sleep_scores(iss));
    ss_temp = ss(idx_ss_temp);
    
    twitch_idx = TwitchOutput.idx_start;
    sleep_state_twitch = data(i).sleep_scores(twitch_idx);
    twitch_temp = find(sleep_state_twitch == all_sleep_scores(iss));


    if length(ss_temp)>10 && length(data(i).cs) > 10
%     ss_around_twitch = PSTH_plot(tv(TwitchOutput.idx_start)',ss_temp,0,0);
%     ss_around_spindle = PSTH_plot(tv(SpindleOutput.idx_start)',ss_temp,0,0);

    ss_around_twitch = PSTH_plot(tv(TwitchOutput.idx_start)',ss_temp,0,0);
    ss_around_spindle = PSTH_plot(data(i).cs,ss_temp,0,0);

    figure(iss)
    subplot(2,1,1)
    plot(ss_around_twitch)
    title(num2str(length(ss_temp)))

    subplot(2,1,2)
    plot(ss_around_spindle)
    title(num2str(length(twitch_temp)))
    sgtitle(string(all_sleep_scores(iss)))

    end
    end
end
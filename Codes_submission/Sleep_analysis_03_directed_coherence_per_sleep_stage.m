%% Sleep analysis look at directed corehence around spindle and/or twitch from cb to motor cortex
% motor cortex - 48
% Cerebellum - 47/57 (one may have a bad signal)
% Hippocampus - 46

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
twitch_n_std = 3;
n_sec = 4;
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
psth_size = 501;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];
downSampleFactor = 5; 

for imouse = Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR idx mouse_counter downSampleFactor psth_size sleep_stages spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* sum* total* median* NEG* POS* rand_color
    
    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1:length(data)
        mouse_counter = mouse_counter +1;
    fs = data(i).fs;
    windowSizeToCheck = 5*fs;
    try
    emg = data(i).Ch_66;
    eeg = data(i).Ch_27;
    eeg2 = data(i).Ch_28;
    catch
        try
            emg = data(i).Fi_45;
            eeg = data(i).Fi_46;
            cb = data(i).Fi_47;
            eeg(10);
        catch
            emg = data(i).El_45-data(i).El_37;
            eeg = data(i).El_46-data(i).El_37;
            cb = data(i).El_47-data(i).El_37;
        end
    end
    sleep_scores = data(i).sleep_scores(1:length(eeg));
%     emg((sleep_scores=="Movement")) = nan;
%     emg((sleep_scores=="Unknown")) = nan;
%     emg((sleep_scores=="Undefined")) = nan;
%     emg((sleep_scores=="Wake")) = nan;
%     eeg((sleep_scores=="Movement")) = nan;
%     eeg((sleep_scores=="Unknown")) = nan;
%     eeg((sleep_scores=="Undefined")) = nan;
%     eeg((sleep_scores=="Wake")) = nan;
    
    tv = data(i).time_vector(1:end-1);
    cbResampled = resample(cb,1,downSampleFactor);
    eegResampled = resample(eeg,1,downSampleFactor);
    fsResampled = fs/downSampleFactor;
    tvResampled = createtimevector(cbResampled,fsResampled);
    
    % Get spindles and twitches
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    CbSpindleOutput = ExtractSpindleEvents(cb,fs);

    % get starting times
    Twitch_start_times = tv(TwitchOutput.idx_start)';
    Spindle_start_times = tv(SpindleOutput.idx_start)';


    % store sleep stage of twitches and spindles
    sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
    sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);
    
    % store amount of twitches
    amount_of_twitches(i) = length(Twitch_start_times)-length(find(sleep_stage_twitches{i}=='Wake'))-length(find(sleep_stage_twitches{i}=='No score'))-length(find(sleep_stage_twitches{i}=='Unknown'))-length(find(sleep_stage_twitches{i}=='Undefined'));
    amount_of_spindles(i) = length(Spindle_start_times)-length(find(sleep_stage_spindles{i}=='Wake'))-length(find(sleep_stage_spindles{i}=='No score'))-length(find(sleep_stage_spindles{i}=='Unknown'))-length(find(sleep_stage_spindles{i}=='Undefined'));
    
    % only keep events during sleep
    idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined')];
    Twitch_start_times(idx_to_del) = [];
    idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined')];
    Spindle_start_times(idx_to_del) = [];
    
%     V1 = cbResampled;
%     V2 = eegResampled;
%     NFFT = 512;
%     [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(V1, V2, NFFT,fsResampled);          
%     figure(1)
%     subplot(2,1,1)
%     plot(freqvec,(I12))
%     title('cb --> M1')
%     hold on
% 
%     subplot(2,1,2)
%     plot(freqvec,(I21))
%     title('M1 --> cb')
%     hold on
        clear rem* nrem* wake*
        remCounter = 0;
        nrem1Counter = 0;
        nrem2Counter = 0;
        nrem3Counter = 0;
        wakeCounter = 0;
        windowSize = 30*fs;
        for ii=windowSize+1:windowSize:length(eeg)
            idx = ii-windowSize:ii-2;
            idx = round(idx);
            NFFT = 64;
            V1 = cb(idx);
            V2 = eeg(idx);
            [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(V1, V2, NFFT,fs);
            if length(unique(sleep_scores(idx))) == 1
                if contains(string(sleep_scores(idx(1))),'NREM1')
                    nrem1Counter = nrem1Counter + 1;
                    nrem1I12(nrem1Counter,:) = I12;
                    nrem1I12(nrem1Counter,:) = I21;

                elseif contains(string(sleep_scores(idx(1))),'NREM2')
                    nrem2Counter = nrem2Counter + 1;
                    nrem2I12(nrem2Counter,:) = I12;
                    nrem2I12(nrem2Counter,:) = I21;

                elseif contains(string(sleep_scores(idx(1))),'NREM3')
                    nrem3Counter = nrem3Counter + 1;
                    nrem3I12(nrem3Counter,:) = I12;
                    nrem3I12(nrem3Counter,:) = I21;

                elseif contains(string(sleep_scores(idx(1))),'REM')
                    remCounter = remCounter + 1;
                    remI12(remCounter,:) = I12;
                    remI21(remCounter,:) = I21;

                elseif contains(string(sleep_scores(idx(1))),'Wake')
                    wakeCounter = wakeCounter + 1;
                    wakeI12(wakeCounter,:) = I12;
                    wakeI21(wakeCounter,:) = I21;
                end
            end
        end

        figure(imouse)
        subplot(5,2,1)
        try
            plotmeanandstd(remI12,freqvec)
        catch; end
        title('Cb --> M1')

        subplot(5,2,2)
        try
            plotmeanandstd(remI21,freqvec)
        catch; end
        title('M1 --> Cb')

        subplot(5,2,3)
        try
            plotmeanandstd(nrem1I12,freqvec)
        catch; end

        subplot(5,2,4)
        try
            plotmeanandstd(nrem1I21,freqvec)
        catch; end

        subplot(5,2,5)
        try
            plotmeanandstd(nrem2I12,freqvec)
        catch; end
        subplot(5,2,6)
        try
            plotmeanandstd(nrem2I21,freqvec)
        catch; end
        subplot(5,2,7)
        try
            plotmeanandstd(nrem3I12,freqvec)
        catch; end
        subplot(5,2,8)
        try
            plotmeanandstd(nrem3I21,freqvec)
        catch; end
        subplot(5,2,9)
        try
            plotmeanandstd(wakeI12,freqvec)
        catch; end
        subplot(5,2,10)
        try
            plotmeanandstd(wakeI21,freqvec)
        catch; end


    end
end




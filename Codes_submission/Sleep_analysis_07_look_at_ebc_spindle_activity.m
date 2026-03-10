%% get all the spindles from M1 during nrem sleep
tic
close all
clearvars -except data
all_spindle_freq = nan(length(data),5,length(unique([data.Mouse])));
all_CR_perc_inc = all_spindle_freq;
matrix_amount_of_nrem_spindles = all_spindle_freq;
matrix_amount_of_nrem_twitches = all_spindle_freq;
matrix_amount_of_rem_twitches = all_spindle_freq;
matrix_amount_of_nrem_sleep = all_spindle_freq;
matrix_amount_of_rem_sleep = all_spindle_freq;
matrix_perc_of_slow_spindles = all_spindle_freq;

for i=1:length(data)
    all_filepaths{i} = data(i).filePath;
end
[uniqueFilePaths, idxFilepahts] = unique(all_filepaths);
data = data(idxFilepahts);

for i=1%:length(data)
    disp(num2str(i))
    eeg = data(i).M1;
    skip(i) = 0;
        try
        RR = corrcoef(data(i).M1,data(i).Front);
        RR_all(i) = RR(1,2);

        RRMF(i) = RR(1,2);
        RR2 = corrcoef(data(i).M1,data(i).Parietal);
        RRMP(i) = RR2(1,2);
        RR3 = corrcoef(data(i).M1,data(i).Skin);
        RRME(i) = RR3(1,2);

        eeg = data(i).M1;
            if RRMF(i) > 0.6
                eeg = eeg-data(i).(data(i).ref);
            elseif RRMP(i) >.6
                eeg = eeg-data(i).Parietal;
            elseif RRME(i) >.6
                eeg = eeg-data(i).Skin;
            else
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                skip(i) = 1;
                continue
            end
        catch
        end

    emg = data(i).emg;
    try
        emg = emg-data(i).(data(i).ref_emg);
    catch me
        disp(me.message)
    end

    cb = data(i).cb1;

    emg = makeSleepSignalClean(emg,data(i).sleep_scores);
    eeg = makeSleepSignalClean(eeg,data(i).sleep_scores);
    cb = makeSleepSignalClean(cb,data(i).sleep_scores);


    fs = data(i).fs;
    tv = createtimevector(eeg,fs);
    sleep_scores = data(i).sleep_scores;
    sleep_scores(sleep_scores=='NREM1') = 'NREM';
    sleep_scores(sleep_scores=='NREM2') = 'NREM';
    sleep_scores(sleep_scores=='NREM3') = 'NREM';
    disp(length(find(sleep_scores=='NREM')))

try
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
    SpindleTimes = tv(SpindleOutput.idx_start);

    SpindleCbOutput = ExtractSpindleEvents(cb,fs);
    SpindleCbTimes = tv(SpindleCbOutput.idx_start);

    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,0.1,8);
    TwitchTimes = tv(TwitchOutput.idx_start);

    [SpindlesWithTwitches, TwitchesWithSpindles] = CheckForCloseEvents(SpindleTimes,TwitchTimes,4);
    [SpindlesWithCbSpindles, CbSpindlesWithSpindles] = CheckForCloseEvents(SpindleTimes,SpindleCbTimes,4);

    sleep_stage_twitches = sleep_scores(TwitchOutput.idx_start);
    amount_of_nrem_twitches = length(find(sleep_stage_twitches == 'NREM'));
    amount_of_rem_twitches = length(find(sleep_stage_twitches == 'REM'));
    freq_nrem_twitch = amount_of_nrem_twitches/length(find(sleep_scores=='NREM'));
    freq_rem_twitch = amount_of_rem_twitches/length(find(sleep_scores=='REM'));
    

    sleep_stage_spindles = sleep_scores(SpindleOutput.idx_start);
    amount_of_nrem_spindles = length(find(sleep_stage_spindles=='NREM'));
    spindle_freq_nrem = 60*fs*amount_of_nrem_spindles/length(find(sleep_scores=='NREM'));
    all_spindle_freq(i,data(i).session,data(i).Mouse) = spindle_freq_nrem;
%     all_CR_perc_inc(i,data(i).session,data(i).Mouse) = data(i).CR_perc_inc;


    matrix_amount_of_nrem_spindles(i,data(i).session,data(i).Mouse) = amount_of_nrem_spindles/length(tv);
    matrix_amount_of_nrem_twitches(i,data(i).session,data(i).Mouse) = amount_of_nrem_twitches/length(tv);
    matrix_amount_of_rem_twitches(i,data(i).session,data(i).Mouse) = amount_of_rem_twitches/length(tv);
    matrix_amount_of_nrem_sleep(i,data(i).session,data(i).Mouse) = length(find(sleep_scores == 'NREM'))/length(tv);
    matrix_amount_of_rem_sleep(i,data(i).session,data(i).Mouse) = length(find(sleep_scores == 'REM'))/length(tv);
    matrix_perc_of_slow_spindles(i,data(i).session,data(i).Mouse) = length(SpindleOutput.idxSlowSpindles)/length(SpindleOutput.idx_start);

    amount_of_spindles_with_twitches(i) = length(SpindlesWithTwitches)/length(tv);
    amount_of_twitches_with_spindles(i) = length(TwitchesWithSpindles)/length(tv);
    amount_of_spindles_with_cb_spindles(i) = length(SpindlesWithCbSpindles)/length(tv);
    amount_of_cb_spindles_with_spindles(i) = length(CbSpindlesWithSpindles)/length(tv);
    

    data(i).amount_of_nrem_spindles = amount_of_nrem_spindles/length(tv);
    data(i).amount_of_nrem_twitches = amount_of_nrem_twitches/length(tv);
    data(i).amount_of_rem_twitches = amount_of_rem_twitches/length(tv);
    data(i).amount_of_nrem_sleep = length(find(sleep_scores == 'NREM'))/length(tv);
    data(i).amount_of_rem_sleep = length(find(sleep_scores == 'REM'))/length(tv);
    
    all_mean_spindle_freq(i) = mean(SpindleOutput.fftStrongestFreq);
    all_freq_nrem_twitch(i) = freq_nrem_twitch;
    all_freq_rem_twitch(i) = freq_rem_twitch;
    

    %     figure(1)
    %     scatter(data(i).session,spindle_freq_nrem,'b.')
    %     hold on
    data(i).spindle_freq_nrem = spindle_freq_nrem;

    events = tv(TwitchOutput.idx_start);
    spikes = tv(SpindleCbOutput.idx_start);
    [psth_line(i,:), xvector] = PETH_plot(events,spikes,20,0,1);
    
catch
    skip(i) = 1;
        continue
    end
    
end
toc
%%
[sorted_sessions,idx_sorted] = sort([data(find(skip==0)).session]);
% % idx_sorted = 1:length(sorted_sessions);

psth_line(find(skip==1),:) = [];

figure
imagesc(psth_line(idx_sorted,:))
% imagesc(psth_line)
hold on
plot(sorted_sessions*10+500,[1:length(sorted_sessions)])

figure
plotmeanandstd(psth_line)
%% get mean for spindle freq for every mouse per session
close all
for i=1:8
    mean_freq_per_mouse(i,:) = mean(all_spindle_freq(:,:,i),'omitnan');
%     mean_cr_per_mouse(i,:) = mean(all_CR_perc_inc(:,:,i),'omitnan');
    
    mean_matrix_amount_of_nrem_spindles(i,:) = mean(matrix_amount_of_nrem_spindles(:,:,i),'omitnan');
    mean_matrix_amount_of_nrem_twitches(i,:) = mean(matrix_amount_of_nrem_twitches(:,:,i),'omitnan');
    mean_matrix_amount_of_rem_twitches(i,:) = mean(matrix_amount_of_rem_twitches(:,:,i),'omitnan');
    mean_matrix_amount_of_nrem_sleep(i,:) = mean(matrix_amount_of_nrem_sleep(:,:,i),'omitnan');
    mean_matrix_amount_of_rem_sleep(i,:) = mean(matrix_amount_of_rem_sleep(:,:,i),'omitnan');
    mean_matrix_perc_of_slow_spindles(i,:) = mean(matrix_perc_of_slow_spindles(:,:,i),'omitnan');
    
end
figure, plotmeanandsem(mean_freq_per_mouse)
title('Spindle frequency')
figure, plot(mean_freq_per_mouse')
title('Spindle frequency')

% figure, plotmeanandsem(mean_cr_per_mouse)
% figure, plot(mean_cr_per_mouse')

figure, plotmeanandsem(mean_matrix_amount_of_nrem_spindles)
title('Amount of spindles per second of recording')
figure, plot(mean_matrix_amount_of_nrem_spindles')
title('Amount of spindles per second of recording')

figure, plotmeanandsem(mean_matrix_amount_of_nrem_twitches)
title('Amount of nrem twitches per second of recording')
figure, plot(mean_matrix_amount_of_nrem_twitches')
title('Amount of nrem twitches per second of recording')

figure, plotmeanandsem(mean_matrix_amount_of_rem_twitches)
title('Amount of rem twitches per second of recording')
figure, plot(mean_matrix_amount_of_rem_twitches')
title('Amount of rem twitches per second of recording')

figure, plotmeanandsem(mean_matrix_amount_of_nrem_sleep)
title('Amount of nrem sleep per second of recording')
figure, plot(mean_matrix_amount_of_nrem_sleep')
title('Amount of nrem sleep per second of recording')

figure, plotmeanandsem(mean_matrix_amount_of_rem_sleep)
title('Amount of rem sleep per second of recording')
figure, plot(mean_matrix_amount_of_rem_sleep')
title('Amount of rem sleep per second of recording')

figure, plotmeanandsem(mean_matrix_perc_of_slow_spindles)
title('Percentage of spindles <12 Hz')
figure, plot(mean_matrix_perc_of_slow_spindles')
title('Percentage of spindles <12 Hz')


%%
close all

all_amount_of_nrem_spindles = [data.amount_of_nrem_spindles];
all_amount_of_nrem_twitches = [data.amount_of_nrem_twitches];
all_amount_of_rem_twitches = [data.amount_of_rem_twitches];
all_amount_of_twitches = all_amount_of_nrem_twitches + all_amount_of_rem_twitches;
all_amount_of_nrem_sleep = [data.amount_of_nrem_sleep];
all_amount_of_rem_sleep = [data.amount_of_rem_sleep];
all_CR_perc_increase = [data.CR_perc_inc];
all_CR_percentages = [data.CR_perc];
all_spindle_freq_nrem = [data.spindle_freq_nrem];
all_CR_ampl = [data.CR_ampl];
all_CR_ampl_inc = [data.CR_ampl_inc];
session_number = [data.session];

figure
scatter(all_CR_perc_increase,all_amount_of_nrem_spindles)

figure
scatter(all_CR_perc_increase,all_amount_of_nrem_twitches)

figure
scatter(all_amount_of_nrem_spindles,all_amount_of_nrem_twitches)

figure
scatter(all_amount_of_rem_sleep,all_amount_of_rem_twitches)

figure
scatter(all_amount_of_nrem_sleep,all_amount_of_nrem_twitches)

figure
scatter(all_amount_of_nrem_sleep,all_amount_of_nrem_spindles)

figure
scatter(all_CR_percentages,all_amount_of_nrem_spindles)

figure
scatter(all_CR_percentages,all_amount_of_nrem_twitches)

figure
scatter(all_CR_percentages,all_amount_of_rem_twitches)

figure
scatter(all_CR_percentages,all_amount_of_twitches)

figure
scatter(session_number,all_amount_of_nrem_spindles)

figure
scatter(all_CR_ampl_inc,amount_of_spindles_with_twitches)

figure
scatter(amount_of_spindles_with_twitches,amount_of_twitches_with_spindles)

RR = corrcoef(all_CR_ampl_inc,all_amount_of_nrem_spindles)

%% compare correlation to random shuffling the data
var1 = amount_of_spindles_with_twitches;
var2 = amount_of_twitches_with_spindles;
numRand = 500;
clear RR_rand
RR = corrcoef(var1,var2);
RR_real  = RR(1,2);
for i=1:numRand 
    var1_rand = var1(randperm(length(var1)));
    var2_rand = var2(randperm(length(var2)));
    RR = corrcoef(var1_rand,var2_rand);
    RR_rand(i) = RR(1,2);
end

Z_score_RR = (RR_real-mean(RR_rand))/std(RR_rand)

%%

session_number = [data.session];
variabletoplot = all_CR_ampl_inc;
matrix = nan(length(unique(session_number)),length(variabletoplot));
for i=1:length(session_number)
    matrix(session_number(i),i) = variabletoplot(i);
end
boxplot_unpaired_sb(matrix)

%%
idx_to_del = [];
for i=1:length(data)
    if length(data(i).cb1) ~= length(data(i).M1)

        idx_to_del = [idx_to_del, i];
    end
end
data(idx_to_del) = [];
%%
all_sleep_scores = [];
for i=1:length(data)
all_sleep_scores= [all_sleep_scores, unique(data(i).sleep_scores)];
end
all_sleep_scores = unique(all_sleep_scores);


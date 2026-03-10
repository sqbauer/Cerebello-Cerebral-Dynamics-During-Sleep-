clearvars -except data 
clc
numRand = 10;
EDGES = -pi:(2*pi)/16:pi;

for i=1:length(data)
%     if i==20
%         continue
%     end
    disp(num2str(i))
[emg, eeg, cb, hip, fs] = giveSleepSignalsCathrinPaper(data,i);
emg = makeSleepSignalClean(emg,data(i).sleep_scores,0);
eeg = makeSleepSignalClean(eeg,data(i).sleep_scores,0);
cb = makeSleepSignalClean(cb,data(i).sleep_scores,0);

TwitchOutput = ExtractTwitchesFromEMG(emg,fs);
% TwitchOutput = ExtractSpindleEvents(cb,fs);

tv = createtimevector(eeg,fs);
sleep_scores = data(i).sleep_scores;
sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);
idxTwitches = TwitchOutput.idx_start;

Twitch_start_times = tv(idxTwitches);
sleep_scores(sleep_scores == "NREM1") = categorical("NREM2");

idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
% idx_to_del = [find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
% idx_to_del = [find(sleep_stage_twitches{i}=='NREM1'),find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
Twitch_start_times(idx_to_del) = [];
idxTwitches(idx_to_del) = [];

if length(Twitch_start_times) < 5
    continue
end

sleep_state_twitch = sleep_scores(idxTwitches);
idx_rem = find(sleep_state_twitch=='REM');
idx_nrem1 = find(sleep_state_twitch=='NREM1');
idx_nrem2 = find(sleep_state_twitch=='NREM2');
idx_nrem3 = find(sleep_state_twitch=='NREM3');
idx_wake = find(sleep_state_twitch=='Wake');

rect_emg = rectify(emg,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,rect_emg,tv,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,cb,tv,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,eeg,tv,fs);

signal = eeg;
signal = fillmissing(signal,"linear");
% signal = filter_staf(signal,fs,4,8,5);
phase_transform_signal = angle(hilbert(signal));
phase_of_twitch = phase_transform_signal(idxTwitches);

snippets = ExtractSnippetAroundEvent(Twitch_start_times,signal,tv,fs);

mean_snippet_rem(i,:) = getMeanLineValue(snippets,idx_rem);
mean_snippet_nrem1(i,:) = getMeanLineValue(snippets,idx_nrem1);
mean_snippet_nrem2(i,:) = getMeanLineValue(snippets,idx_nrem2);
mean_snippet_nrem3(i,:) = getMeanLineValue(snippets,idx_nrem3);
mean_snippet_wake(i,:) = getMeanLineValue(snippets,idx_wake);

phase_values(i,:) = hist(phase_of_twitch,EDGES);
for irand = 1:numRand
    disp(num2str(irand))
    isGood =0;
    whileCounter = 0;
    while isGood == 0 && whileCounter < 10
        whileCounter = whileCounter+ 1;
    randEvents = shuffle_events_sb(TwitchOutput.idx_start');
    Twitch_start_times = tv(randEvents);
    sleep_stage_twitches{i} = sleep_scores(randEvents);
    idxTwitches = randEvents;

    idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%     idx_to_del = [find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%     idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%     idx_to_del = [find(sleep_stage_twitches{i}=='NREM1'),find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
    Twitch_start_times(idx_to_del) = [];
    idxTwitches(idx_to_del) = [];
    if length(idxTwitches) > 10
        isGood = 1;
    end
    end
    phase_of_rand_twitch = phase_transform_signal(idxTwitches);
    phase_values_random_twitch(irand,:) = hist(phase_of_rand_twitch,EDGES);
end
    z_score_phase_of_twitch(i,:) = convert_to_z_score(phase_values(i,:),phase_values_random_twitch);
    mousenrs(i) = data(i).Mouse;
end

%%
close all
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_EMG';
mousenrs = [data.Mouse];
mousenrs = mousenrs(1:size(mean_snippet_wake,1));
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;
xvector = -.5:1/1000:.5;
saveFig = 0;
% ylimValues = [0 45];
ylimValues = [-80 120];
% ylimValues = [-2 2];
addLines = 1;

figure, plotmeanandsempermouse(mousenrs,mean_snippet_rem,xvector,color_rem,'REM',addLines); ylim(ylimValues)
if saveFig ==1; figName='Mean_signal_around_twitch_rem'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% figure, plotmeanandsempermouse(mousnrs,mean_snippet_nrem1,xvector,color_nrem1); ylim(ylimValues)
% if saveFig ==1; figName='Mean_signal_around_twitch_nrem1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure, plotmeanandsempermouse(mousenrs,mean_snippet_nrem2,xvector,color_nrem2,'NREM2',addLines); ylim(ylimValues)
if saveFig ==1; figName='Mean_signal_around_twitch_nrem2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure, plotmeanandsempermouse(mousenrs,mean_snippet_nrem3,xvector,color_nrem3,'NREM3',addLines); ylim(ylimValues)
if saveFig ==1; figName='Mean_signal_around_twitch_nrem3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% figure, plotmeanandsempermouse(mousnrs,mean_snippet_wake,xvector,color_wake); ylim(ylimValues)
% if saveFig ==1; figName='Mean_signal_around_twitch_wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

%% Get latencies with corresponding peak values

timeOfStim = 0;
n_std = 2;
timeToCheck = [0 0.1];

% REM
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_rem);
[latenciesrem, peakValuesrem] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% NREM2
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_nrem2);
[latenciesnrem2, peakValuesnrem2] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% NREM3
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_nrem3);
[latenciesnrem3, peakValuesnrem3] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% plot latencies
allLatencies(1,:) = latenciesrem-500;
allLatencies(2,:) = latenciesnrem2-500;
allLatencies(3,:) = latenciesnrem3-500;

figure
boxplot_sb(allLatencies);

% plot peak values
allPeakValues(1,:) = peakValuesrem;
allPeakValues(2,:) = peakValuesnrem2;
allPeakValues(3,:) = peakValuesnrem3;

figure
boxplot_sb(allPeakValues);

% scatter plot both values
figure
scatter(latenciesrem,peakValuesrem,'red','filled'); hold on
scatter(latenciesnrem2,peakValuesnrem2,'blue','filled')
scatter(latenciesnrem3,peakValuesnrem3,'green','filled')


%%
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Phase_lock_twitch\';
clc
close all
% mousnrs = [data.Mouse];
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;
saveFig = 1;

figure, 
imagesc(z_score_phase_of_twitch)
clim([-2 2])

figure
plotmeanandsempermouse(mousenrs,z_score_phase_of_twitch,EDGES,color_rem);

z_score_per_mouse = getMeanPerMouse(mousenrs,z_score_phase_of_twitch);
figure
imagesc(z_score_per_mouse)
clim([-2 2])
if saveFig ==1; figName='Imagesc_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure
[hh, mean_matrix, mean_minus, mean_plus] = plotmeanandsem(z_score_per_mouse,EDGES);
xlim([EDGES(1) EDGES(end)])
ylim([0 3])
if saveFig ==1; figName='Mean_and_sem_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure
polarplot_sb(mean(z_score_per_mouse)+1)
threshold_line = ones(1,length(EDGES))*1.5;
polarplot_sb_gray(threshold_line+1)
polarplot_sb_gray(mean_minus+1)
polarplot_sb_gray(mean_plus+1)

NLIM = 3;
xlim([-NLIM NLIM])
ylim([-NLIM NLIM])
if saveFig ==1; figName='Polarplot_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end


clearvars -except data 
clc
numRand = 200;
EDGES = -pi:(2*pi)/16:pi;
n_std_artifact = 50;
recLoc = 'MC'; % Options are: CB, HIP, MC, EMG

for i=1:length(data)
    disp(num2str(i))
[emg, eeg, cb, hip, fs] = giveSleepSignalsCathrinPaper(data,i);
emg = makeSleepSignalClean(emg,data(i).sleep_scores,0);
eeg = makeSleepSignalClean(eeg,data(i).sleep_scores,0);
cb = makeSleepSignalClean(cb,data(i).sleep_scores,0);

TwitchOutput = ExtractTwitchesFromEMG(emg,fs);
% TwitchOutput = ExtractSpindleEvents(eeg,fs);
% TwitchOutput = ExtractRippleEvents(eeg,fs,emg);

tv = createtimevector(eeg,fs);
sleep_scores = data(i).sleep_scores;
idxEvent = TwitchOutput.idx_start;
sleep_stage_twitches{i} = data(i).sleep_scores(idxEvent);
idxTwitches = idxEvent;

Twitch_start_times = tv(idxTwitches);
sleep_scores(sleep_scores == "NREM1") = categorical("NREM2");

idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
% idx_to_del = [find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
% idx_to_del = [find(sleep_stage_twitches{i}=='NREM1'),find(sleep_stage_twitches{i}=='NREM2'),find(sleep_stage_twitches{i}=='NREM3'),find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
Twitch_start_times(idx_to_del) = [];
idxTwitches(idx_to_del) = [];

if length(Twitch_start_times) < 5
    disp(['Too few events, continue to next iteration.'])
    disp(['Too few events, continue to next iteration.'])
    disp(['Too few events, continue to next iteration.'])
    disp(['Too few events, continue to next iteration.'])
    disp(['Too few events, continue to next iteration.'])
    continue
end

sleep_state_twitch = sleep_scores(idxTwitches);
idx_rem = find(sleep_state_twitch=='REM');
idx_nrem1 = find(sleep_state_twitch=='NREM1');
idx_nrem2 = find(sleep_state_twitch=='NREM2');
idx_nrem3 = find(sleep_state_twitch=='NREM3');
idx_wake = find(sleep_state_twitch=='Wake');
idx_nrem2 = sort([idx_nrem1,idx_nrem2]);

rect_emg = rectify(emg,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,rect_emg,tv,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,cb,tv,fs);
% snippets = ExtractSnippetAroundEvent(Twitch_start_times,eeg,tv,fs);

switch recLoc
    case 'MC'
        signal = eeg;
    case 'HIP'
        signal = hip;
    case 'CB'
        signal = cb;
    case 'EMG'
        signal = emg;
end

signal = filterArtifact(signal,n_std_artifact);

signal = fillmissing(signal,"linear");
% signal = filter_staf(signal,fs,4,8,5);
% signal = filter_staf(signal,fs,9,16,5);
phase_transform_signal = angle(hilbert(signal));
phase_of_twitch = phase_transform_signal(idxTwitches);
signal = filterArtifact(signal,n_std_artifact);

signal = normalize(signal);

[snippets,xvector] = ExtractSnippetAroundEvent(Twitch_start_times,signal,tv,fs);

mean_snippet_rem(i,:) = getMeanLineValue(snippets,idx_rem);
mean_snippet_nrem1(i,:) = getMeanLineValue(snippets,idx_nrem1);
mean_snippet_nrem2(i,:) = getMeanLineValue(snippets,idx_nrem2);
mean_snippet_nrem3(i,:) = getMeanLineValue(snippets,idx_nrem3);
mean_snippet_wake(i,:) = getMeanLineValue(snippets,idx_wake);

phase_values(i,:) = hist(phase_of_twitch,EDGES);

[onset_rem(i), trough_time_rem(i)] = get_statistics_snippet_sleep_paper(snippets,xvector,idx_rem);
[onset_nrem1(i), trough_time_nrem1(i)] = get_statistics_snippet_sleep_paper(snippets,xvector,idx_nrem1);
[onset_nrem2(i), trough_time_nrem2(i)] = get_statistics_snippet_sleep_paper(snippets,xvector,idx_nrem2);
[onset_nrem3(i), trough_time_nrem3(i)] = get_statistics_snippet_sleep_paper(snippets,xvector,idx_nrem3);
[onset_wake(i), trough_time_wake(i)] = get_statistics_snippet_sleep_paper(snippets,xvector,idx_wake);


for irand = 1:numRand
%     disp(num2str(irand))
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
switch recLoc
    case 'EMG'
%         folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_EMG';
        folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Twitch_snippets_EMG';
        msgCode = 5;
    case 'MC'
%         folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_MC';
        folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Twitch_snippets_MC';
        msgCode = 6;
    case 'HIP'
%         folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_HIP';
        folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Twitch_snippets_HIP';
        msgCode = 7;
    case 'CB'
%         folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_CB';
        folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Twitch_snippets_CB';
        msgCode = 8;
end
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_EMG';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_MC';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_CB';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Twitch_snippets_HIP';
saveFig = 0;

mousenrs = [data.Mouse];
mousenrs = mousenrs(1:size(mean_snippet_wake,1));
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;
xvector = -.5:1/1000:.5;
% ylimValues = [0 45];
% ylimValues = [-80 120];
ylimValues = [-1.5 1.5];
% ylimValues = [-2 2];
addLines = 0;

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

figure, plotmedianandiqrpermouse(mousenrs,mean_snippet_rem,xvector,color_rem,'REM',addLines); ylim(ylimValues)
if saveFig ==1; figName='Median_signal_around_twitch_rem'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% figure, plotmeanandsempermouse(mousnrs,mean_snippet_nrem1,xvector,color_nrem1); ylim(ylimValues)
% if saveFig ==1; figName='Mean_signal_around_twitch_nrem1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure, plotmedianandiqrpermouse(mousenrs,mean_snippet_nrem2,xvector,color_nrem2,'NREM2',addLines); ylim(ylimValues)
if saveFig ==1; figName='Median_signal_around_twitch_nrem2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

figure, plotmedianandiqrpermouse(mousenrs,mean_snippet_nrem3,xvector,color_nrem3,'NREM3',addLines); ylim(ylimValues)
if saveFig ==1; figName='Median_signal_around_twitch_nrem3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end


% Convert to mean per mouse
onset_rem_per_mouse = get_mean_per_mouse_sleep_paper(onset_rem,mousenrs);
onset_nrem1_per_mouse = get_mean_per_mouse_sleep_paper(onset_nrem1,mousenrs);
onset_nrem2_per_mouse = get_mean_per_mouse_sleep_paper(onset_nrem2,mousenrs);
onset_nrem3_per_mouse = get_mean_per_mouse_sleep_paper(onset_nrem3,mousenrs);
onset_wake_per_mouse = get_mean_per_mouse_sleep_paper(onset_wake,mousenrs);

trough_time_rem_per_mouse = get_mean_per_mouse_sleep_paper(trough_time_rem,mousenrs);
trough_time_nrem1_per_mouse = get_mean_per_mouse_sleep_paper(trough_time_nrem1,mousenrs);
trough_time_nrem2_per_mouse = get_mean_per_mouse_sleep_paper(trough_time_nrem2,mousenrs);
trough_time_nrem3_per_mouse = get_mean_per_mouse_sleep_paper(trough_time_nrem3,mousenrs);
trough_time_wake_per_mouse = get_mean_per_mouse_sleep_paper(trough_time_wake,mousenrs);

% % saveworkspace(folderPath);
if saveFig == 1
toggleSessionLog(folderPath, 1, msgCode);
disp(['Stats for <',recLoc,'>'])
disp_stat_sleep_paper(onset_rem_per_mouse,'Onset rem')
disp_stat_sleep_paper(trough_time_rem_per_mouse,'Trough rem')

disp_stat_sleep_paper(onset_nrem2_per_mouse,'Onset nrem2')
disp_stat_sleep_paper(trough_time_nrem2_per_mouse,'Trough nrem2')

disp_stat_sleep_paper(onset_nrem3_per_mouse,'Onset nrem2')
disp_stat_sleep_paper(trough_time_nrem3_per_mouse,'Trough nrem3')

toggleSessionLog(folderPath, 0, msgCode);
end

%% Get latencies with corresponding peak values
xvector = -.5:1/1000:.5;
timeOfStim = 0;
n_std = .05;
timeToCheck = [0 0.1];
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;

% REM
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_rem);
[latenciesrem, peakValuesrem, latenciestimerem] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% NREM2
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_nrem2);
[latenciesnrem2, peakValuesnrem2, latenciestimenrem2] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% NREM3
meanPerMouseMatrix = getMeanPerMouse(mousenrs,mean_snippet_nrem3);
[latenciesnrem3, peakValuesnrem3, latenciestimenrem3] = extractLatencies(meanPerMouseMatrix,xvector,timeOfStim,n_std,timeToCheck);

% plot latencies
allLatencies(1,:) = latenciesrem-500;
allLatencies(2,:) = latenciesnrem2-500;
allLatencies(3,:) = latenciesnrem3-500;

figure
boxplot_sb(allLatencies);
mean(allLatencies,2,'omitnan');
std(allLatencies,[],2,'omitnan');


% plot peak values
allPeakValues(1,:) = peakValuesrem;
allPeakValues(2,:) = peakValuesnrem2;
allPeakValues(3,:) = peakValuesnrem3;
mean(allPeakValues,2,'omitnan')
std(allPeakValues,[],2,'omitnan')

figure
boxplot_sb(allPeakValues);

% scatter plot both values
figure
scatter(latenciesrem,peakValuesrem,'MarkerFaceColor',color_rem,'MarkerEdgeColor',color_rem); hold on
scatter(latenciesnrem2,peakValuesnrem2,'MarkerFaceColor',color_nrem2,'MarkerEdgeColor',color_nrem2)
scatter(latenciesnrem3,peakValuesnrem3,'MarkerFaceColor',color_nrem3,'MarkerEdgeColor',color_nrem3)

toggleSessionLog(folderPath, true,1);
fprintf('%s\n',['Mean latency REM sleep <', num2str(mean(latenciestimerem)),'> and std <',num2str(std(latenciestimerem)),'> and sem <',num2str(std(latenciestimerem)./(sqrt(length(latenciestimerem)))),'>'])
fprintf('%s\n',['Mean latency NREM2 sleep <', num2str(mean(latenciestimenrem2)),'> and std <',num2str(std(latenciestimenrem2)),'> and sem <',num2str(std(latenciestimenrem2)./(sqrt(length(latenciestimenrem2)))),'>'])
fprintf('%s\n',['Mean latency NREM3 sleep <', num2str(mean(latenciestimenrem3)),'> and std <',num2str(std(latenciestimenrem3)),'> and sem <',num2str(std(latenciestimenrem3)./(sqrt(length(latenciestimenrem3)))),'>'])
toggleSessionLog(folderPath, false,1);

all_latencies(1,:) = latenciestimerem;
all_latencies(2,:) = latenciestimenrem2;
all_latencies(3,:) = latenciestimenrem3;

colorcodes_bar(1,:) = color_rem;
colorcodes_bar(2,:) = color_nrem2;
colorcodes_bar(3,:) = color_nrem3;

figure
bar_iqr_sb(all_latencies',colorcodes_bar)
if saveFig ==1; figName='Barplot_iqr_latencies'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

all_peakvalues(1,:) = peakValuesrem;
all_peakvalues(2,:) = peakValuesnrem2;
all_peakvalues(3,:) = peakValuesnrem3;

colorcodes_bar(1,:) = color_rem;
colorcodes_bar(2,:) = color_nrem2;
colorcodes_bar(3,:) = color_nrem3;

figure
bar_iqr_sb(all_peakvalues',colorcodes_bar)
if saveFig ==1; figName='Barplot_iqr_peakvalues'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% saveworkspace(folderPath);

%% plot phase locking in circular plot
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Phase_lock_twitch\';
clc
close all
% mousnrs = [data.Mouse];
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;

saveFig = 1;

fig = figure;
movegui(fig,"center") 
imagesc(z_score_phase_of_twitch)
clim([-2 2])

fig = figure;
movegui(fig,"center")
plotmeanandsempermouse(mousenrs,z_score_phase_of_twitch,EDGES,color_rem);

z_score_per_mouse = getMeanPerMouse(mousenrs,z_score_phase_of_twitch);
fig = figure;
movegui(fig,"center")
imagesc(z_score_per_mouse)
clim([-2 2])
if saveFig ==1; figName='Imagesc_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

fig = figure;
movegui(fig,"center")
[hh, mean_matrix, mean_minus, mean_plus] = plotmeanandsem(z_score_per_mouse,EDGES);
xlim([EDGES(1) EDGES(end)])
ylim([0 3])
if saveFig ==1; figName='Mean_and_sem_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

fig = figure;
movegui(fig,"center")
polarplot_sb(mean(z_score_per_mouse)+1)
threshold_line = ones(1,length(EDGES))*1.5;
polarplot_sb_gray(threshold_line+1)
polarplot_sb_gray(mean_minus+1)
polarplot_sb_gray(mean_plus+1)

NLIM = 4;
xlim([-NLIM NLIM])
ylim([-NLIM NLIM])
if saveFig ==1; figName='Polarplot_phase_lock_z_score'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% Get value of the peak phase and the value of the peak
[max_value, idx_max] = max(mean(z_score_per_mouse));
sem_z_score_per_mouse = std(z_score_per_mouse)./sqrt(size(z_score_per_mouse,1));
sem_z_score_per_mouse(idx_max);
angleMax = convertEdgesToAngle(EDGES,idx_max);

if saveFig == 1
toggleSessionLog(folderPath, true,2);
disp(['The phase with peak value is at <',angleMax ,'> and the mean value is <',num2str(mean(z_score_per_mouse(:,idx_max))),'> and sem is <', num2str(sem_z_score_per_mouse(idx_max)),'>']);
toggleSessionLog(folderPath, false,2);
end

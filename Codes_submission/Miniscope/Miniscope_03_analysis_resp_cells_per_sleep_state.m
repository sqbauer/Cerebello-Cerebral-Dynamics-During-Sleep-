%% Miniscope analysis with criteria for selecting only responsive cells
clearvars -except data eventStruct
close all
tic

% n_std = 1.5;
n_std = 0;
rem_transients = [];
nrem1_transients = [];
nrem2_transients = [];
nrem3_transients = [];
wake_transients = [];
n_sec = 1;
saveFig = 0;
allrespcounter = 0;
allcounter =0;

all_twitch_snippets = [];
all_twitch_snippets_rem = [];
all_twitch_snippets_nrem1 = [];
all_twitch_snippets_nrem2 = [];
all_twitch_snippets_nrem3 =  [];
all_twitch_snippets_wake = [];

psth_line_cell = [];
psth_line_cell_rem = [];
psth_line_cell_nrem1 = [];
psth_line_cell_nrem2 = [];
psth_line_cell_nrem3 = [];
psth_line_cell_wake = [];
in_norm = 0;

num_rand = 10;

for i=1:length(data)
    disp([num2str(i),' <',num2str(toc),'> seconds'])
    [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i);
    snippetSize = 2*n_sec*fs;
    xvector = -snippetSize/(2*fs):1/fs:snippetSize/(2*fs);
    idx_baseline = 50:450;
    idx_resp = round(length(xvector)/2-200):round(length(xvector)/2+200);
    

    sleep_scores(sleep_scores == "NREM1") = categorical("NREM2");

%     % Get twitch events
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,n_sec);
    TwitchTimes = tv(TwitchOutput.idx_start);
    fsSleepScores = (length(sleep_scores)/length(emg))*fs;
    idxTwitchSleepscores = round(TwitchTimes*fsSleepScores);
    idxTwitchSleepscores(idxTwitchSleepscores==0) = [];
    sleep_state_twitch = sleep_scores(idxTwitchSleepscores);
        
%     TwitchTimes = data(i).timeManualTwitch;
%     idx_start_twitch = round(TwitchTimes*fs);
%     sleep_state_twitch = sleep_scores(idx_start_twitch);
%     sleep_state_twitch2 = categorical(data(i).sleepStateManualTwitch)';

    SpindleOutput = ExtractSpindleEvents(mc,fs);
    TwitchTimes = tv(SpindleOutput.idxPeakOfEvents);
    sleep_state_twitch = sleep_scores(SpindleOutput.idxPeakOfEvents);

    if length(TwitchTimes) < 2
        disp(num2str(i))
        continue
    end

    idx_rem = find(sleep_state_twitch=='REM');
    idx_nrem1 = find(sleep_state_twitch=='NREM1');
    idx_nrem2 = find(sleep_state_twitch=='NREM2');
    idx_nrem3 = find(sleep_state_twitch=='NREM3');
    idx_wake = find(sleep_state_twitch=='Wake');
    
    rect_emg = rectify(normalize(smooth(fillmissing(emg,'constant',0))),fs);
    twitchSnippetSize = 2*n_sec*fs;
    twitch_snippets = ExtractSnippetAroundEvent(TwitchTimes,rect_emg,tv,twitchSnippetSize);

    

    counter = 0;
    clear cell_transients mean_cell_transients* cell_psth*
    for icell = 1:size(data(i).C_All_Resampled,1)
%         snippetSize = 2*n_sec*fs;
%         xvector = -snippetSize/(2*fs):1/fs:snippetSize/(2*fs);
%         cell_transient = data(i).C_All_Resampled(icell,:);
%         snippet_cell = ExtractSnippetAroundEvent(TwitchTimes,cell_transient,tv,snippetSize);

        
        % cell_transient = data(i).C_allReconstructed(icell,:); % used before
        % cell_transient = data(i).C_rawAllReconstructed(icell,:);
        % tv_transient = data(i).tvReconstructed;

        cell_transient = data(i).C_All_Resampled(icell,:);
        tv_transient = data(i).tvNew;
        sleep_scores = data(i).sleep_scores_new;
        
        fs2 = 1/median(diff(tv_transient)); 
        snippetSize = 2*n_sec*fs2;
        xvector = -snippetSize/(2*fs2):1/fs2:snippetSize/(2*fs2);

        mean_cell_transient = mean(cell_transient);
        std_cell_transient = std(cell_transient);
        [Ypk,Xpk,Wpk,Ppk] = findpeaks(cell_transient);
        peakTimes = tv_transient(Xpk);

        mc_spikes = mc(Xpk);
        idx_nan = isnan(mc_spikes);
        peakTimes(idx_nan) = [];
        Xpk(idx_nan) = [];

        sleep_state_spike = sleep_scores(Xpk);
        idx_rem_spikes = find(sleep_state_spike=='REM');
        idx_nrem1_spikes = find(sleep_state_spike=='NREM1');
        idx_nrem2_spikes = find(sleep_state_spike=='NREM2');
        idx_nrem3_spikes = find(sleep_state_spike=='NREM3');
        idx_wake_spikes = find(sleep_state_spike=='Wake');
        
        
        snippets_eeg = ExtractSnippetAroundEvent(peakTimes,mc,tv,2*fs);
        allcounter = allcounter+1;
        mean_eeg_spike_rem(allcounter,:) = getMeanLineValue(snippets_eeg,idx_rem_spikes);
        mean_eeg_spike_nrem1(allcounter,:) = getMeanLineValue(snippets_eeg,idx_nrem1_spikes);
        mean_eeg_spike_nrem2(allcounter,:) = getMeanLineValue(snippets_eeg,idx_nrem2_spikes);
        mean_eeg_spike_nrem3(allcounter,:) = getMeanLineValue(snippets_eeg,idx_nrem3_spikes);
        mean_eeg_spike_wake(allcounter,:) = getMeanLineValue(snippets_eeg,idx_wake_spikes);
        mousnrs_spikes(allcounter) = data(i).mouseNr;

%         cell_events = data(i).evReconstructed(icell,:);
%         cell_spikes = find(cell_events == 1);
%         cell_spike_times = data(i).tvReconstructed(cell_spikes);
%         cell_spike_times = peakTimes;
%         [psth_line_cell_, xvector_psth] = PETH_plot(TwitchTimes,cell_spike_times,n_sec,0,in_norm);
%         psth_line_cell = [psth_line_cell;psth_line_cell_];
%         psth_line_cell_rem = [psth_line_cell_rem;PETH_plot(TwitchTimes(idx_rem),cell_spike_times,n_sec,0,in_norm)];
%         psth_line_cell_nrem1 = [psth_line_cell_nrem1;PETH_plot(TwitchTimes(idx_nrem1),cell_spike_times,n_sec,0,in_norm)];
%         psth_line_cell_nrem2 = [psth_line_cell_nrem2;PETH_plot(TwitchTimes(idx_nrem2),cell_spike_times,n_sec,0,in_norm)];
%         psth_line_cell_nrem3 = [psth_line_cell_nrem3;PETH_plot(TwitchTimes(idx_nrem3),cell_spike_times,n_sec,0,in_norm)];
%         psth_line_cell_wake = [psth_line_cell_wake ;PETH_plot(TwitchTimes(idx_wake),cell_spike_times,n_sec,0,in_norm)];

       
        [snippet_cell,xvector] = ExtractSnippetAroundEvent(TwitchTimes,cell_transient,tv_transient,snippetSize);
        
        mean_snippet = mean(snippet_cell,'omitnan');
        idx_baseline = find(xvector>(-n_sec+0.1)&xvector<(-n_sec+0.5));
        idx_resp = find(xvector>-0.2 & xvector<0.2);
        baseline = mean(mean_snippet(idx_baseline));
        std_baseline = std(mean_snippet,'omitnan');

        resp = mean(mean_snippet(idx_resp));



        % if resp > baseline + n_std* std_baseline
            counter = counter + 1;
            allrespcounter = allrespcounter +1;
            cell_transients(counter,:) = cell_transient;
            mean_cell_transients(counter,:) = mean_snippet;

            mean_cell_transients_rem(counter,:) = getMeanLineValue(snippet_cell,idx_rem);
            mean_cell_transients_nrem1(counter,:) = getMeanLineValue(snippet_cell,idx_nrem1);
            mean_cell_transients_nrem2(counter,:) = getMeanLineValue(snippet_cell,idx_nrem2);
            mean_cell_transients_nrem3(counter,:) = getMeanLineValue(snippet_cell,idx_nrem3);
            mean_cell_transients_wake(counter,:) = getMeanLineValue(snippet_cell,idx_wake);

            mean_cell_transient_peak_time_rem(allrespcounter) = getPeakTime(snippet_cell,idx_rem);
            mean_cell_transient_peak_time_nrem1(allrespcounter) = getPeakTime(snippet_cell,idx_nrem1);
            mean_cell_transient_peak_time_nrem2(allrespcounter) = getPeakTime(snippet_cell,idx_nrem2);
            mean_cell_transient_peak_time_nrem3(allrespcounter) = getPeakTime(snippet_cell,idx_nrem3);
            mean_cell_transient_peak_time_wake(allrespcounter) = getPeakTime(snippet_cell,idx_wake);

%             rem_transients = [rem_transients; snippet_cell(idx_rem,:)];
%             nrem1_transients = [nrem1_transients; snippet_cell(idx_nrem1,:)];
%             nrem2_transients = [nrem2_transients; snippet_cell(idx_nrem2,:)];
%             nrem3_transients = [nrem3_transients; snippet_cell(idx_nrem3,:)];
%             wake_transients = [wake_transients;snippet_cell(idx_wake,:)];

            all_mean_cell_transients_rem(allrespcounter,:) = getMeanLineValue(snippet_cell,idx_rem);
            all_mean_cell_transients_nrem1(allrespcounter,:) = getMeanLineValue(snippet_cell,idx_nrem1);
            all_mean_cell_transients_nrem2(allrespcounter,:) = getMeanLineValue(snippet_cell,idx_nrem2);
            all_mean_cell_transients_nrem3(allrespcounter,:) = getMeanLineValue(snippet_cell,idx_nrem3);
            all_mean_cell_transients_wake(allrespcounter,:) = getMeanLineValue(snippet_cell,idx_wake);
            mouseCounter(allrespcounter) = data(i).mouseNr;

%             responsiveness(allrespcounter) = (resp-baseline)/n_std;
%             vecSpikeTimes = peakTimes;
%             matEventTimes = TwitchTimes;
%             [dblZetaP,sZETA,sRate,sLatencies] = zetatest(vecSpikeTimes,matEventTimes,20,100,0);
%             responsiveness_zeta(allrespcounter) = sZETA.dblZETA;
        % end

    end
    if counter > 1
    mean_of_resp_cells(i,:) = mean(mean_cell_transients);
    mean_of_resp_cells_rem(i,:) = mean(mean_cell_transients_rem,'omitnan');
    mean_of_resp_cells_nrem1(i,:) = mean(mean_cell_transients_nrem1,'omitnan');
    mean_of_resp_cells_nrem2(i,:) = mean(mean_cell_transients_nrem2,'omitnan');
    mean_of_resp_cells_nrem3(i,:) = mean(mean_cell_transients_nrem3,'omitnan');
    mean_of_resp_cells_wake(i,:) = mean(mean_cell_transients_wake,'omitnan');

%     mean_of_psth_rem(i,:) = mean(cell_psth_rem,'omitnan');
%     mean_of_psth_nrem1(i,:) = mean(cell_psth_nrem1,'omitnan');
%     mean_of_psth_nrem2(i,:) = mean(cell_psth_nrem2,'omitnan');
%     mean_of_psth_nrem3(i,:) = mean(cell_psth_nrem3,'omitnan');
%     mean_of_psth_wake(i,:) = mean(cell_psth_wake,'omitnan');
    
    end
    mean_twitch_snippets(i,:) = mean(twitch_snippets,'omitnan');
    mean_twitch_snippets_rem(i,:) = getMeanLineValue(twitch_snippets,idx_rem);
    mean_twitch_snippets_nrem1(i,:) = getMeanLineValue(twitch_snippets,idx_nrem1);
    mean_twitch_snippets_nrem2(i,:) = getMeanLineValue(twitch_snippets,idx_nrem2);
    mean_twitch_snippets_nrem3(i,:) = getMeanLineValue(twitch_snippets,idx_nrem3);
    mean_twitch_snippets_wake(i,:) = getMeanLineValue(twitch_snippets,idx_wake);
    
    all_twitch_snippets = [all_twitch_snippets;  twitch_snippets];
    all_twitch_snippets_rem = [all_twitch_snippets_rem;  twitch_snippets(idx_rem,:)];
    all_twitch_snippets_nrem1 = [all_twitch_snippets_nrem1;  twitch_snippets(idx_nrem1,:)];
    all_twitch_snippets_nrem2 = [all_twitch_snippets_nrem2;  twitch_snippets(idx_nrem2,:)];
    all_twitch_snippets_nrem3 = [all_twitch_snippets_nrem3;  twitch_snippets(idx_nrem3,:)];
    all_twitch_snippets_wake = [all_twitch_snippets_wake;  twitch_snippets(idx_wake,:)];
end


%%
close all
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_all_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_manually_detected_twitch_all_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_resp_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_manually_detected_twitch_resp_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_resp_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_resp_cells_with_imagesc';
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Calcium_transients_around_manually_detected_twitch_all_cells';

saveFig = 0;
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;

addLines = 0;
figure, plotmeanandsem(mean_of_resp_cells,xvector); 
if saveFig ==1; figName='Mean_of_mean_cells_all_states'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(mean_of_resp_cells_rem,xvector,color_rem,'REM',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(mean_of_resp_cells_nrem1,xvector,color_nrem1,'NREM1',addLines);
if saveFig ==1;figName='Mean_of_mean_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(mean_of_resp_cells_nrem2,xvector,color_nrem2,'NREM2',addLines);
if saveFig ==1;figName='Mean_of_mean_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(mean_of_resp_cells_nrem3,xvector,color_nrem3,'NREM3',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(mean_of_resp_cells_wake,xvector,color_wake,'Wake',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% saveFig =0;
% figure; plotmeanandstd(rem_transients,xvector,1,rand(1,3),'REM');
% if saveFig ==1;figName='Mean_of_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure; plotmeanandstd(nrem1_transients,xvector,1,rand(1,3),'NREM1');
% if saveFig ==1;figName='Mean_of_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure; plotmeanandstd(nrem2_transients,xvector,1,rand(1,3),'NREM2');
% if saveFig ==1;figName='Mean_of_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure; plotmeanandstd(nrem3_transients,xvector,1,rand(1,3),'NREM3');
% if saveFig ==1;figName='Mean_of_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure; plotmeanandstd(wake_transients,xvector,1,rand(1,3),'Wake');
% if saveFig ==1;figName='Mean_of_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

addLines = 0;
figure, plotmeanandsem(all_mean_cell_transients_rem,xvector,color_rem,'REM',addLines); ylim([2 9])
if saveFig ==1;figName='Mean_of_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(all_mean_cell_transients_nrem1,xvector,color_nrem1,'NREM1',addLines); ylim([2 9])
if saveFig ==1;figName='Mean_of_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(all_mean_cell_transients_nrem2,xvector,color_nrem2,'NREM2',addLines); ylim([2 9])
if saveFig ==1;figName='Mean_of_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(all_mean_cell_transients_nrem3,xvector,color_nrem3,'NREM3',addLines); ylim([2 9])
if saveFig ==1;figName='Mean_of_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsem(all_mean_cell_transients_wake,xvector,color_wake,'Wake',addLines); ylim([2 9])
if saveFig ==1;figName='Mean_of_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end


% figure, plotmeanandstd(psth_line_cell,xvector_psth,1); 
% if saveFig ==1;figName='PSTH_of_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure, plotmeanandstd(psth_line_cell_rem,xvector_psth,1,color_rem,'REM'); 
% if saveFig ==1;figName='PSTH_of_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure, plotmeanandstd(psth_line_cell_nrem1,xvector_psth,1,color_nrem1,'NREM1',addLines); 
% if saveFig ==1;figName='PSTH_of_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure, plotmeanandstd(psth_line_cell_nrem2,xvector_psth,1,color_nrem2,'NREM2',addLines); 
% if saveFig ==1;figName='PSTH_of_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure, plotmeanandstd(psth_line_cell_nrem3,xvector_psth,1,color_nrem3,'NREM3',addLines); 
% if saveFig ==1;figName='PSTH_of_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
% figure, plotmeanandstd(psth_line_cell_wake,xvector_psth,1,color_wake,'Wake',addLines); 
% if saveFig ==1;figName='PSTH_of_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

matrix = all_mean_cell_transients_rem;
mean_matrix = mean(matrix,2);
idx_good = find(~isnan(mean_matrix));
matrix = matrix(idx_good,:);
[~, idx_sorted] = sort(matrix(:,30),'descend');
figure, imagesc(matrix(idx_sorted,:),XData=xvector); clim([0 15])
figTitle = ['n = ',num2str(length(idx_good)), ' N = ', num2str(length(unique(mouseCounter(idx_good))))];
title(figTitle)
if saveFig ==1;figName='Imagesc_of_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

% matrix = all_mean_cell_transients_nrem1;
% mean_matrix = mean(matrix,2);
% idx_good = find(~isnan(mean_matrix));
% matrix = matrix(idx_good,:);
% [~, idx_sorted] = sort(matrix(:,30),'descend');
% figure, imagesc(matrix(idx_sorted,:),XData=xvector); clim([0 15])
% figTitle = ['n = ',num2str(length(idx_good)), ' N = ', num2str(length(unique(mouseCounter(idx_good))))];
% title(figTitle)
% if saveFig ==1;figName='Imagesc_of_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

matrix = all_mean_cell_transients_nrem2;
mean_matrix = mean(matrix,2);
idx_good = find(~isnan(mean_matrix));
matrix = matrix(idx_good,:);
[~, idx_sorted] = sort(matrix(:,30),'descend');
figure, imagesc(matrix(idx_sorted,:),XData=xvector); clim([0 15])
figTitle = ['n = ',num2str(length(idx_good)), ' N = ', num2str(length(unique(mouseCounter(idx_good))))];
title(figTitle)
if saveFig ==1;figName='Imagesc_of_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

matrix = all_mean_cell_transients_nrem3;
mean_matrix = mean(matrix,2);
idx_good = find(~isnan(mean_matrix));
matrix = matrix(idx_good,:);
[~, idx_sorted] = sort(matrix(:,30),'descend');
figure, imagesc(matrix(idx_sorted,:),XData=xvector); clim([0 15])
figTitle = ['n = ',num2str(length(idx_good)), ' N = ', num2str(length(unique(mouseCounter(idx_good))))];
title(figTitle)
if saveFig ==1;figName='Imagesc_of_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

matrix = all_mean_cell_transients_wake;
mean_matrix = mean(matrix,2);
idx_good = find(~isnan(mean_matrix));
matrix = matrix(idx_good,:);
[~, idx_sorted] = sort(matrix(:,30),'descend');
figure, imagesc(matrix(idx_sorted,:),XData=xvector); clim([0 15])
figTitle = ['n = ',num2str(length(idx_good)), ' N = ', num2str(length(unique(mouseCounter(idx_good))))];
title(figTitle)
if saveFig ==1;figName='Imagesc_of_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

%% get a mean per mouse
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_all_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_manually_detected_twitch_all_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_resp_cells';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_manually_detected_twitch_resp_cells';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Calcium_transients_around_twitch_resp_cells_with_imagesc';
saveFig = 0;
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;
mousenrs = [data.mouseNr];
mousenrs = mousenrs(1:size(mean_twitch_snippets,1));
addLines = 0;

figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells,xvector); 
if saveFig ==1; figName='Mean_of_mean_cells_all_states'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells_rem,xvector,color_rem,'REM',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_REM'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells_nrem1,xvector,color_nrem1,'NREM1',addLines);
if saveFig ==1;figName='Mean_of_mean_cells_NREM1'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells_nrem2,xvector,color_nrem2,'NREM2',addLines);
if saveFig ==1;figName='Mean_of_mean_cells_NREM2'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells_nrem3,xvector,color_nrem3,'NREM3',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_NREM3'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_of_resp_cells_wake,xvector,color_wake,'Wake',addLines); 
if saveFig ==1;figName='Mean_of_mean_cells_Wake'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

xvector2 = -1:1/1000:1;
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets,xvector2); ylim([0 1.6])
if saveFig ==1; figName='Mean_snippets_all_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets_rem,xvector2,color_rem,'REM',addLines); ylim([0 1.6])
if saveFig ==1;figName='Mean_snippets_REM_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets_nrem1,xvector2,color_nrem1,'NREM1',addLines);ylim([0 1.6])
if saveFig ==1;figName='Mean_snippets_NREM1_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets_nrem2,xvector2,color_nrem2,'NREM2',addLines);ylim([0 1.6])
if saveFig ==1;figName='Mean_snippets_NREM2_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets_nrem3,xvector2,color_nrem3,'NREM3',addLines); ylim([0 1.6])
if saveFig ==1;figName='Mean_snippets_NREM3_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
figure, plotmeanandsempermouse(mousenrs,mean_twitch_snippets_wake,xvector2,color_wake,'Wake',addLines); ylim([0 1.6])
if saveFig ==1;figName='Mean_snippets_Wake_twitches'; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end


%% plot average motor cortex signal around complex spike
color_rem = [103 69 118]./255;
color_nrem1 = [30 78 108]./255; 
color_nrem2 = [36 36 67]./255;
color_nrem3 = [115 40 40]./255;
color_wake = [255 0 0]./255;

figure
plotmeanandsem(mean_eeg_spike_rem)

figure
plotmeanandsem(mean_eeg_spike_nrem1)

figure
plotmeanandsem(mean_eeg_spike_nrem2)

figure
plotmeanandsem(mean_eeg_spike_nrem3)

xvector = -1:1/1000:1;
figure
plotmeanandsem(mean_eeg_spike_rem,xvector,color_rem,'REM')
plotmeanandsem(mean_eeg_spike_nrem1,xvector,color_nrem1,'NREM1')
plotmeanandsem(mean_eeg_spike_nrem2,xvector,color_nrem2,'NREM2')
plotmeanandsem(mean_eeg_spike_nrem3,xvector,color_nrem3,'NREM3')
plotmeanandsem(mean_eeg_spike_wake,xvector,color_wake,'Wake')


%%
close all
% figure, plotmeanandstd(all_twitch_snippets_wake)
figure, plotmeanandstd(all_twitch_snippets_rem,xvector2,1,color_rem,'REM')
plotmeanandstd(all_twitch_snippets_nrem1,xvector2,1,color_nrem1,'NREM1')
plotmeanandstd(all_twitch_snippets_nrem2,xvector2,1,color_nrem2,'NREM2')
plotmeanandstd(all_twitch_snippets_nrem3,xvector2,1,color_nrem3,'NREM3')

%%
clc
EDGES = 0:2:61;
boxplot_matrix(:,1) = mean_cell_transient_peak_time_nrem1;
boxplot_matrix(:,2) = mean_cell_transient_peak_time_nrem2;
boxplot_matrix(:,3) = mean_cell_transient_peak_time_nrem3;
boxplot_matrix(:,4) = mean_cell_transient_peak_time_rem;
boxplot_matrix(:,5) = mean_cell_transient_peak_time_wake;

boxplot_unpaired_sb(boxplot_matrix')



%%
figure
subplot(2,1,1)
plotmeanandstd(snippet_cell)

subplot(2,1,2)
plotmeanandstd(snippet_cell2)

%%
% mean_cell_transients_nrem1(counter,:) = 
% getMeanLineValue(snippet_cell,idx_nrem1);
getPeakTime(snippet_cell,idx_wake)
%% 
function meanLine = getMeanLineValue(matrix, idxToUse)
if length(idxToUse) > 1 
    meanLine = mean(matrix(idxToUse,:),'omitnan');
elseif length(idxToUse) == 0
    meanLine = nan(1,size(matrix,2));
else
%     disp('only 1')
    meanLine = matrix(idxToUse,:);
end
end

function peakTime = getPeakTime(matrix,idxToUse)
    meanLine = getMeanLineValue(matrix,idxToUse);
    [~, peakTime] = findpeaks(meanLine,"NPeaks",1,"SortStr","descend");
    if sum(isnan(meanLine)) == length(meanLine) || isempty(peakTime)
        peakTime = NaN;
    end
end

clear
startfresh
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_29_blocks.mat')
% 
% data(24:28) = [];
% data(1) = [];
% data(23) = [];
% data(1) = [];
load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_21_blocks.mat')



%% 
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 1;
xvector = -n_sec:1/data(1).fsNew:n_sec;
% itoplot = 4;
% idxtoplot = 1;
% itoplot = 5;
% idxtoplot = 1;
itoplot = 5;
idxtoplot = 1;
clear mean_*
clc
for i=itoplot %1:length(data)
    disp(num2str(i))
    % Get signals
    mc = data(i).MCNew;
    emg = data(i).EMGNew;
    
    miniscope = data(i).C_All_Resampled;
    if ~isempty(data(i).FrontNew)
        ref = data(i).FrontNew;
    elseif ~isempty(data(i).GroundNew)
        ref = data(i).GroundNew;
    elseif ~isempty(data(i).EyeNew)
        ref = data(i).EyeNew;
    end
    tv = data(i).tvNew;
    fs = data(i).fsNew;
    sleep_scores = data(i).sleep_scores_new;

    % subtract ref if this is not yet done (is based on whether there were
    % channels called Ch_XX or El_XX
    if data(i).RefSubtracted == 0 && ~isempty(ref)
        mc = mc-ref;
        emg = emg-ref;
    end

    
    
    % if emg has a nan value
    if sum(isnan(emg))> 100
        error('Too much NaN values in emg')
    end
    emg = fillmissing(emg,"nearest");
    rect_emg = rectify(emg,fs);

    % Create sum_miniscope vector
    sum_miniscope = (mean(miniscope,'omitnan'));
    if i==itoplot;[cwt_data_miniscope, f_cwt_miniscope] = spectrogram_cwt_sb(sum_miniscope,fs,[0 30],0.1); end

%     % Get spectrogram of eeg
%     [cwt_data_mc, f_cwt_mc] = spectrogram_cwt_sb(mc,fs,[0 30],0.1);


    % make signal clean
    emg = makeSleepSignalClean(emg,data(i).sleep_scores_new,0);
    mc = makeSleepSignalClean(mc,data(i).sleep_scores_new,0);
    
    % Extract events
    SpindleOutput = ExtractSpindleEvents(mc,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    
    if length(SpindleOutput.idx_start)> 2
    snippets_sum_miniscope_spindle = ExtractSnippetAroundEvent(tv(SpindleOutput.idxPeakOfEvents),sum_miniscope,tv,2*n_sec*fs);
    mean_snippets_sum_miniscope_spindle(i,:) = mean(snippets_sum_miniscope_spindle,'omitnan');
    end

    if length(TwitchOutput.idx_start)> 2
    snippets_sum_miniscope_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),sum_miniscope,tv,2*n_sec*fs);
    snippets_mc_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),mc,tv,2*n_sec*fs);
    mean_snippets_sum_miniscope_twitch(i,:) = mean(snippets_sum_miniscope_twitch,'omitnan');
    snippets_emg_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),rect_emg,tv,2*n_sec*fs);
    mean_snippets_emg_twitch(i,:) = mean(snippets_emg_twitch,'omitnan');
    end


    if i == itoplot
    figure(1)
    ax(1) = subplot(1,1,1);
    hold off
    plot(tv,rect_emg)

    figure(2)
    ax(2) = subplot(1,1,1);
    hold off
    plot(tv,sleep_scores)

    figure(3)
    ax(3) = subplot(1,1,1);
    hold off
    plot(tv,mc)

    figure(4)
    ax(4) = subplot(1,1,1);
    hold off
    imagesc(miniscope,xData =tv);
    clim([0 30])
    
    figure(5)
    ax(5) = subplot(1,1,1);
    hold off
    plot(tv,sum_miniscope)

%     figure(6)
%     ax(6) = subplot(1,1,1);
%     hold off
%     imagesc(cwt_data_miniscope,YData=f_cwt_miniscope,XData=tv)
%     clim([0 15])

    linkaxes(ax,'x')
%     xlim([tv(SpindleOutput.idx_start(idxtoplot))-2 tv(SpindleOutput.idx_start(idxtoplot))+2])
    mouseNr = data(i).mouseNr;
    labelName = data(i).labelName;
    end

end


%%
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Example_twitch_spindle_miniscope';
figure(1)
figName = ['Rect_emg_mouse_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(2)
figName = ['Sleep_state_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(3)
figName = ['Eeg_MC_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(4)
figName = ['Miniscope_imagesc_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(5)
figName = ['Sum_miniscope_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)


%%
close all

figure(10)
plotmeanandsem(mean_snippets_sum_miniscope_twitch,xvector)

figure(11)
imagesc(mean_snippets_sum_miniscope_twitch,XData=xvector)

figure(20)
plotmeanandsem(mean_snippets_sum_miniscope_spindle,xvector)

figure(21)
imagesc(mean_snippets_sum_miniscope_spindle,XData=xvector)

figure(30)
plotmeanandsem(mean_snippets_emg_twitch,xvector)

figure(31)
imagesc(mean_snippets_emg_twitch,XData=xvector)
clear
startfresh
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_29_blocks.mat')
% 
% data(24:28) = [];
% data(1) = [];
% data(23) = [];
% data(1) = [];
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_21_blocks.mat')
load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_20_blocks.mat')



%% 
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 5;
xvector = -n_sec:1/data(1).fsNew:n_sec;
% itoplot = 4;
% idxtoplot = 1;
% itoplot = 5;
% idxtoplot = 1;
itoplot = 1;
idxtoplot = 1;
clear mean_*
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Example_twitch_spindle_miniscope';
plotAll = 1;
clc
for i=1:length(data)
    clear ref
    disp(num2str(i))
    % Get signals
    [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i);

    size_of_snippet = 2*n_sec*fs;
    
    if sum(isnan(mc))>0 
        mc = fillmissing(mc,"nearest");
    end
    
    % if emg has a nan value
    if sum(isnan(emg))> 100
        warning('Too much NaN values in emg')
    end
    emg = fillmissing(emg,"nearest");
    rect_emg = rectify(emg,fs);

    % Create sum_miniscope vector
    sum_miniscope = (mean(miniscope,'omitnan'));

    % make signal clean
    emg = makeSleepSignalClean(emg,data(i).sleep_scores_new,0);
    mc = makeSleepSignalClean(mc,data(i).sleep_scores_new,0);
    
    % Extract events
    SpindleOutput = ExtractSpindleEvents(mc,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    RippleOutput = ExtractRippleEvents(mc,fs,emg);

    if length(SpindleOutput.idx_start)> 2
    snippets_sum_miniscope_spindle = ExtractSnippetAroundEvent(tv(SpindleOutput.idxPeakOfEvents),sum_miniscope,tv,size_of_snippet);
    mean_snippets_sum_miniscope_spindle(i,:) = mean(snippets_sum_miniscope_spindle,'omitnan');
    end

    if length(TwitchOutput.idx_start)> 2
    snippets_sum_miniscope_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),sum_miniscope,tv,size_of_snippet);
    snippets_mc_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),mc,tv,size_of_snippet);
    mean_snippets_sum_miniscope_twitch(i,:) = mean(snippets_sum_miniscope_twitch,'omitnan');
    snippets_emg_twitch = ExtractSnippetAroundEvent(tv(TwitchOutput.idx_start),rect_emg,tv,size_of_snippet);
    mean_snippets_emg_twitch(i,:) = mean(snippets_emg_twitch,'omitnan');
    end
    
    if length(RippleOutput.idx_start) > 2
        snippets_mc_ripple = ExtractSnippetAroundEvent(tv(RippleOutput.idx_start),mc,tv,size_of_snippet);
    end

    if i == itoplot || plotAll == 1

        figure(i)
        ax(1) = subplot(6,1,1);
        hold off
        plot(tv,mc)
        hold on
        % highlight spindles
        for is = 1:length(SpindleOutput.idx_start)
            idx = SpindleOutput.idx_event{is};
            plot(tv(idx),mc(idx),'r')
        end
        % highlight Ripples
        for is = 1:length(RippleOutput.idx_start)
            idx = RippleOutput.idx_event{is};
            plot(tv(idx),mc(idx),'k')
        end
    
        ax(2) = subplot(6,1,2);
        hold off
        plot(tv,rect_emg)
        hold on
        for is = 1:length(TwitchOutput.idx_start)
            idx = TwitchOutput.idx_event{is};
            plot(tv(idx),rect_emg(idx),'g')
        end

        ax(3) = subplot(6,1,[3 4]);
        hold off
        imagesc(miniscope,XData=tv)

        ax(4) = subplot(6,1,5);
        hold off
        plot(tv,sum_miniscope)

        ax(5) = subplot(6,1,6);
        hold off
        plot(tv, sleep_scores)

        linkaxes(ax,'x')
%     xlim([tv(SpindleOutput.idx_start(idxtoplot))-2 tv(SpindleOutput.idx_start(idxtoplot))+2])
    mouseNr = data(i).mouseNr;
    labelName = data(i).labelName;
    figName = ['All_signals_together_',num2str(mouseNr),'_labelname_',labelName];
    figPath = fullfile(folderPath,figName);
    MakeSuitableForIllustratorAndSaveFigure(figPath)
%     savefig(figPath);
    end

end


%%
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\Example_twitch_spindle_miniscope';
figure(i)
figName = ['All_signals_together_',num2str(mouseNr),'_labelname_',labelName];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)


%%
% close all

figure(10)
% plotmeanandsem(mean_snippets_sum_miniscope_twitch,xvector)
plotmedianandiqr(mean_snippets_sum_miniscope_twitch,xvector)

figure(11)
imagesc(mean_snippets_sum_miniscope_twitch,XData=xvector)

figure(20)
% plotmeanandsem(mean_snippets_sum_miniscope_spindle,xvector)
plotmedianandiqr(mean_snippets_sum_miniscope_spindle,xvector)

figure(21)
imagesc(mean_snippets_sum_miniscope_spindle,XData=xvector)

figure(30)
% plotmeanandsem(mean_snippets_emg_twitch,xvector)
plotmedianandiqr(mean_snippets_emg_twitch,xvector)

figure(31)
imagesc(mean_snippets_emg_twitch,XData=xvector)


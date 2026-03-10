
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsPerc';
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsPerc_20_sec';

for v = 1:size(PSTH_vars, 1)
varName = PSTH_vars{v, 1};
currentPSTH = eval(varName);
[idxResp, numResp , mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(currentPSTH,xvector);
allIdxResp{v} = idxResp;
allNumResp(v) = numResp;
allVarNames{v} = varName;
all_mean_psth_resp{i,v} = mean_psth_resp;
all_mean_psth_nonresp{i,v} = mean_psth_nonresp;
all_mean_psth_all{i,v} = mean_psth_all;
[~, all_max_psth_idx_resp(i,v)] = max(mean_psth_resp);
if  all_max_psth_idx_resp(i,v) == 1
    all_max_psth_idx_resp(i,v) = NaN;
end
all_mean_riging_time(i,v) = mean_rising_time;
all_mean_peak_time(i,v) = mean_peak_time;

end

maxIdx = size(currentPSTH,1);

labelsSpindle{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{1},allIdxResp{2},allIdxResp{3},'Spindle',maxIdx);
% figName = ['File_',data(i).abfFile,'_Spindle']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsSpindlenrem12{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{4},allIdxResp{5},allIdxResp{6},'Spindle NREM12',maxIdx);
% figName = ['File_',data(i).abfFile,'_Spindle_NREM12']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsSpindlenrem3{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{7},allIdxResp{8},allIdxResp{9},'Spindle NREM3',maxIdx);
% figName = ['File_',data(i).abfFile,'_Spindle_NREM3']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsTwitch{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{10},allIdxResp{11},allIdxResp{12},'Twitch',maxIdx);
% figName = ['File_',data(i).abfFile,'_Twitch']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsTwitchrem{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{13},allIdxResp{14},allIdxResp{15},'Twitch REM',maxIdx);
% figName = ['File_',data(i).abfFile,'_Twitch_REM']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsTwitchnrem12{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{16},allIdxResp{17},allIdxResp{18},'Twitch NREM12',maxIdx);
% figName = ['File_',data(i).abfFile,'_Twitch_NREM12']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsTwitchnrem3{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{19},allIdxResp{20},allIdxResp{21},'Twitch NREM3',maxIdx);
% figName = ['File_',data(i).abfFile,'_Twitch_NREM3']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsSpindleTwitch{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{22},allIdxResp{23},allIdxResp{24},'Spindle Twitch',maxIdx);
% figName = ['File_',data(i).abfFile,'_Spindle_Twitch']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
labelsTwitchSpindle{i} = plotVennDiagramOnsetOffsetPeak(allIdxResp{25},allIdxResp{26},allIdxResp{27},'Twitch Spindle',maxIdx);
% figName = ['File_',data(i).abfFile,'_Twitch_Spindle']; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName));
close all

% Add to save all figures
%%
[idxResp_wake, numResp , mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(PSTH_conv_startTwitchWake,xvector);
[idxResp_rem, numResp , mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(PSTH_conv_startTwREM,xvector);
[idxResp_nrem12, numResp , mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(PSTH_conv_startTwNREM12,xvector);
[idxResp_nrem3, numResp , mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(PSTH_conv_startTwNREM3,xvector);
idxResp_nrem = [idxResp_nrem12;idxResp_nrem3];
idxResp_nrem = unique(idxResp_nrem);

folderPath2 = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\VennDiagramsWake_REM_NREM';
save_fig = 0;

labelsWake_REM_NREM{i} = plotVennDiagramRemNremWake(idxResp_rem,idxResp_nrem,idxResp_wake,size(PSTH_conv_startTwitchWake,1));
figName = ['VennDiagram_Resp_Cells_Twitch_Wake_REM_NREM_recording_',data(i).labelName];
figPath = fullfile(folderPath2,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);
close

%%

function [idxResp, numResp, mean_psth_resp, mean_psth_nonresp, mean_psth_all, mean_rising_time, mean_peak_time] = findRespCells(PSTH_matrix,xvector)
lengthRow = size(PSTH_matrix,2);
halfRowIdx = round(lengthRow/2);
windowSize = lengthRow/20;
idxToSortFor = halfRowIdx-windowSize/2:halfRowIdx+windowSize/2;
idxToSortFor = round(idxToSortFor);

max_PSTH_matrix = max(PSTH_matrix(:,idxToSortFor),[],2);
idxResp = find(abs(max_PSTH_matrix) > 2);
numResp = length(idxResp);

if length(idxResp) == 1
    mean_psth_resp = PSTH_matrix(idxResp,:);
else
    mean_psth_resp = mean(PSTH_matrix(idxResp,:),'omitnan');
end

[mean_rising_time, mean_peak_time] = get_statistics_psth_sleep_paper_miniscope(PSTH_matrix(idxResp,:),xvector,idxToSortFor);

idxNonResp = 1:size(PSTH_matrix,1);
idxNonResp(idxResp) = [];
mean_psth_nonresp = mean(PSTH_matrix(idxNonResp,:),'omitnan');
mean_psth_all = mean(PSTH_matrix,'omitnan');
% figure, imagesc(PSTH_matrix(idxResp,:))
% figure, plotmeanandstd(PSTH_matrix(idxResp,:))
end
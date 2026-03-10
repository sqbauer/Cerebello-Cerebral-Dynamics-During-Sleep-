tic
clear 
% load('\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\Structures_Processed_All\structures_processed_CaImagingData_Sleep_2357_20Oct2020.mat')
load('\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\structures_processed_CaImagingData_3Nov2020.mat')
toc
%% Create data structure
data = struct;

% Add different structures into one structure
data = combineStructures(data,A1,1,'A1');
data = combineStructures(data,A2,1,'A2');

data = combineStructures(data,B1,2,'B1');
data = combineStructures(data,B2,2,'B2');
data = combineStructures(data,B3,2,'B3');

data = combineStructures(data,C1,3,'C1');
data = combineStructures(data,C2,3,'C2');
data = combineStructures(data,C3,3,'C3');

data = combineStructures(data,D,4,'D');

data = combineStructures(data,E1,5,'E1');
data = combineStructures(data,E2,5,'E2');
data = combineStructures(data,E3,5,'E3');
data = combineStructures(data,E4,5,'E4');
data = combineStructures(data,E5,5,'E5');
data = combineStructures(data,E6,5,'E6');
data = combineStructures(data,E7,5,'E7');

data = combineStructures(data,F1,6,'F1');
data = combineStructures(data,F2,6,'F2');
data = combineStructures(data,F3,6,'F3');
data = combineStructures(data,F4,6,'F4');
data = combineStructures(data,F5,6,'F5');

data = combineStructures(data,G1,7,'G1');
data = combineStructures(data,G2,7,'G2');

data = combineStructures(data,H1,8,'H1');
data = combineStructures(data,H2,8,'H2');
data = combineStructures(data,H3,8,'H3');
data = combineStructures(data,H4,8,'H4');
data = combineStructures(data,H5,8,'H5');

data = combineStructures(data,I,9,'I');
data(1) = [];
% clearvars -except data

%% Read excel and add abf filename to structure

excelTable = readtable('\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\Final_Sleep_Processed.xlsx');
excelStruct = table2struct(excelTable);

for i=1:length(data)
    labelFromData = data(i).labelName;
    for irow=1:size(excelStruct)
        labelFromExcel = excelStruct(irow).StructureLabel;
        if ~isempty(labelFromExcel) && contains(labelFromData,labelFromExcel)
            disp([labelFromData, ' - ', excelStruct(irow).ABF,'. i <',num2str(i),'>       irow <',num2str(irow),'>'])
            data(i).abfFile = excelStruct(irow).ABF;
            data(i).MicFile = excelStruct(irow).File;
            break
        end
    end
end

data(29).abfFile = 'Miniscope0020';
data(21).abfFile = 'Miniscope0016';
data(20).abfFile = 'Miniscope0013';
data(19).abfFile = 'Miniscope0012';
data(18).abfFile = 'Miniscope0009';
data(17).abfFile = 'Miniscope0006';

%% Add abf file to the data structure

folderPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\ABF';
conversionStruct = struct;
for i=1:length(data)
    abfPath = fullfile(folderPath,[data(i).abfFile,'.abf']);
    try
    [abfData, si, h] = Catabfload(abfPath);
    conversionStruct(i).Label = data(i).labelName;
    conversionStruct(i).abf = data(i).abfFile;
    for ichan = 1:length(h.recChNames)
        data(i).(replace(h.recChNames{ichan},' ','_')) = abfData(:,ichan);
        conversionStruct(i).(replace(h.recChNames{ichan},' ','_')) = 'x';
    end
    numPoints = length(abfData(:,1));
    recTime = h.recTime(2) -h.recTime(1);
    fs = numPoints/recTime;
    data(i).fs = fs;
    data(i).recTimeEeg = [h.recTime(1) h.recTime(2)];
    catch me
        disp(['Unable to load ',data(i).abfFile,'. Reason <', me.message,'>'])
        warning(me.message)
    end
end
%
excelPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\ConversionTable.xlsx';
conversionTable = struct2table(conversionStruct);
writetable(conversionTable,excelPath)

%% Read conversion excel and convert channel number into brain region in data structure

excelPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\ConversionTableFilled.xlsx';
excelTable = readtable(excelPath);
excelStruct = table2struct(excelTable);
fn = fieldnames(excelStruct);

for i=1:length(data)
    data(i).RefSubtracted = 0;
    for ifn = 3:length(fn)
        if ~isempty(excelStruct(i).(fn{ifn})) && ~contains(excelStruct(i).(fn{ifn}),'x')
%             disp(excelStruct(i).(fn{ifn}))
            data(i).(excelStruct(i).(fn{ifn})) = data(i).(fn{ifn});
            if contains(fn{ifn},'El_')
                data(i).RefSubtracted = data(i).RefSubtracted;
            elseif contains(fn{ifn},'Ch_')
                data(i).RefSubtracted = data(i).RefSubtracted + 1;
            end
        end
    end
end

%% Load raw NINscope data into structure

folderPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\RawMiniscopeData';

for i=1:length(data)
    miniscopeFileName = data(i).MicFile;
    if isfile(fullfile(folderPath,['results_',miniscopeFileName,'.mat']))
        fileNameToCheck =  fullfile(folderPath,['results_',miniscopeFileName,'.mat']);
    elseif isfile(fullfile(folderPath,['results_scope1_',miniscopeFileName,'.mat']))
        fileNameToCheck =  fullfile(folderPath,['results_scope1_',miniscopeFileName,'.mat']);
    elseif isfile(fullfile(folderPath,['results_scope2_',miniscopeFileName,'.mat']))
        fileNameToCheck =  fullfile(folderPath,['results_scope2_',miniscopeFileName,'.mat']);
    end
    try
    data(i).rawDataFile = fileNameToCheck;
    aa = load(fileNameToCheck);
    data(i).rawData = aa;
    data(i).C_rawAll = aa.results.C_raw;
    data(i).C_All = aa.results.C;
    clear fileNameToCheck aa
    catch
        data(i).rawDataFile = 'EMPTY';
        data(i).rawData = [];
        data(i).C_rawAll = [];
        data(i).C_All = [];
    end
end
%%
CreateSleepScoresVector
%% remove data to clear out workspace
clearvars -except data
% data = rmfield(data, {'startWake', 'endWake', 'startNREM1', 'endNREM1', 'startNREM2', 'endNREM2', 'startNREM3', 'endNREM3', 'startREM', 'endREM', 'startMiniscopeWake', 'endMiniscopeWake', 'evCWake', 'C_rawWake', 'C_Wake', 'C_Wake_Amps', 'startMiniscopeNREM2', 'endMiniscopeNREM2', 'evCNREM2', 'C_rawNREM2', 'C_NREM2', 'C_NREM2_Amps', 'startMiniscopeNREM3', 'endMiniscopeNREM3', 'evCNREM3', 'C_rawNREM3', 'C_NREM3', 'C_NREM3_Amps', 'startMiniscopeREM', 'endMiniscopeREM', 'evCREM', 'C_rawREM', 'C_REM', 'C_REM_Amps', 'wakeRates', 'wakeCoActRate', 'NREM2Rates', 'NREM2CoActRate', 'NREM3Rates', 'NREM3CoActRate', 'REMRates', 'REMCoActRate', 'NREM2CV2', 'NREM3CV2', 'REMCV2', 'wakeDists', 'NREM1Dists', 'NREM2Dists', 'NREM3Dists', 'REMDists', 'wakeNumDend', 'wakeNumDendPct', 'NREM1NumDend', 'NREM1NumDendPct', 'NREM2NumDend', 'NREM2NumDendPct', 'NREM3NumDend', 'NREM3NumDendPct', 'REMNumDend', 'REMNumDendPct', 'CoactsWake', 'CoactsNREM2', 'CoactsNREM3', 'CoactsREM', 'NREM2_dist', 'NREM2_ev', 'NREM3_dist', 'NREM3_ev', 'REM_dist', 'REM_ev', 'Wake_dist', 'Wake_ev', 'ConcatEvsNREM2', 'ConcatEvsNREM3', 'ConcatEvsREM', 'ConcatEvsWake', 'wakeCV2', 'startMiniscopeNREM1', 'endMiniscopeNREM1', 'evCNREM1', 'C_rawNREM1', 'C_NREM1', 'C_NREM1_Amps', 'NREM1Rates', 'NREM1CoActRate', 'CoactsNREM1', 'NREM1_dist', 'NREM1_ev', 'ConcatEvsNREM1', 'NREM1CV2'});
data = rmfield(data, {'IN_0', 'IN_1'});
data = rmfield(data, {'IN_2', 'IN_3', 'IN_4', 'An_A3', 'Ch_27', 'Ch_28', 'Ch_36', 'Ch_37', 'Ch_38', 'An_A1', 'An_A2', 'Ch_45', 'Ch_46', 'Ch_47', 'Ch_48', 'Ch_56', 'Ch_58', 'El_66', 'El_77', 'El_27', 'El_28', 'El_36', 'El_47', 'El_46', 'El_37', 'El_38', 'El_45', 'El_48', 'El_56'});
data([1, 24:28]) = [];
data([1, 23]) = [];

%% Interpolate miniscope data
clc
fsMiniscope = 30;
fsNew = 1000;
for i=1:length(data)
    disp(num2str(i))
    blockWave = data(i).Min;
    dif_blockWave = [0; diff(blockWave)];
    aa = find(dif_blockWave>1e6);
    threshold_crossings =[];
    threshold = mean(blockWave);
    for ii=2:length(blockWave)-1
        if blockWave(ii-1) <threshold && blockWave(ii) > threshold
            threshold_crossings = [threshold_crossings,ii];
        end
    end

    threshold_crossings2 =[];
    threshold = mean(blockWave);
    for ii=2:length(blockWave)-1
        if blockWave(ii-1) >threshold && blockWave(ii) < threshold
            threshold_crossings2 = [threshold_crossings2,ii];
        end
    end

    first_crossing = min([threshold_crossings, threshold_crossings2]);
    last_crossing = max([threshold_crossings, threshold_crossings2]);

%     figure
%     plot(blockWave)
%     hold on
% %     plot(threshold_crossings,blockWave(threshold_crossings),'rx')
% %     plot(threshold_crossings2,blockWave(threshold_crossings2),'rx')
% %     xline(threshold_crossings)
% %     xline(threshold_crossings2)
%     xline(first_crossing,'r')
%     xline(last_crossing,'r')
    
%     disp(['Blockwave crossings <',num2str(length(threshold_crossings) + length(threshold_crossings2)),'> - length Miniscope data <',num2str(length(data(i).sleep_scores)),'>']);
    
    sleep_scores = data(i).sleep_scores;
    for iii=1:size(data(i).C_All,1)
    if length(sleep_scores) < length(data(i).C_All(1,:))
        sleep_scores(length(sleep_scores):length(data(i).C_All(1,:))) = sleep_scores(end);
    elseif length(sleep_scores) > length(data(i).C_All(1,:))
        sleep_scores = data(i).sleep_scores(1:length(data(i).C_All(1,:)));
    end
    if iii==1
    [signal1New, signal2New, tvNew, signal2Temp,tvMiniscopeRaw, sleep_scores_new] = AlignMiniscopeDataWithEeg(data(i).MC,data(i).fs,data(i).C_All(iii,:),first_crossing,last_crossing,fsMiniscope,fsNew,sleep_scores);
    [~, signal2NewRaw, ~, ~,~, ~] = AlignMiniscopeDataWithEeg(data(i).MC,data(i).fs,data(i).C_rawAll(iii,:),first_crossing,last_crossing,fsMiniscope,fsNew,sleep_scores);
    else
    [signal1New, signal2New, tvNew, signal2Temp,tvMiniscopeRaw] = AlignMiniscopeDataWithEeg(data(i).MC,data(i).fs,data(i).C_All(iii,:),first_crossing,last_crossing,fsMiniscope,fsNew);
    [~, signal2NewRaw, ~, ~,~] = AlignMiniscopeDataWithEeg(data(i).MC,data(i).fs,data(i).C_rawAll(iii,:),first_crossing,last_crossing,fsMiniscope,fsNew);
    end

    C_All_Resampled(iii,:) = signal2New;
    C_rawAll_Resampled(iii,:) = signal2NewRaw;
    end

    try
   data(i).C_All_Resampled = C_All_Resampled;
   data(i).C_rawAll_Resampled = C_rawAll_Resampled;
   data(i).tvNew = tvNew;
   data(i).fsNew = fsNew;
   data(i).sleep_scores_new = sleep_scores_new;
   tv = createtimevector(data(i).MC,data(i).fs);
   data(i).tvMiniscopeRaw = tvMiniscopeRaw;
   data(i).sleep_scores = sleep_scores;
   data(i).MinScopeStartEndIdx = [first_crossing,last_crossing];

   data(i).MCNew = interp1(tv,data(i).MC,tvNew);
   if ~isempty(data(i).Min); data(i).MinNew = interp1(tv,data(i).Min,tvNew); end
   if ~isempty(data(i).Cb); data(i).CbNew = interp1(tv,data(i).Cb,tvNew); end
   if ~isempty(data(i).EMG); data(i).EMGNew = interp1(tv,data(i).EMG,tvNew); end
   if ~isempty(data(i).Eye); data(i).EyeNew = interp1(tv,data(i).Eye,tvNew); end
   if ~isempty(data(i).Front); data(i).FrontNew = interp1(tv,data(i).Front,tvNew); end
   if ~isempty(data(i).Hip); data(i).HipNew = interp1(tv,data(i).Hip,tvNew); end
   if ~isempty(data(i).Ground); data(i).GroundNew = interp1(tv,data(i).Ground,tvNew); end
   
    clear C_All_Resampled C_rawAll_Resampled
    catch
    end


end
% toc
%% Add tv for reconstructed data
clc
for i=1:length(data)
    MinNew = data(i).MinNew;
    tvOld = createtimevector(data(i).MC,data(i).fs);
    minStart = data(i).MinScopeStartEndIdx(1);
    minEnd = data(i).MinScopeStartEndIdx(2);
    startTime = tvOld(minStart);
    endTime = tvOld(minEnd);
    tvMinRaw = data(i).tvMiniscopeRaw;
    endTime = tvMinRaw(end);
    tvReconstructed = startTime:(endTime-startTime)/(length(data(i).C_allReconstructed(1,:))-1):endTime;
    fsReconstructed = round(1/(tvReconstructed(2)-tvReconstructed(1)));
    data(i).tvReconstructed = tvReconstructed;
    data(i).fsReconstructed = fsReconstructed;
    disp(num2str(fsReconstructed))
end




%% Change scoring
i = 5;
idx_to_change_sleep_score = find(tv>325 & tv<326);
data(i).sleep_scores_new(idx_to_change_sleep_score) = categorical("Unknown");

%% change scoring only in sleep_scores_new as that is now leading

for i=1:length(data)
    if data(i).labelName == 'E5'
        idx = 111511: 118930;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
    end

    if data(i).labelName == 'C1'
        idx = 303391:307158;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
    end

    if data(i).labelName == 'D'
        idx = 1:44000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 59000:62000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 81000:98000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 124000:136000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 173000:181000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 228000:257000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 446000:485000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 557000:571000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 726000:736000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 772000:780000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
        idx = 878000:881000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
    end

    if data(i).labelName == 'E1'
        idx = 63000:83000;
        data(i).sleep_scores_new(idx) = categorical("Unknown");
    end
end

%% Add twitch times manually extracted
folderPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\MovementTriggered-20240610T121515Z-001\MovementTriggered';
dirFolder = dir(folderPath);

for i=1:length(data)
    clear sleepStateTwitch twitchTimes
    foundFile =0;
    MicFile = data(i).MicFile;
    for ii = 1:length(dirFolder)
        if dirFolder(ii).isdir == 0
            fileName = dirFolder(ii).name;
            fileNameToCheck = replace(fileName,'_','');

            if contains(fileNameToCheck,MicFile)
                aa = readtable(fullfile(folderPath,fileName));
                sleepStateTwitch = table2array(aa(:,1));
                twitchTimes = table2array(aa(:,2));
                foundFile =1;
            end
        end
        continue
    end
    if foundFile == 1
    data(i).sleepStateManualTwitch = sleepStateTwitch;
    data(i).timeManualTwitch = twitchTimes;
    foundFile = 0;
    end
end


%% Add sleep scores from files
folderPath = '\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\Sleep_scores';
dirFolder = dir(folderPath);
clc

for i=1:length(data)
    clearvars -except data i dirFolder folderPath keep*
    MicFile = data(i).MicFile;
    for ii = 1:length(dirFolder)
        if dirFolder(ii).isdir == 0
            fileName = dirFolder(ii).name;
            fileNameToCheck = replace(fileName,'_','');

            if contains(fileNameToCheck,MicFile)
                filePath_scores = fullfile(folderPath,dirFolder(ii).name);
            end
        end
        continue
    end
    disp(filePath_scores)

    fs = data(i).fsNew;
    tv = createtimevector(data(i).MCNew,fs);
try
    scores_table = readtable(filePath_scores);
catch
    continue 
end
    scores_categorical = categorical;
    for it = 1:size(scores_table,1)
        try
        idx_start = round(table2array(scores_table(it,"epoch_start"))*fs);
        if idx_start == 0
            idx_start = 1;
        end
        idx_end = round(table2array(scores_table(it,"epoch_end"))*fs);
        idx_window = idx_start:idx_end;
        catch
            try
            idx_start = round(table2array(scores_table(it,"start"))*fs);
            if idx_start == 0
                idx_start = 1;
            end
            idx_end = round(table2array(scores_table(it,"xEnd"))*fs);
            idx_window = idx_start:idx_end;
            catch

            end

        end
        
        scores_categorical(idx_window) = categorical(table2array(scores_table(it,"stage")));
    end
    if length(scores_categorical) < length(tv)
    scores_categorical(length(scores_categorical):length(tv)) = categorical({'No score'});
    end
    if length(scores_categorical) > length(tv)
    scores_categorical = scores_categorical(1:length(tv));
    end
    
    % scores_categorical(length(data(i).MCNew)+1:end) = [];
    % scores_categorical(1:data(i).MinScopeStartEndIdx(1)) = categorical("No Miniscope");
    % scores_categorical(data(i).MinScopeStartEndIdx(2):end) = categorical("No Miniscope");
    
    data(i).sleep_scores = scores_categorical;
    data(i).sleep_scores_file = filePath_scores;
end

%% Functions | This part must be at the end
%% Functions | This part must be at the end
%% Functions | This part must be at the end
function data = combineStructures(data,structToAdd,mouseNr,labelName)
i = length(data)+1;
data(i).mouseNr = mouseNr;
data(i).labelName = labelName;
fn = fieldnames(structToAdd);
for ifn=1:length(fn)
    data(i).(fn{ifn}) = structToAdd.(fn{ifn});
end
end

function out = getVarName(var)
    out = inputname(1);
end
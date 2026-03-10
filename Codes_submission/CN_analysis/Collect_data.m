%% Create data structure for CN analysis Sleep paper. 
clear

%% Manually fill structure with date, cell number and recording number
c = 0;

c = c + 1;
data(c).cellnr = '1';
data(c).recnr = '905';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '1';
data(c).recnr = '906';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '1';
data(c).recnr = '907';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '2';
data(c).recnr = '902';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '2';
data(c).recnr = '903';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '3';
data(c).recnr = '905';
data(c).datestamp = '170808';

c = c + 1;
data(c).cellnr = '4';
data(c).recnr = '891';
data(c).datestamp = '170802';

c = c + 1;
data(c).cellnr = '4';
data(c).recnr = '892';
data(c).datestamp = '170802';

c = c + 1;
data(c).cellnr = '5';
data(c).recnr = '776';
data(c).datestamp = '170323';

c = c + 1;
data(c).cellnr = '5';
data(c).recnr = '777';
data(c).datestamp = '170323';

c = c + 1;
data(c).cellnr = '5';
data(c).recnr = '778';
data(c).datestamp = '170323';

c = c + 1;
data(c).cellnr = '6';
data(c).recnr = '792';
data(c).datestamp = '170228';

c = c + 1;
data(c).cellnr = '7';
data(c).recnr = '896';
data(c).datestamp = '170803';

c = c + 1;
data(c).cellnr = '7';
data(c).recnr = '897';
data(c).datestamp = '170803';

c = c + 1;
data(c).cellnr = '8';
data(c).recnr = '898';
data(c).datestamp = '170803';

c = c + 1;
data(c).cellnr = '8';
data(c).recnr = '899';
data(c).datestamp = '170803';

c = c + 1;
data(c).cellnr = '9';
data(c).recnr = '890';
data(c).datestamp = '170805';

c = c + 1;
data(c).cellnr = '9';
data(c).recnr = '891';
data(c).datestamp = '170805';

c = c + 1;
data(c).cellnr = '9';
data(c).recnr = '893';
data(c).datestamp = '170805';

c = c + 1;
data(c).cellnr = '9';
data(c).recnr = '897';
data(c).datestamp = '170805';

c = c + 1;
data(c).cellnr = '10';
data(c).recnr = '756';
data(c).datestamp = '170201';

c = c + 1;
data(c).cellnr = '10';
data(c).recnr = '757';
data(c).datestamp = '170201';

c = c + 1;
data(c).cellnr = '11';
data(c).recnr = '758';
data(c).datestamp = '170201';

c = c + 1;
data(c).cellnr = '12';
data(c).recnr = '760';
data(c).datestamp = '170201';

%% Get spike times from excel 

excelPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Cathrin extracellular\Extracel analysis spike times 140324c.xlsx';

sheets = sheetnames(excelPath);

loadedSheet = char();
for i=1:length(data)
    
    disp(num2str(i))
    
    sheetNameToLoad = data(i).datestamp;
    if ~contains(loadedSheet,sheetNameToLoad)
%     dataSheet = readtable(excelPath, 'Sheet', sheetNameToLoad,'Range', 'A1','UseExcel',true);
    dataSheet = readcell(excelPath, 'Sheet', sheetNameToLoad, 'DataRange', 'A1');
    loadedSheet = sheetNameToLoad;
    end
%%
    sheetStruct = cell2struct_default(dataSheet);
    
    fn = fieldnames(sheetStruct);
    spikeTimes = [];
    for ifn = 2:length(fn)
        if ismissing(sheetStruct(1).(fn{ifn}))
            continue
        end
        valueToCheck = sheetStruct(1).(fn{ifn});
        if contains(num2str(valueToCheck),char(data(i).recnr))
            disp('Found it')
            spikeTimes = [sheetStruct.(fn{ifn-1})]./1000; % Load spike times and convert to seconds
            break
        end
    end
    
    data(i).spikeTimes = spikeTimes;
end

%% Clean up NaN values in spike time series

for i=1:length(data)
    ss = data(i).spikeTimes;
    ss(isnan(ss)) = [];
    data(i).spikeTimes = ss;
end

%%
%%
%%
%% Load abf data into structure
clc
% mainFolder = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Cathrin extracellular\CN neurons';
mainFolder = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Cathrin extracellular';
dirmainFolder = dir(mainFolder);

for i=1:length(data)
    recnr = data(i).recnr;
    datestamp = data(i).datestamp;

    baseDir      = mainFolder;
    folderPattern = ['*',datestamp,'*'];      % folder must contain "session"
    filePattern   = ['*',recnr,'*W.abf'];     % file must contain "data" and end with .mat

    % Recursively search: any path/**/<folderPattern>/<filePattern>
    hits = dir(fullfile(baseDir, '**', folderPattern, '**', filePattern));

    if length(hits) == 1
        data(i).abfFilePath = fullfile(hits.folder,hits.name);
        [d,si,h] = Catabfload(data(i).abfFilePath);

         
        numPoints = size(d,1);
        recDur = h.recTime(2)-h.recTime(1);
        fs = round(numPoints/recDur);
        fsNew = 1000;
        clear dd
        for ii=1:size(d,2)
            dd(ii,:) = resample(d(:,ii),fsNew,fs);
        end

        data(i).d = dd;
        data(i).h = h;
        data(i).fs = fsNew;
    end
end


%% split up channels


for i=1:length(data)
h = data(i).h;
if isempty(h)
    continue
end
channels = h.recChNames;
for ic = 1:length(channels)
    data(i).(channels{ic}) = data(i).d(ic,:);
end
end

%% remove field d and empty rows
data = rmfield(data, 'd');
data([9, 12:14, 23]) = [];

%%
fn = fieldnames(data);

for i=1:length(data)

    for ifn = 1:length(fn)
        trace = data(i).(fn{ifn});
        if contains(fn{ifn},'El_36') && ~isempty(trace)
            ref = data(i).(fn{ifn});
            data(i).ref = ref;
            clear ref
        end
    end


    for ifn = 1:length(fn)
        trace = data(i).(fn{ifn});

        if contains(fn{ifn},'An_') && ~isempty(trace)
            celltrace = data(i).(fn{ifn});
            data(i).celltrace = celltrace;
            clear celltrace
        end

        if contains(fn{ifn},'Ch_27') && ~isempty(trace)
            eeg = data(i).(fn{ifn});
            data(i).eeg = eeg;
            clear eeg
        end

        if contains(fn{ifn},'Ch_28') && ~isempty(trace)
            eeg2 = data(i).(fn{ifn});
            data(i).eeg2 = eeg2;
            clear eeg2
        end

        if contains(fn{ifn},'Ch_66') && ~isempty(trace)
            emg = data(i).(fn{ifn});
            data(i).emg = emg;
            clear emg
        end

        if contains(fn{ifn},'Ch_37') && ~isempty(trace)
            emg = data(i).(fn{ifn});
            data(i).emg = emg;
            clear emg
        end

         if contains(fn{ifn},'Ch_77') && ~isempty(trace)
            emg2 = data(i).(fn{ifn});
            data(i).emg2 = emg2;
            clear emg2
        end

        if contains(fn{ifn},'Ch_38') && ~isempty(trace)
            emg2 = data(i).(fn{ifn});
            data(i).emg2 = emg2;
            clear emg2
        end

        if contains(fn{ifn},'El_27') && ~isempty(trace)
            eeg = data(i).(fn{ifn});
            data(i).eeg = eeg - data(i).ref;
            clear eeg
        end

        if contains(fn{ifn},'El_28') && ~isempty(trace)
            eeg2 = data(i).(fn{ifn});
            data(i).eeg2 = eeg2 - data(i).ref;
            clear eeg2
        end
        
        if contains(fn{ifn},'El_66') && ~isempty(trace)
            emg = data(i).(fn{ifn});
            data(i).emg = emg - data(i).ref;
            clear emg
        end

        if contains(fn{ifn},'El_77') && ~isempty(trace)
            emg2 = data(i).(fn{ifn});
            data(i).emg2 = emg2 - data(i).ref;
            clear emg2
        end


    end
end

%% delete fields with chan nrs
% data = rmfield(data, {'An_A3', 'Ch_27', 'Ch_28', 'Ch_46', 'Ch_47', 'Ch_48', 'Ch_37', 'Ch_38', 'An_A2', 'El_27', 'El_28', 'El_36', 'El_66', 'El_77', 'Ch_36', 'Ch_66', 'Ch_77'});

%% Get sleep scoring data

for i=1:length(data)
    abfPath = data(i).abfFilePath;
    folderPath = fileparts(abfPath);
    fs = data(i).fs;
    signal = data(i).celltrace;
    scores_csv = [];
    scores_xml = [];

    % Search for both patterns:
    csvFiles   = dir(fullfile(folderPath, '**', ['*',data(i).recnr,'*scores*.csv']));
    xmlFiles   = dir(fullfile(folderPath, '**', ['*',data(i).recnr,'*scores*.xml']));

    if length(csvFiles) == 1
        csvPath = fullfile(csvFiles.folder,csvFiles.name);
        scores_csv = getSleepScoreCategorical(csvPath,fs,signal);
    end

    if length(xmlFiles) == 1
        xmlPath = fullfile(xmlFiles.folder,xmlFiles.name);
        scores_xml = getSleepScoreCategorical(xmlPath,fs,signal);
    end
    
    if ~isempty(scores_csv)
        data(i).sleep_scores = scores_csv;
    elseif ~isempty(scores_xml)
        data(i).sleep_scores = scores_xml;
    end

end









function S = cell2struct_default(C)
    % Validate C
    if isempty(C)
        S = struct();
        return;
    end
    [m, n] = size(C);
    fields = arrayfun(@(k) sprintf('field%d', k), 1:n, ...
                      'UniformOutput', false);
    % Convert columns into struct fields
    S = cell2struct(C, fields, 2);
end


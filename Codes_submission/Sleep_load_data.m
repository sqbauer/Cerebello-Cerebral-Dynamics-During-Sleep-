%% Load sleep data and downsize it into a structure format
% clear 
close all
clc
tic
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Raw data - Extracellular sleep';
% folderDate{1} = '121107';
% folderDate{2} = '140806';
% folderDate{3} = '170125';
% folderDate{4} = '170126';
% folderDate{5} = '170201';
% folderDate{6} = '170228';
% folderDate{7} = '170322';
% folderDate{8} = '170323';
% folderDate{9} = '170324';
% folderDate{10} = '170412';
% folderDate{11} = '170413';

% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Cell data\';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Raw data - Electrode recordings\Non_reduced';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Backup_harde_schijf_29_08_2023\EBC sleep recordings\Structured folder';
% folderPath = 'F:\Analysis files';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\DraftDataSet';
fileList = dir(folderPath);
folderCounter = 0;
for i=1:length(fileList)
    if fileList(i).isdir == 1 && length(fileList(i).name) > 2
        folderCounter = folderCounter + 1;
        folderDate{folderCounter} = fileList(i).name;
    end
end

% folderDate{1} = 'Raw data - Electrode recordings';
% folderDate{1} = 'OneDrive_2_5-24-2023';
% folderDate{1} = '02-02-2017';

keep_subtractRef = false;
keep_refNum = 1;
keep_counter = 2;
keep_fs_new = 5000;
tic


for iFolder = 1:length(folderDate)
    folderPathTemp  = fullfile(folderPath,folderDate{iFolder},folderDate{iFolder});
    if ~isfolder(fullfile(folderPath,folderDate{iFolder},folderDate{iFolder})) && isfolder(fullfile(folderPath,folderDate{iFolder}))
        folderPathTemp = fullfile(folderPath,folderDate{iFolder});
    end

    folderList      = dir(folderPathTemp);

    for i=1:length(folderList)
        % Load data
        name = folderList(i).name;
        folderTemp = folderList(i).folder;
        %         scores_name = replace(name,'W.abf','W_scoresCC.xml');
%         scores_name = replace(name,'W.abf','W_scores.xml');
        scores_name = replace(name,'.abf','_reducedW_scores_Seb.xml');
        filePath_scores = fullfile(folderTemp,scores_name);
        
        % initialize ss and cs variable
        ss = [];
        cs = [];
        spikeFile = [];

        filePath = fullfile(folderTemp,name);
        disp(['Process: ',name])
        if contains(name,'.abf') %&& contains(name,'182701_31_1') %&& isfile(filePath_scores)
            disp(['Load: ',name])
            keep_counter = keep_counter + 1;
            data(keep_counter).date = folderDate{iFolder};
            data(keep_counter).name = name;
            data(keep_counter).filePath = filePath;
            
            % find .spi file
            for ii=1:length(folderList)
                if ii~=i && contains(folderList(ii).name,replace(name,'.abf','')) && contains(folderList(ii).name,'.spi')
                    try
                        data_temp = load(fullfile(folderTemp,folderList(ii).name),'-mat');
                        cs = data_temp.S.Tm(data_temp.S.NetId==2,6) ;
                        ss  = data_temp.S.Tm(data_temp.S.NetId==1,6) ;
                        spikeFile = folderList(ii).name;
                        ss(10)
%                         celltype = 'PC';
                    catch me
                        try
                        ss = data_temp.S.Tm(:,6);
                        catch
                            ss = [];
                        end
                        cs = [];
%                         celltype = 'CN';
                        spikeFile = folderList(ii).name;
                    end
                end
            end

%             Load data
            try
            [d, si, h] = Catabfload(filePath);
            catch
                continue
            end

%             preprocess data
            if keep_subtractRef
%                 subtract reference signal
                ref = d(:,keep_refNum);
                for ii=1:size(d,2)
                    d(:,ii) = d(:,ii)-ref;
                end
            end

            if (length(d(:,1))/(h.recTime(2)-h.recTime(1))) > keep_fs_new
% %                 resample to new sampling rate
%                 fs_new = 1000;
                fs = length(d(:,1))/(h.recTime(2)-h.recTime(1));
                time_vector = createtimevector(d(:,1),fs);
                xnew = h.recTime(1):1/keep_fs_new:h.recTime(2);
                for ii=1:size(d,2)
                    dd(:,ii) = resample(d(:,ii),1,round(fs/keep_fs_new));
                end
            else
                fs = length(d(:,1))/h.recTime(2);
                keep_fs_new = fs;
                time_vector = createtimevector(d(:,1),fs);
                xnew = h.recTime(1):1/keep_fs_new:h.recTime(2);
                for ii=1:size(d,2)
                    dd(:,ii) = d(:,ii);
                end
            end

%             add each channel to data structure
            for ichanName = 1:length(h.recChNames)
                channame = replace(h.recChNames{ichanName},' ','_');
                data(keep_counter).(channame) = dd(:,ichanName);
            end

            % try yo get the sleep scores if they are present
            try
                scores_table = readtable(filePath_scores);
                scores_categorical = categorical;
                for it = 1:size(scores_table,1)
                    idx_start = round(table2array(scores_table(it,"epoch_start"))*keep_fs_new);
                    if idx_start == 0
                        idx_start = 1;
                    end
                    idx_end = round(table2array(scores_table(it,"epoch_end"))*keep_fs_new);
                    idx_window = idx_start:idx_end;
                    scores_categorical(idx_window) = categorical(table2array(scores_table(it,"stage")));
                end
                scores_categorical(length(scores_categorical):length(xnew)) = categorical({'No score'});
            catch
%                 scores_categorical(1:length(xnew)) = categorical({'No score'});
                scores_categorical =[];
            end

            % add time vector and sleep scores
            if length(ss) == 0  
            data(keep_counter).time_vector = xnew(1:end-1);
            data(keep_counter).sleep_scores = scores_categorical;
            data(keep_counter).fs = keep_fs_new;
            data(keep_counter).h = h;
%             data(keep_counter).ss = ss;
%             data(keep_counter).cs = cs;
            data(keep_counter).spikeFile = spikeFile;
            data(keep_counter).Mouse = iFolder;
            
%             data(keep_counter).celltype = celltype; 
            disp('Added resampled data to structure')
            else
                data(keep_counter) = [];
                keep_counter =keep_counter -1;
            end
            error('stop')
            toc
            % clear variables to save memory
            clearvars -except data i* folder* keep*
            toc
        end
    end
end
% data = rmfield(data, {'El_27', 'El_28', 'El_36', 'El_66', 'El_77', 'El_63', 'El_72'});
%% Add sleep score indices
for i=1:length(data)
    sleep_stages = unique(data(i).sleep_scores);
    for istage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores(1:length(data(i).El_27)) == sleep_stages(istage));
        data(i).idx_sleep_stage.(replace(string(sleep_stages(istage)),' ','_')) = idx_sleep_stage;
    end
    data(i).time_vector = createtimevector(length(data(i).El_27),data(i).fs);
end
% add sleep_stage_score
for i=1:length(data)
    sleep_stage_score = nan(1,length(data(i).sleep_scores));
    sleep_stage_score((data(i).sleep_scores == "NREM1")) = -1;
    sleep_stage_score((data(i).sleep_scores == "NREM2")) = -2;
    sleep_stage_score((data(i).sleep_scores == "NREM3")) = -3;
    sleep_stage_score((data(i).sleep_scores == "REM")) = -4;
    sleep_stage_score((data(i).sleep_scores == "Wake")) = 0;

    data(i).sleep_stage_score = sleep_stage_score;
end
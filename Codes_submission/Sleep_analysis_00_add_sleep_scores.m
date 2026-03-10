%% % % % % add scores 
% data = data_new;
clearvars -except data
clc
for i=1:length(data)
    clearvars -except data i
    disp(num2str(i))
%     abfPath = data(i).filePath;
    abfPath = data(i).abfFilePath;
    
    filePath_scores = replace(abfPath,'.abf','_reducedW_scores_Seb.xml');
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores_Seb.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_reduced_1_scores_Seb.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores_Seb.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_reduced_1_scores.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_reduced_W_scores.xml');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','W_scores.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores_Seb.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_reduced_1_scores_Seb.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_scores_Seb.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','_reduced_1_scores.csv');
    end
    if ~isfile(filePath_scores)
        filePath_scores = replace(abfPath,'.abf','W_scores.xml');
    end
    
    fs = data(i).fs;
%     tv = createtimevector(data(i).time_vector,fs);
    tv = createtimevector(data(i).celltrace,fs);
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
    scores_categorical(length(data(i).time_vector)+1:end) = [];
    data(i).sleep_scores = scores_categorical;
    data(i).sleep_scores_file = filePath_scores;
end

%% Check if sleep score file is correct
for i=1:length(data)
    if length(data(i).sleep_scores_file) > 10 && ~contains(string(data(i).sleep_scores_file),data(i).name) && ~contains(string(data(i).sleep_scores_file),data(i).date)
        error('stop')
    end
end

%% Add sleep score indices
for i=1:length(data)
    sleep_stages = unique(data(i).sleep_scores);
    for istage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores(1:length(data(i).time_vector)) == sleep_stages(istage));
        data(i).idx_sleep_stage.(replace(string(sleep_stages(istage)),' ','_')) = idx_sleep_stage;
    end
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

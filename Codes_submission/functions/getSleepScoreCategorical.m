function scores_categorical = getSleepScoreCategorical(scoresPath,fs,signal)
tv = createtimevector(signal,fs);

try
    if contains(scoresPath,'.csv')
        scores_table = readtable(scoresPath);
    elseif contains(scoresPath,'.xml')
        SS = readstruct(scoresPath);
        scores_table = struct2table(SS.rater.stages.epoch);
    end
catch me
    warning('Error in reading table.')
    warning(me.message)
    return 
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
    scores_categorical(length(tv)+1:end) = [];
end
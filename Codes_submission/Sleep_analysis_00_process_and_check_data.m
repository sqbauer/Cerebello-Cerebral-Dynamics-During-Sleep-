%% sleep analysis - make sure the data is clean
clearvars -except data*
clc
fn = fieldnames(data);
% close all
fieldCounter = 1;
downSampleFactor = 10;
for i=1%:length(data)
    ref = [];
    ref = data(i).ref;
    ref_cb = [];
    ref_cb = data(i).ref_cb;
    ref_emg = [];
    ref_emg = data(i).ref_emg;
%     ref = filter_staf(ref,data(i).fs,0,100,5);
%     ref = notch_filter(ref,data(i).fs,50);
    time_vector = createtimevector(ref,data(i).fs);
    figure(1)
    hold off

    signal = data(i).emg;
    tv = createtimevector(signal,data(i).fs);
    sleep_scores = data(i).sleep_scores(1:length(signal));
    all_scores = unique(sleep_scores);
    zeros_to_plot = zeros(1,length(signal));

    for iss = 1:length(unique(sleep_scores))
        idxtoplot = find(sleep_scores == all_scores(iss));
        plot(tv(idxtoplot),zeros_to_plot(idxtoplot),'DisplayName',string(all_scores(iss)),'LineWidth',3);
        clear idxtoplot
        hold on
    end

    for ifn=1:length(fn)
        try
        if size(data(i).(fn{ifn}),1) > 1000 && ~contains(fn{ifn},'sleep') && ~contains(fn{ifn},'_') && ~contains(fn{ifn},'time') %&& ~contains(fn{ifn},'Pariet') 
            signal = data(i).(fn{ifn});
            if ~contains(fn{ifn},'emg') && ~contains(fn{ifn},'cb')  && ~contains(fn{ifn},'Parietal') && ~contains(fn{ifn},'Eye') 
                if ~isempty(ref)
                signal = signal - ref;
                end
                signal = notch_filter(signal,data(i).fs,50);
                signal = filter_staf(signal,data(i).fs,0.5,60,2);
            elseif  contains(fn{ifn},'cb') 
                if ~isempty(ref_cb)
                signal = signal - ref_cb;
                end
                signal = notch_filter(signal,data(i).fs,50);
                signal = filter_staf(signal,data(i).fs,0.5,60,2);
            elseif  contains(fn{ifn},'emg')
%                 signal = data(i).El_48;
                if ~isempty(ref_emg)
                    signal = signal - ref_emg;
                end
                signal = notch_filter(signal,data(i).fs,50);
%                 signal = filter_staf(signal,data(i).fs,300,0,2);
            else
                disp(fn{ifn})
            end
            signal = normalize(signal);
            signal = fillmissing(signal,"constant",0);
            signal = signal - 3*fieldCounter;
            tv = createtimevector(signal,data(i).fs);
%             resampled_signal = resample(signal,1,downSampleFactor);

%             signal(data(i).sleep_scores=='Movement') = nan;
%             signal(data(i).sleep_scores=='Undefined') = nan;
%             signal(data(i).sleep_scores=='Unknown') = nan;
%             signal(data(i).sleep_scores=='No score') = nan;
%             signal(data(i).sleep_scores=='Wake') = nan;
            
            

            plot(tv,signal,'DisplayName',replace(fn{ifn},'_',' '))
            hold on
            title(replace(data(i).name,'_',' '))
%             tv_new = createtimevector(resampled_signal,data(i).fs/downSampleFactor);
%             plot(tv_new,resampled_signal,'DisplayName',replace(fn{ifn},'_',' '))
%             hold on
            
%             all_signals(fieldCounter,:) = signal;
            
            fieldCounter = fieldCounter +1;
%             data_new(i).(fn{ifn}) = resampled_signal;
%             data_new(i).tv = tv_new;
%             break
        else
            data_new(i).(fn{ifn}) = data(i).(fn{ifn});
        end
        catch me
            disp(fn{ifn})
            warning(me.message)
        end
    end
    legend
end
% xlim([data(i).time_vector(end/2)-1 data(i).time_vector(end/2)+1])
% xlim([2811 2817]) 1
% xlim([2723 2728]) 
% xlim([1370 1378])
xlim([50 80])


for i=1:length(data_new)
    data_new(i).fs = data(i).fs/downSampleFactor;
end

%% % % % % add scores 
% data = data_new;
clc
for i=1:length(data)
    disp(num2str(i))
    abfPath = data(i).filePath;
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
    
    fs = data(i).fs;
    tv = createtimevector(data(i).M1,fs);
try
    scores_table = readtable(filePath_scores);
catch
    continue 
end
    scores_categorical = categorical;
    for it = 1:size(scores_table,1)
        idx_start = round(table2array(scores_table(it,"epoch_start"))*fs);
        if idx_start == 0
            idx_start = 1;
        end
        idx_end = round(table2array(scores_table(it,"epoch_end"))*fs);
        idx_window = idx_start:idx_end;
        
        scores_categorical(idx_window) = categorical(table2array(scores_table(it,"stage")));
    end
    if length(scores_categorical) < length(tv);
    scores_categorical(length(scores_categorical):length(tv)) = categorical({'No score'});
    end
    scores_categorical(length(data(i).emg)+1:end) = [];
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
        idx_sleep_stage = find(data(i).sleep_scores(1:length(data(i).Skin)) == sleep_stages(istage));
        data(i).idx_sleep_stage.(replace(string(sleep_stages(istage)),' ','_')) = idx_sleep_stage;
    end
    data(i).time_vector = createtimevector(length(data(i).Skin),data(i).fs);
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

%% check which rows do not have REM sleep

idx_to_del = [];
for i=1:length(data)
    if ~isfield(data(i).idx_sleep_stage,'REM')
        disp(num2str(i))
        idx_to_del = [idx_to_del, i];
    end
end
data(idx_to_del) = [];

%%
signal = data(i).(fn{ifn})-data(i).Eye;
% signal = data(i).(fn{ifn});
% signal = data(i).(fn{ifn})-data(i).Fi_37;
% signal = data(i).(fn{ifn})-data(i).Fi_58;
% signal = filter_staf(signal,data(i).fs,100,0,1);
% signal = notch_filter(signal,data(i).fs,50);
signal = normalize(signal);
signal = fillmissing(signal,"constant",0);
signal = signal - 5*fieldCounter;
fft_ps(signal(1:length(data(i).time_vector)),data(i).time_vector,1,data(i).fs);
xlim([1 250])

%%
diff_signal = diff(signal);
[threshold_detection, threshold_start_end] = getThresholdValues(signal,-3);

figure(2)
subplot(2,1,1)
plot(diff_signal)
hold on
plot(signal)
notch_filter
yline(threshold_detection)
yline(threshold_start_end)

subplot(2,1,2)
hist(diff_signal,100)

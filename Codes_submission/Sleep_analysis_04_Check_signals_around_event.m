% clearvars -except data*
tic
try
    data_all;
catch
    data_all = data;
end

% set up fixed varables
clc
close all
MinPeakDistance = .1;
twitch_n_std = 3;
n_sec = 4;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
clear sleep_stages
sleep_stages{1} = "NREM1";
sleep_stages{2} = "NREM2";
sleep_stages{3} = "NREM3";
sleep_stages{4} = "REM";
sleep_stages{5} = "Wake";
Mouse_nrs = unique([data_all.Mouse]);
rand_color(1,:) = [0 0.4470 0.7410];
rand_color(2,:) = [0.9290 0.6940 0.1250];
rand_color(3,:) = [0.4940 0.1840 0.5560];
rand_color(4,:) = [0.4660 0.6740 0.1880];
rand_color(5,:) = [0.3010 0.7450 0.9330];
rand_color(6,:) = [0.1 0.4470 0.7410];
rand_color(7,:) = [0.9290 0.6940 0.1250]/2;
rand_color(8,:) = [0.4940 0.1840 0.5560]/2;
rand_color(9,:) = [0.4660 0.6740 0.1880]/2;
rand_color(10,:) = [0.3010 0.7450 0.9330]/2;

psth_size = 501;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];
tic
for imouse = Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR idx mouse_counter psth_size sleep_stages spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* sum* total* median* NEG* POS* rand_color

    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1:length(data)
        toc
        mouse_counter = mouse_counter +1;
        fs = data(i).fs;
        windowSizeToCheck = 5*fs;

        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
        end
        
        if ~isempty(data(i).cb1) 
            if contains(data(i).ref_cb,'cb1')  
                cb = data(i).cb2;
            else
                cb = data(i).cb1;
            end
        else
            cb = data(i).cb2;
        end

        if ~isempty(data(i).ref_cb) && ~ismissing(data(i).ref_cb)
            cb = cb-data(i).(data(i).ref_cb);
        end
        
        hip = data(i).Hip;
        if ~isempty(data(i).ref)
            hip = hip-data(i).(data(i).ref);
        end

%         emg = emg(idxToUse);
%         eeg = eeg(idxToUse);
%         cb = cb(idxToUse);
%         hip = hip(idxToUse);

        sleep_scores = data(i).sleep_scores(1:length(eeg));
            emg((sleep_scores=="Movement")) = nan;
            emg((sleep_scores=="Unknown")) = nan;
            emg((sleep_scores=="Undefined")) = nan;
            emg((sleep_scores=="Wake")) = nan;
            eeg((sleep_scores=="Movement")) = nan;
            eeg((sleep_scores=="Unknown")) = nan;
            eeg((sleep_scores=="Undefined")) = nan;
            eeg((sleep_scores=="Wake")) = nan;
            cb((sleep_scores=="Movement")) = nan;
            cb((sleep_scores=="Unknown")) = nan;
            cb((sleep_scores=="Undefined")) = nan;
            cb((sleep_scores=="Wake")) = nan;
            hip((sleep_scores=="Movement")) = nan;
            hip((sleep_scores=="Unknown")) = nan;
            hip((sleep_scores=="Undefined")) = nan;
            hip((sleep_scores=="Wake")) = nan;

%         tv = data(i).time_vector(1:end-1);
        tv = createtimevector(emg,fs);

        SpindleOutput = ExtractSpindleEvents(eeg,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);

        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
        end
        if ~isempty(data(i).cb1) 
            if contains(data(i).ref_cb,'cb1')  
                cb = data(i).cb2;
            else
                cb = data(i).cb1;
            end
        else
            cb = data(i).cb2;
        end

        if ~isempty(data(i).ref_cb) && ~ismissing(data(i).ref_cb)
            cb = cb-data(i).(data(i).ref_cb);
        end
        hip = data(i).Hip;
        if ~isempty(data(i).ref)
            hip = hip-data(i).(data(i).ref);
        end
        
        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Twitch_start_times = tv(SpindleOutput2.idx_start)';
        %     data(i).Twitch_start_times = Twitch_start_times;
        %     data(i).Spindle_start_times = Spindle_start_times;

        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);

        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        Twitch_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        Spindle_start_times(idx_to_del) = [];

        % get changes in sleep stages as events, exclude events during movement
        % or when state is unclear
        sleep_stage_score = data(i).sleep_stage_score;
        diff_sleep_stage_score = diff(sleep_stage_score);
        abs_diff_sleep_stage_score = abs(diff_sleep_stage_score);
        idx_changes_in_sleep_state = find(abs_diff_sleep_stage_score>0);
        idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Movement") = [];
        idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Undefined") = [];
        idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Unknown") = [];
        idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="No score") = [];
        changes_in_sleep_state = tv(idx_changes_in_sleep_state);

        rect_emg = rectify(emg,fs);

        ampl_eeg = abs(hilbert(normalize(eeg)));
        ampl_cb = abs(hilbert(normalize(cb)));
        ampl_hip = abs(hilbert(normalize(hip)));
%         ampl_eeg = normalize(eeg);
%         ampl_cb = normalize(cb);
%         ampl_hip = normalize(hip);
%         ampl_eeg = eeg;
%         ampl_cb = cb;
%         ampl_hip = hip;

        tv = createtimevector(ampl_eeg,fs);

%         events = Twitch_start_times;
        events = Spindle_start_times;
        snippetLength = fs;
        xvector = -(snippetLength/2)/fs:1/fs:(snippetLength/2)/fs;

        if length(events) > 1
            snippets_eeg = ExtractSnippetAroundEvent(events,ampl_eeg,tv,snippetLength);
            snippets_cb  = ExtractSnippetAroundEvent(events,ampl_cb,tv,snippetLength);
            snippets_hip = ExtractSnippetAroundEvent(events,ampl_hip,tv,snippetLength);
            snippets_emg = ExtractSnippetAroundEvent(events,rect_emg,tv,snippetLength);

            figure(imouse)
            subplot(4,1,1)
            plotmeanandstd(snippets_emg,xvector,1,rand_color(1,:));
            title('Rectified EMG')

            subplot(4,1,2)
            plotmeanandstd(snippets_eeg,xvector,1,rand_color(2,:));
            title('EEG (M1)')

            subplot(4,1,3)
            plotmeanandstd(snippets_cb,xvector,1,rand_color(3,:));
            title('Cerebellum')

            subplot(4,1,4)
            plotmeanandstd(snippets_hip,xvector,1,rand_color(4,:));
            title('Hippocampus')

            mean_snippet_block_eeg(i,:) = mean(snippets_eeg,'omitnan');
            mean_snippet_block_cb(i,:) = mean(snippets_cb,'omitnan');
            mean_snippet_block_hip(i,:) = mean(snippets_hip,'omitnan');
            mean_snippet_block_emg(i,:) = mean(snippets_emg,'omitnan');

        else
            disp('Too little events')
            mean_snippet_block_eeg(i,:) = nan(1,length(xvector));
            mean_snippet_block_cb(i,:) = nan(1,length(xvector));
            mean_snippet_block_hip(i,:) = nan(1,length(xvector));
            mean_snippet_block_emg(i,:) = nan(1,length(xvector));
        end

    end
    mean_snippet_mouse_eeg(imouse,:) = mean(mean_snippet_block_eeg,'omitnan');
    mean_snippet_mouse_cb(imouse,:) = mean(mean_snippet_block_cb,'omitnan');
    mean_snippet_mouse_hip(imouse,:) = mean(mean_snippet_block_hip,'omitnan');
    mean_snippet_mouse_emg(imouse,:) = mean(mean_snippet_block_emg,'omitnan');

    figure(imouse)
    subplot(4,1,1)
    plotmeanandstd(mean_snippet_block_emg,xvector,1,'k');
    title('Rectified EMG')

    subplot(4,1,2)
    plotmeanandstd(mean_snippet_block_eeg,xvector,1,'k');
    title('EEG (M1)')

    subplot(4,1,3)
    plotmeanandstd(mean_snippet_block_cb,xvector,1,'k');
    title('Cerebellum')

    subplot(4,1,4)
    plotmeanandstd(mean_snippet_block_hip,xvector,1,'k');
    title('Hippocampus')

    clear mean_snippet_block*
end

figure(imouse+1)
subplot(4,1,1)
plotmeanandsem(mean_snippet_mouse_emg,xvector,rand_color(1,:));
title('Rectified EMG')

subplot(4,1,2)
plotmeanandsem(mean_snippet_mouse_eeg,xvector,rand_color(2,:));
title('EEG (M1)')

subplot(4,1,3)
plotmeanandsem(mean_snippet_mouse_cb,xvector,rand_color(3,:));
title('Cerebellum')

subplot(4,1,4)
plotmeanandsem(mean_snippet_mouse_hip,xvector,rand_color(4,:));
title('Hippocampus')

figure(imouse+2)
hold off
% plotmeanandsem(normalize(mean_snippet_mouse_emg,2),xvector,rand_color(1,:),'Rectified EMG');
plotmeanandsem(mean_snippet_mouse_eeg,xvector,rand_color(2,:),'EEG (M1)');
plotmeanandsem(mean_snippet_mouse_cb,xvector,rand_color(3,:),'Cerebellum');
plotmeanandsem(mean_snippet_mouse_hip,xvector,rand_color(4,:),'Hippocampus');
legend
data = data_all;

%
figure(imouse+3)
subplot(4,1,1)
hold off
plot(xvector,mean_snippet_mouse_emg','Color',rand_color(1,:))
subplot(4,1,2)
hold off
plot(xvector,mean_snippet_mouse_eeg','Color',rand_color(2,:))
subplot(4,1,3)
hold off
plot(xvector,mean_snippet_mouse_cb','Color',rand_color(3,:))
subplot(4,1,4)
hold off
plot(xvector,mean_snippet_mouse_hip','Color',rand_color(4,:))



%% prepare data structure for matrix of correlation
snippetLength = 2000;
for i=1:length(data)
    try
        emg = data(i).Ch_66;
        eeg = data(i).Ch_27;
        eeg2 = data(i).Ch_28;
    catch
        try
            emg = data(i).Fi_45;
            eeg = data(i).Fi_48;
            cb = data(i).Fi_57;
            hip = data(i).Fi_46;
            eeg(10);
        catch
            emg = data(i).El_45-data(i).El_37;
            eeg = data(i).El_48-data(i).El_37;
            cb = data(i).El_57-data(i).El_37;
            hip = data(i).El_46-data(i).El_37;
            twitch_n_std = 3;
        end
    end
    fs = data(i).fs;

    tv = data(i).time_vector(1:end-1);

    SpindleOutput = ExtractSpindleEvents(eeg,fs);
    %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    %     SpindleOutput = data(i).CheckedSpindles;
    %     TwitchOutput = data(i).CheckedTwitches;

    % get starting times
    Twitch_start_times = tv(TwitchOutput.idx_start)';
    Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
    %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
    %     Twitch_start_times = tv(SpindleOutput2.idx_start)';
    %     data(i).Twitch_start_times = Twitch_start_times;
    %     data(i).Spindle_start_times = Spindle_start_times;

    % store sleep stage of twitches and spindles
    sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
    sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);


    % only keep events during sleep
%     idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
    %     idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
%     Twitch_start_times(idx_to_del) = [];
%     idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
    %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
%     Spindle_start_times(idx_to_del) = [];


    rect_emg = rectify(emg,fs);
    %         ampl_eeg = abs(hilbert(normalize(eeg)));
    %         ampl_cb = abs(hilbert(normalize(cb)));
    %         ampl_hip = abs(hilbert(normalize(hip)));

    ampl_eeg = normalize(eeg);
    ampl_cb = normalize(cb);
    ampl_hip = normalize(hip);
    
    events = Twitch_start_times;
    snippets_eeg = ExtractSnippetAroundEvent(events,ampl_eeg,tv,snippetLength);
    snippets_cb = ExtractSnippetAroundEvent(events,ampl_cb,tv,snippetLength);
    snippets_hip = ExtractSnippetAroundEvent(events,ampl_hip,tv,snippetLength);
    snippets_emg = ExtractSnippetAroundEvent(events,rect_emg,tv,snippetLength);

    data(i).whisker = snippets_cb';
    data(i).spike = snippets_hip';
    
end
disp('Done')
%%
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures_with_signals_around_events_twitch_start_time_normalized_signal\';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures_with_signals_around_events_twitch_start_time_normalized_amplitude\';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures_with_signals_around_events_spindle_start_time_normalized_signal\';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Figures_with_signals_around_events_spindle_start_time_normalized_amplitude\';

for i=Mouse_nrs
    figure(i)
    filePath = fullfile(folderPath,['Mouse_nr_',num2str(i)]);
    MakeSuitableForIllustratorAndSaveFigure(filePath)
end

figure(i+1)
filePath = fullfile(folderPath,'Mean_and_sem_per_subplot');
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(i+2)
filePath = fullfile(folderPath,'Mean_and_sem_together');
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(i+3)
filePath = fullfile(folderPath,'Mean_of_all_mice');
MakeSuitableForIllustratorAndSaveFigure(filePath)

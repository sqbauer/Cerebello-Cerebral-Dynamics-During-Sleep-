%% analyze cell events and plot imagesc 
% Make sure you have the correct eventStruct from the other Miniscope_02_xx
% file. 
clearvars -except data eventStruct

tic
close all
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 2;
dblUseMaxDur = n_sec;
intResampNum = 50;
num_rand = intResampNum;
fn = fieldnames(eventStruct);
clear psth_struct
for ifn = 1:length(fn)
    clear mean_of_mean_snippets_c_around_twitch
for i=1:length(data)
    disp(num2str(i))
    toc
    [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i);

    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    eventTimes = tv(TwitchOutput.idx_start);
    sleep_state_twitch = sleep_scores(TwitchOutput.idx_start);
%     SpindleOutput = ExtractSpindleEvents(mc,fs);
%     TwitchTimes = tv(SpindleOutput.idxPeakOfEvents);

    cellEventTimes = eventStruct(i).(fn{ifn});
    durationMiniscope = data(i).tvReconstructed(end)-data(i).tvReconstructed(1);
    sleep_state = replace(fn{ifn},'cellEvents','');
    eventTimes = eventTimes(sleep_state_twitch == sleep_state);

    durationSleepState = length(find(sleep_scores == sleep_state))/fs;
    disp([sleep_state,'__',num2str(durationSleepState)])
    if length(eventTimes) > 5
    cell_with_snippets_c_around_twitch = ExtractSnippetAroundEvent(eventTimes,data(i).C_allReconstructed,data(i).tvReconstructed,data(i).fsReconstructed*n_sec*2);
    mean_snippets_c_around_twitch = GetMeanFromSnippetCell(cell_with_snippets_c_around_twitch);
    mean_of_mean = mean(mean_snippets_c_around_twitch,'omitnan');
    if  data(i).fsReconstructed == 45
        mean_of_mean = resample(mean_of_mean,30,45);
    end
    mean_of_mean_snippets_c_around_twitch(i,:) = mean_of_mean;
    end

    if length(cellEventTimes) > 5
        cellcounter = 0;
    for cellnr = 1:length(cellEventTimes)
        spikes = cellEventTimes{cellnr};
        freq(cellnr) = length(spikes)/durationSleepState;
        CV2_cell(cellnr) = mean(cv2(spikes),'omitnan');
        if length(spikes) > 5 && length(eventTimes) > 5
            try
                [dblZetaP,sZETA,sRate,sLatencies] = zetatest(spikes,eventTimes,dblUseMaxDur,intResampNum);
                if dblZetaP < 0.05
                    cellcounter = cellcounter + 1;
                    [psth_line, xvector] = PETH_plot(eventTimes,spikes,n_sec,0,1);
                    psth_line_per_cell(cellcounter,:) = psth_line;

%                     [z_score,psth_line, xvector] = peth_plot_with_randomize(TwitchTimes',spikes',n_sec,0,1,rand(1,3),num_rand);
%                     z_score_per_cell(cellcounter,:) = z_score;

                end
            catch 
            end
        end
    end
    if cellcounter > 0
        freq(freq==0) = nan;
        CV2_cell(CV2_cell==0) = nan;
    [~,idxSorted] = sort(mean(psth_line_per_cell(:,140:160),2));
    mean_psth_line_per_cell(i,:) = mean(psth_line_per_cell,'omitnan');
    
    psth_struct(i).(['PSTH_line_per_cell_',fn{ifn}]) = psth_line_per_cell;
    psth_struct(i).(['PSTH_mean_',fn{ifn}]) = mean_psth_line_per_cell(i,:);
    psth_struct(i).xvector = xvector;
    psth_struct(i).(['idxSorted_',fn{ifn}]) = idxSorted;
    psth_struct(i).(['CS_freq_',sleep_state]) = freq;
    psth_struct(i).(['CV2_',sleep_state]) = CV2_cell;
    psth_struct(i).(['mean_of_mean_snippets_c_around_twitch_',sleep_state]) = mean_of_mean_snippets_c_around_twitch(i,:);
    
%     psth_struct(i).(['Z_Score_per_cell_',fn{ifn}]) = z_score_per_cell;
%     psth_struct(i).(['Mean_Z_Score_',fn{ifn}]) = mean(z_score_per_cell,'omitnan');
    
%     mean_z_score_per_cell(i,:) = mean(z_score,'omitnan');
% 
%     figure(i)
%     ax(1) = subplot(8,1,[1:7]);
%     imagesc(psth_line_per_cell(idxSorted,:),xData=xvector)
% 
%     ax(2) = subplot(8,1,8);
%     plotmeanandstd(psth_line_per_cell,xvector,1)
% 
%     linkaxes(ax,'x')
%     xlim([xvector(1) xvector(end)])

    clear psth_line_per_cell psth_line idxSorted
    else
    
        try psth_struct(i).xvector = xvector; catch; end
    end
    end
end
end


%% Plot results per sleep state
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\02_analyze_event_times\Calcium_spikes_around_twitches_per_sleep_state';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\02_analyze_event_times\Calcium_spikes_around_spindles_per_sleep_state';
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
colorcode = rand_color;
close all
fn = fieldnames(psth_struct);
mouseNrs = [data.mouseNr];
saveFig = 0;
clear mean_psth_line_per_cell mean_z_score_per_cell mean_c_snippet

for ifn = 1:length(fn) 
    if contains(fn{ifn},'NREM1')
        iss = 1;
    elseif contains(fn{ifn},'NREM2')
        iss = 2;
    elseif contains(fn{ifn},'NREM3')
        iss = 3;
    elseif contains(fn{ifn},'REM')
        iss = 4;
    elseif contains(fn{ifn},'Wake')
        iss = 5;
    end

    if contains(fn{ifn},'PSTH_mean')
            xvector = psth_struct(i).xvector;

        for i=1:length(psth_struct)
            if ~isempty(psth_struct(i).(fn{ifn}))
            mean_psth_line_per_cell(i,:) = psth_struct(i).(fn{ifn});
            else
                mean_psth_line_per_cell(i,1:length(xvector)) = nan;
            end
        end
    xvector = psth_struct(i).xvector;

    mean_psth_line_per_mouse = makeAveragePerMouse(mean_psth_line_per_cell,mouseNrs);
    figure
    sleep_state = replace(fn{ifn},'PSTH_mean_cellEvents','');
    plotmeanandsem(mean_psth_line_per_mouse,xvector,colorcode(iss,:),sleep_state,1)
    title(sleep_state)
    figName = ['Mean_PSTH_per_mouse_around_twitches_with_n_sec_',num2str(n_sec),'_for_',sleep_state];
    figPath = fullfile(folderPath,figName);
    if saveFig == 1
        ylim([0 1])
        MakeSuitableForPptAndSaveFigure(figPath)
    end
    end

    if contains(fn{ifn},'Mean_Z_Score_')
        for i=1:length(psth_struct)
                xvector = psth_struct(i).xvector;

            if ~isempty(psth_struct(i).(fn{ifn}))
            mean_z_score_per_cell(i,:) = psth_struct(i).(fn{ifn});
            else
                mean_z_score_per_cell(i,1:length(xvector)) = nan;
            end
        end
    xvector = psth_struct(i).xvector;

    mean_z_score_per_mouse = makeAveragePerMouse(mean_z_score_per_cell,mouseNrs);
    figure
    sleep_state = replace(fn{ifn},'Mean_Z_Score_cellEvents','');
    plotmeanandsem(mean_z_score_per_mouse,xvector,colorcode(iss,:),sleep_state,1)
    title(sleep_state)
    figName = ['Mean_Z_score_per_mouse_around_twitches_with_n_sec_',num2str(n_sec),'_for_',sleep_state];
    figPath = fullfile(folderPath,figName);
    if saveFig == 1
        MakeSuitableForPptAndSaveFigure(figPath)
    end
    end

    if contains(fn{ifn},'mean_of_mean_')
        xvector = -(n_sec):1/(30):(n_sec);
        for i=1:length(psth_struct)
            if ~isempty(psth_struct(i).(fn{ifn}))
                mean_c_snippet(i,:) = psth_struct(i).(fn{ifn});
            else
                mean_c_snippet(i,1:length(xvector)) = nan;
            end
        end
        
        xvector = -(n_sec):1/(30):(n_sec);
        mean_c_snippet_per_mouse = makeAveragePerMouse(mean_c_snippet,mouseNrs);
        figure
        sleep_state = replace(fn{ifn},'mean_of_mean_snippets_c_around_twitch_','');
        plotmeanandsem(mean_c_snippet_per_mouse,xvector,colorcode(iss,:),sleep_state,1)
        title(sleep_state)
        figName = ['Mean_Ca_trace_per_mouse_around_twitches_with_n_sec_',num2str(n_sec),'_for_',sleep_state];
        figPath = fullfile(folderPath,figName);
        if saveFig == 1
            ylim([0 7])
            MakeSuitableForPptAndSaveFigure(figPath)
            
        end
    end
end




%% functions

function average_per_mouse = makeAveragePerMouse(matrix,mouseNrs)
unique_mouse_nrs = unique(mouseNrs);
average_per_mouse = zeros(length(unique_mouse_nrs),size(matrix,2));
    for i = 1:length(unique_mouse_nrs)
        idx_to_average = find(mouseNrs==unique_mouse_nrs(i));
        if length(idx_to_average) == 1
            average_per_mouse(i,:) = matrix(idx_to_average,:);
        else
            average_per_mouse(i,:) = mean(matrix(idx_to_average,:),'omitnan');
        end
    end
end
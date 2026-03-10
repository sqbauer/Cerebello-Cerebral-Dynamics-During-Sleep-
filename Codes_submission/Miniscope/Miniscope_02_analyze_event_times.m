%% Extract Individual events from data structure
% clear workspace
% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_20_blocks.mat')
clc
clearvars -except data

for i=1:length(data)
    clearvars -except data i eventStruct
%     figure
%     subplot(3,1,1)
%     pie(data(i).sleep_scores_new)
% 
%     subplot(3,1,2)
%     pie(data(i).sleep_scores)
% 
%     subplot(3,1,3)
%     pie(data(i).sleep_scoresReconstructed)

    try 
    tv = data(i).tvReconstructed;
    cellEventsNREM1 = {};
    cellEventsNREM2 = {};
    cellEventsNREM3 = {};
    cellEventsREM = {};
    cellEventsWake = {};
    

    for cellnr = 1:size(data(i).evReconstructed)
        evTrace = data(i).evReconstructed(cellnr,:);
        idxEvents = find(evTrace == 1);
        sleep_score_events = data(i).sleep_scoresReconstructed(idxEvents);
        eventTimes = tv(idxEvents);
        cellEvents{cellnr} = eventTimes;
        eventStates{cellnr} = sleep_score_events;
        
        unique_sleep_scores = unique(sleep_score_events);
        for ii=1:length(unique_sleep_scores)
            cellEvents_sleep_state = eventTimes(find(sleep_score_events==unique_sleep_scores(ii)));
            if contains(string(unique_sleep_scores(ii)),'NREM1')
                cellEventsNREM1{cellnr} = cellEvents_sleep_state;
            elseif contains(string(unique_sleep_scores(ii)),'NREM2')
                cellEventsNREM2{cellnr} = cellEvents_sleep_state;
            elseif contains(string(unique_sleep_scores(ii)),'NREM3')
                cellEventsNREM3{cellnr} = cellEvents_sleep_state;
            elseif contains(string(unique_sleep_scores(ii)),'REM')
                cellEventsREM{cellnr} = cellEvents_sleep_state;
            elseif contains(string(unique_sleep_scores(ii)),'Wake')
                cellEventsWake{cellnr} = cellEvents_sleep_state;
            end
        end
    end
    eventStruct(i).cellEvents = cellEvents;
    eventStruct(i).cellEventsNREM1 = cellEventsNREM1;
    eventStruct(i).cellEventsNREM2 = cellEventsNREM2;
    eventStruct(i).cellEventsNREM3 = cellEventsNREM3;
    eventStruct(i).cellEventsREM = cellEventsREM;
    eventStruct(i).cellEventsWake = cellEventsWake;
    
    catch me
        disp(me.message)
    end
end

%% analyze cell events and plot imagesc 

close all
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 2;
dblUseMaxDur = n_sec;
intResampNum = 50;
num_rand = intResampNum;
for i=1:length(data)
    [mc, emg, tv, fs, miniscope] = minscope_extract_sig(data,i);

    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    TwitchTimes = tv(TwitchOutput.idx_start);

%     SpindleOutput = ExtractSpindleEvents(mc,fs);
%     TwitchTimes = tv(SpindleOutput.idxPeakOfEvents);

    cellEventTimes = eventStruct(i).cellEvents;
    durationMiniscope = data(i).tvReconstructed(end)-data(i).tvReconstructed(1);
    
    if length(cellEventTimes) > 5
        cellcounter = 0;
    for cellnr = 1:length(cellEventTimes)
        spikes = cellEventTimes{cellnr};
        freq = length(spikes)/durationMiniscope;
        CV2_cell = cv2(spikes);
%         disp(['Frequency <',num2str(freq),'> and CV2 <',num2str(mean(CV2_cell,'omitnan')),'>']);

        if length(spikes) > 5 && length(TwitchTimes) > 5
            try
                [dblZetaP,sZETA,sRate,sLatencies] = zetatest(spikes,TwitchTimes,dblUseMaxDur,intResampNum);
                if dblZetaP < 0.05
                    cellcounter = cellcounter + 1;
                    [psth_line, xvector] = PETH_plot(TwitchTimes,spikes,n_sec,0,1);
%                     [z_score,psth_line, xvector] = peth_plot_with_randomize(TwitchTimes',spikes',n_sec,0,0,rand(1,3),num_rand);
%                     z_score_per_cell(cellcounter,:) = z_score;
                    psth_line_per_cell(cellcounter,:) = psth_line;

                end
            catch 
            end
        end
    end
    if cellcounter > 0
    eventStruct(i).psth_line_per_cell = psth_line_per_cell;
    eventStruct(i).xvector = xvector;
    [~,idxSorted] = sort(mean(psth_line_per_cell(:,140:160),2));
    eventStruct(i).idxSortedOnMeanAroundZero= idxSorted;
    mean_psth_line_per_cell(i,:) = mean(psth_line_per_cell,'omitnan');
    eventStruct(i).mean_psth_line_per_cell = mean_psth_line_per_cell(i,:);
    
%     mean_z_score_per_cell(i,:) = mean(z_score,'omitnan');

    figure(i)
    ax(1) = subplot(8,1,[1:7]);
    imagesc(psth_line_per_cell(idxSorted,:),xData=xvector)

    ax(2) = subplot(8,1,8);
    plotmeanandstd(psth_line_per_cell,xvector,1)

    linkaxes(ax,'x')
    xlim([xvector(1) xvector(end)])

    clear psth_line_per_cell psth_line idxSorted
    end
    end
end

%%
figure 
subplot(6,1,1:5)
imagesc(normalize(mean_psth_line_per_cell,2),xData=xvector)

subplot(6,1,6)
% plotmeanandstd(normalize(mean_psth_line_per_cell,2),xvector,1)
plotmeanandstd(mean_psth_line_per_cell,xvector,1)


%% Save figures 
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\02_analyze_event_times\Calcium_spikes_around_twitches';
for i=1:length(data)
    figName = ['Imagesc_with_mean_spikes_around_twitch_for_',data(i).labelName,'_mouse_nr_',num2str(data(i).mouseNr)];
    figPath = fullfile(folderPath,figName);
    figure(i)
    MakeSuitableForIllustratorAndSaveFigure(figPath);
end

% clearvars -except data
% close all
tic
clc
Spindle_Low = 11;
Spindle_High = 16;
MinSpindleLength = 0.5;
n_std = 3;
twitch_n_std = 5;
MinSpindleDistance = 2; % in seconds
windowLength = 2;
i_to_plot = 5;
for i=1:length(data)
    toc
    disp(num2str(i))
    fs = data(i).fs;
    EEGValues = normalize(data(i).Ch_27);
%     sleep_scores = data(i).sleep_scores(1:length(EEGValues));
%     EEGValues(sleep_scores == "Wake" | sleep_scores == "No score") = [];
    EEGTimes = createtimevector(EEGValues,fs);
    EEGValuesResampled = resample(EEGValues,40,fs);
    fs_new = 40;
    EEGTimesResampled = createtimevector(EEGValuesResampled,fs_new);
    emg  = data(i).Ch_77;
    rect_emg = rectify(emg,fs);
    smoothed_rect_emg = smooth(rect_emg,50);

    [cwt_data, f_cwt]= cwt(EEGValues,fs,'FrequencyLimits',[Spindle_Low Spindle_High],'VoicesPerOctave',20);
    cwt_data = abs(cwt_data);
    mean_cwt_data = mean(cwt_data);
%     mean_cwt_data = abs(hilbert(filter_staf(EEGValues,fs,Spindle_Low,Spindle_High,5)));
    baseline_cwt_data = mean(mean_cwt_data);
    std_cwt_data = std(mean_cwt_data);
    threshold_cwt_data = baseline_cwt_data + n_std*std_cwt_data;
    threshold_cwt_data_start_end = baseline_cwt_data + std_cwt_data;
    [~, idx_spindle, width_spindle] = findpeaks(mean_cwt_data,"MinPeakHeight",threshold_cwt_data,"SortStr","descend","MinPeakDistance",MinSpindleDistance*fs);
    sleep_stage_at_idx_spindle = data(i).sleep_scores(idx_spindle);
    idx_to_delete = find(sleep_stage_at_idx_spindle == 'Wake' | sleep_stage_at_idx_spindle == 'No score' );
    idx_spindle(idx_to_delete) = [];
    spindle_times = EEGTimes(idx_spindle);
    all_spindle_idx = [];
    for ispindle = 1:length(spindle_times)
        counter = 1;
        idx_to_check = idx_spindle(ispindle)-counter;
        while mean_cwt_data(idx_to_check) > threshold_cwt_data || sum(mean_cwt_data(idx_to_check-(windowLength*fs):idx_to_check-1)>threshold_cwt_data) > 0
            counter = counter + 1;
            idx_to_check = idx_spindle(ispindle)-counter;
            if idx_to_check(end) -(windowLength*fs)< 1
                break
            end
        end
        idx_temp_start = idx_spindle(ispindle)-counter;
        counter = 1;
        idx_to_check = idx_spindle(ispindle)-counter;
        while mean_cwt_data(idx_to_check) > threshold_cwt_data || sum(mean_cwt_data(idx_to_check+1:idx_to_check+(windowLength*fs))>threshold_cwt_data) > 0
            counter = counter + 1;
            idx_to_check = idx_spindle(ispindle)+counter;
            if idx_to_check(end)+(windowLength*fs) > length(mean_cwt_data)
                break
            end
        end
        idx_temp_end = idx_spindle(ispindle)+counter;
        clear idx_temp
        idx_temp = idx_temp_start:idx_temp_end;
        all_spindle_idx = [all_spindle_idx, idx_temp];
        spindle_start_times(ispindle) = EEGTimes(idx_temp_start);
        spindle_end_times(ispindle) = EEGTimes(idx_temp_end);
        spindle_idx_start(ispindle) = idx_temp_start;
        spindle_idx_end(ispindle) = idx_temp_end;
        length_spindle(ispindle) = length(idx_temp);
        pks_up = findpeaks(mean_cwt_data(idx_temp));
        pks_down = findpeaks(-mean_cwt_data(idx_temp));
        numcycles(ispindle) = (length(pks_up) +length(pks_down))/2;
    end
    
    [spindle_start_times, idx_unique] = unique(spindle_start_times);
    spindle_idx_start = spindle_idx_start(idx_unique);
    spindle_idx_end = spindle_idx_end(idx_unique);
    length_spindle = length_spindle(idx_unique);
    spindle_end_times = spindle_end_times(idx_unique);
    numcycles = numcycles(idx_unique);

%     ss = data(i).ss;
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,2*fs,twitch_n_std);
    idx_twitches = TwitchOutput.idx_start;
    twitch_times = EEGTimes(idx_twitches);

    data(i).twitch.idx_twitch_start = idx_twitches;
    data(i).twitch.start_times = twitch_times;
    data(i).spindle.end_times = spindle_end_times;
    data(i).spindle.idx_start =spindle_idx_start;
    data(i).spindle.idx_end = spindle_idx_end;
    data(i).spindle.spindle_start_times = spindle_start_times;
    data(i).spindle.length_spindle = length_spindle;
    data(i).spindle.numcycles = numcycles;
%     PSTH_plot(spindle_start_times',ss,1,0);
%     sgtitle('SS around spindle')
%     PSTH_plot(twitch_times',ss,1,0);
%     sgtitle('SS around twitch')
psth_line_twitch_around_spindle(i,:) =    PSTH_plot(spindle_start_times',twitch_times',0,0);
psth_line_twitch_around_spindle_end(i,:) =    PSTH_plot(spindle_end_times',twitch_times',0,0);
%     sgtitle('Twitch around spindle')
psth_line_spindle_around_twitch(i,:) =    PSTH_plot(twitch_times',spindle_start_times',0,0);
% psth_line_spindle_around_spindle(i,:) =    PSTH_plot(spindle_start_times',spindle_start_times',0,0);
% psth_line_twitch_around_twitch(i,:) =    PSTH_plot(twitch_times',twitch_times',0,0);

    if i==i_to_plot
    % Figure to plot EEG and where spindle is extracted
    figure(100+i)
    ax(1) = subplot(3,1,1);
    hold off
    plot(EEGTimes,EEGValues)
    hold on
    plot(EEGTimes,filter_staf(EEGValues,fs,10,16,1))
    plot(EEGTimes(all_spindle_idx),EEGValues(all_spindle_idx),'.')
    
    ax(2) = subplot(3,1,2);
    hold off
    imagesc(cwt_data,XData=EEGTimes)

    ax(3) = subplot(3,1,3);
    hold off
    plot(EEGTimes,mean_cwt_data)
    hold on
    plot(EEGTimes(all_spindle_idx),mean_cwt_data(all_spindle_idx),'.')
    plot(EEGTimes,max(cwt_data))
    yline(threshold_cwt_data)
    onestoplot = zeros(size(EEGTimes));
    sleep_stages = unique(data(i).sleep_scores);
    for isleepstage = 1:length(unique(data(i).sleep_scores))
        idx_to_plot = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_to_plot(idx_to_plot>length(EEGTimes)) = [];
        plot(EEGTimes(idx_to_plot),onestoplot(idx_to_plot),'LineWidth',5,'DisplayName',string(sleep_stages(isleepstage)))
    end
    linkaxes(ax,'x')

%     xlim([103 110])

    figure(200+i)
    ax(3) = subplot(2,1,1);
    hold off    
    plot(EEGTimes,emg)
    hold on
    plot(EEGTimes,filter_staf(emg,fs,300,600,5))
    xline(EEGTimes(idx_twitches),'g','HandleVisibility','off')

    ax(4) = subplot(2,1,2);
    hold off
    plot(EEGTimes,rect_emg)
    hold on
    xline(EEGTimes(idx_twitches),'g','HandleVisibility','off')
    plot(EEGTimes,smoothed_rect_emg)
    onestoplot = ones(size(EEGTimes));
    sleep_stages = unique(data(i).sleep_scores);
    for isleepstage = 1:length(unique(data(i).sleep_scores))
        idx_to_plot = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_to_plot(idx_to_plot>length(EEGTimes)) = [];
        plot(EEGTimes(idx_to_plot),onestoplot(idx_to_plot),'LineWidth',5,'DisplayName',string(sleep_stages(isleepstage)))
    end
    linkaxes(ax,'x')
    end
end

%% Visualize results from psth lines
figure, plotmeanandsem(psth_line_twitch_around_spindle);title('Twitch around spindles start')

figure, plotmeanandsem(psth_line_twitch_around_spindle_end);title('Twitch around spindles end')

figure, plotmeanandsem(psth_line_spindle_around_twitch); title('Spindles around twitches')
% 
% figure, plotmeanandsem(psth_line_twitch_around_twitch),title('Twitch around twitch')
% 
% figure, plotmeanandsem(psth_line_spindle_around_spindle),title('Spindles around spindles')


%%


for i=1:length(data)
    figure(100+i)
    plot(psth_line_twitch_around_spindle(i,:))
    
end

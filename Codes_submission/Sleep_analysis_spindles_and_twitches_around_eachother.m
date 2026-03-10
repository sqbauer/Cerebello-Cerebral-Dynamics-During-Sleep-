clearvars -except data*
% data_all = data;
clc
close all
MinPeakDistance = .1;
twitch_n_std = 6;
n_sec = 2;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
sleep_stages{1} = "NREM1";
sleep_stages{2} = "NREM2";
sleep_stages{3} = "NREM3";
sleep_stages{4} = "REM";
sleep_stages{5} = "Wake";
Mouse_nrs = unique([data_all.Mouse]);

for imouse = Mouse_nrs
    disp(num2str(imouse))
idx = find([data_all.Mouse]==imouse);
data = data_all(idx);
    clearvars -except data* i* idx sleep_stages Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* sum* total* median* NEG* POS*

    for i=1:length(data)
    try
    emg = data(i).Ch_66;
    eeg = data(i).Ch_27;
    eeg2 = data(i).Ch_28;
    catch
        try
            emg = data(i).Fi_45;
            eeg = data(i).Fi_48;
            eeg(10);
        catch
            emg = data(i).El_45;
            eeg = data(i).El_48;
        end
    end
    fs = data(i).fs;
    tv = createtimevector(eeg,fs);
    
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
%     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
%     SpindleOutput = data(i).CheckedSpindles;
%     TwitchOutput = data(i).CheckedTwitches;

    % get starting times
    Twitch_start_times = tv(TwitchOutput.idx_start)';
    Spindle_start_times = tv(SpindleOutput.idx_start)';
%     Twitch_start_times = tv(SpindleOutput2.idx_start)';
    
    
    data(i).Twitch_start_times = Twitch_start_times;
    data(i).Spindle_start_times = Spindle_start_times;

    disp([num2str(i),' Twitches <',num2str(length(Twitch_start_times)),'> Spindles <',num2str(length(Spindle_start_times)),'>'])

    % store sleep stage of twitches and spindles
    sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
    sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);
    
    % store amount of twitches
    amount_of_twitches(i) = length(Twitch_start_times);
    amount_of_spindles(i) = length(Spindle_start_times);
    

    for iss=1:length(sleep_stages)
        sleep_stage_counter(i,iss) = length(find(data(i).sleep_scores==sleep_stages{iss}));
        spindle_stage_counter(i,iss) = length(find(sleep_stage_spindles{i}==sleep_stages{iss}));
        twitch_stage_counter(i,iss) = length(find(sleep_stage_twitches{i}==sleep_stages{iss}));
    end

    if length(Twitch_start_times) > 0 && length(Spindle_start_times)>0
    [psth_line_spindles_around_spindles(i,:),xvector] = PETH_plot(Spindle_start_times,Spindle_start_times,n_sec,0,0);
    psth_line_twitches_around_twitches(i,:) = PETH_plot(Twitch_start_times,Twitch_start_times,n_sec,0,0);
    psth_line_spindles_around_twitches(i,:) = PETH_plot(Twitch_start_times,Spindle_start_times,n_sec,0,0);
    psth_line_twitches_around_spindles(i,:) = PETH_plot(Spindle_start_times,Twitch_start_times,n_sec,0,0);
%     break
    else
    psth_line_spindles_around_spindles(i,:) = nan(1,2001);
    psth_line_twitches_around_twitches(i,:) = nan(1,2001);
    psth_line_spindles_around_twitches(i,:) = nan(1,2001);
    psth_line_twitches_around_spindles(i,:) = nan(1,2001);
    end

    if max(psth_line_spindles_around_spindles(i,1:901)) == 0 && max(psth_line_spindles_around_spindles(i,1101:end)) 
        psth_line_spindles_around_spindles(i,:) = nan(1,2001);
    end
    if max(psth_line_twitches_around_twitches(i,1:901)) == 0 && max(psth_line_twitches_around_twitches(i,1101:end)) 
        psth_line_twitches_around_twitches(i,:) = nan(1,2001);
    end
%     if max(psth_line_spindles_around_twitches(i,1:901)) == 0 && max(psth_line_spindles_around_twitches(i,1101:end)) 
%         psth_line_spindles_around_twitches(i,:) = nan(1,2001);
%     end
%     if max(psth_line_twitches_around_spindles(i,1:901)) == 0 && max(psth_line_twitches_around_spindles(i,1101:end)) 
%         psth_line_twitches_around_spindles(i,:) = nan(1,2001);
%     end

    end

mean_psth_line_spindles_around_twitches(imouse,:) = mean(psth_line_spindles_around_twitches,'omitnan');
mean_psth_line_twitches_around_spindles(imouse,:) = mean(psth_line_twitches_around_spindles,'omitnan');
mean_psth_line_twitches_around_twitches(imouse,:) = mean(psth_line_twitches_around_twitches,'omitnan');
mean_psth_line_spindles_around_spindles(imouse,:) = mean(psth_line_spindles_around_spindles,'omitnan');

sum_sleep_stage_counter(imouse,:) = sum(sleep_stage_counter);
sum_spindle_stage_counter(imouse,:) = sum(spindle_stage_counter);
sum_twitch_stage_counter(imouse,:) = sum(twitch_stage_counter);

median_amount_of_twitches(imouse) = median(amount_of_twitches);
NEG_twitches(imouse) = median_amount_of_twitches(imouse)-prctile(amount_of_twitches,25);
POS_twitches(imouse) = prctile(amount_of_twitches,75)-median_amount_of_twitches(imouse);

median_amount_of_spindles(imouse) = median(amount_of_spindles);
NEG_spindles(imouse) = median_amount_of_spindles(imouse)-prctile(amount_of_spindles,25);
POS_spindles(imouse) = prctile(amount_of_spindles,75)-median_amount_of_spindles(imouse);


    figure(10)
    ax(1) = subplot(2,1,1);
    plot(xvector,mean_psth_line_spindles_around_twitches(imouse,:),'color',[.6 .6 .6])
    hold on
    title('Spindle around twitch')

    ax(2) = subplot(2,1,2);
    plot(xvector,mean_psth_line_twitches_around_spindles(imouse,:),'color',[.6 .6 .6])
    hold on
    title('Twitch around spindle')

    linkaxes(ax,'x')
    xlim([xvector(1) xvector(end)])
    data(i).xx = 1;
%     pause(.1)
    
    figure(20)
    plot(xvector,mean_psth_line_twitches_around_twitches(imouse,:),'color',[.6 .6 .6])
    hold on

    figure(30)
    plot(xvector,mean_psth_line_spindles_around_spindles(imouse,:),'color',[.6 .6 .6])
    hold on

    figure(40)
    scatter(amount_of_twitches,amount_of_spindles,'x','MarkerEdgeColor',rand(1,3))
    hold on

end
data = data_all;
%
figure(10)
ax(1) = subplot(2,1,1);
plotmeanandsem(mean_psth_line_spindles_around_twitches,xvector);
title('Spindle around twitch')

ax(2) = subplot(2,1,2);
plotmeanandsem(mean_psth_line_twitches_around_spindles,xvector);
title('Twitch around spindle')
xlabel('Time (sec)')

figure(100)
ax(1) = subplot(2,1,1);
plotmeanandsem(mean_psth_line_spindles_around_twitches,xvector);
title('Spindle around twitch')

ax(2) = subplot(2,1,2);
plotmeanandsem(mean_psth_line_twitches_around_spindles,xvector);
title('Twitch around spindle')
xlabel('Time (sec)')

figure(20)
plotmeanandstd(mean_psth_line_twitches_around_twitches,xvector);
title('Twitches around twitches')

figure(30)
plotmeanandstd(mean_psth_line_spindles_around_spindles,xvector);
title('Spindles around spindles')

figure(40)
% hold off
scatter(median_amount_of_twitches,median_amount_of_spindles)
xlabel('Median number of twitches')
ylabel('Median number of spindles')
hold on
errorbar(median_amount_of_twitches,median_amount_of_spindles,NEG_spindles,POS_spindles,NEG_twitches,POS_twitches,'.')
[R,P] = corrcoef(median_amount_of_twitches,median_amount_of_spindles);
R_2 = R.*R;
% text(20,20,['R^2 = ',num2str(R_2(1,2))])

%% make percentages 
total_sleep_spindles = sum(spindle_stage_counter,2);
total_sleep_twitches = sum(twitch_stage_counter,2);
total_sleep_stages = sum(sleep_stage_counter,2);
clear sleep_stages
sleep_stages(1) = categorical("NREM1");
sleep_stages(2) = categorical("NREM2");
sleep_stages(3) = categorical("NREM3");
sleep_stages(4) = categorical("REM");
sleep_stages(5) = categorical("Wake");

for i=1:length(data)
    for iss = 1:length(sleep_stages)
        sleep_stage_perc(i,iss) = sleep_stage_counter(i,iss)/total_sleep_stages(i);
%         spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/total_sleep_spindles(i);
%         twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/total_sleep_twitches(i);

%         spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/total_sleep_spindles(i)/sleep_stage_perc(i,iss);
%         twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/total_sleep_twitches(i)/sleep_stage_perc(i,iss);

        spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/spindle_stage_counter(i,5);
        twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/twitch_stage_counter(i,5);
    end
end
spindle_stage_perc(sleep_stage_perc==0) = nan;
twitch_stage_perc(sleep_stage_perc==0) = nan;



figure(1)
makebarplot(spindle_stage_perc,sleep_stages)
title('Spindles per stage')

figure(2)
makebarplot(twitch_stage_perc,sleep_stages)
title('Twitches per stage')

figure(3)
makebarplot(sleep_stage_perc,sleep_stages)
title('Time spent in sleep stage')

function makebarplot(matrix,sleep_stages)
% matrix(matrix == 0)= nan;
hold off
NEG = median(matrix,'omitnan')-prctile(matrix,25);
POS = prctile(matrix,75)-median(matrix,'omitnan');
bar(sleep_stages,median(matrix,'omitnan'))
hold on
errorbar([1:5],median(matrix,'omitnan'),NEG,POS,'.');
end



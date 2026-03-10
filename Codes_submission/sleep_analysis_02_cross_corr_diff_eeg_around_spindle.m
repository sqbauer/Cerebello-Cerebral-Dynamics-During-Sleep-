clearvars -except data*
tic
try
    data_all;
catch
    data_all = data;
end

clc
close all
MinPeakDistance = .1;
twitch_n_std = 6;
n_sec = 5;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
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
numRand = 5;

for imouse = Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* idx sleep_stages Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* sum* total* median* NEG* POS* rand_color numRand

    for i=1:length(data)

        try
            emg = data(i).Ch_66;
            eeg = data(i).Ch_27;
            eeg2 = data(i).Ch_28;
        catch
            try
                emg = data(i).Fi_45;
                eeg = data(i).Fi_46;
                cb = data(i).Fi_47;
                eeg(10);
            catch
                emg = data(i).El_45-data(i).El_37;
                eeg = data(i).El_46-data(i).El_37;
                cb = data(i).El_47-data(i).El_37;
            end
        end
        eeg2 = cb;
        fs = data(i).fs;
        tv = createtimevector(eeg,fs);

        SpindleOutput = ExtractSpindleEvents(eeg,fs);
        SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;

        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Twitch_start_times = tv(SpindleOutput2.idx_start)';

        data(i).Twitch_start_times = Twitch_start_times;
        data(i).Spindle_start_times = Spindle_start_times;

        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);

        % store amount of twitches
        amount_of_twitches(i) = length(Twitch_start_times)-length(find(sleep_stage_twitches{i}=='Wake'))-length(find(sleep_stage_twitches{i}=='No score'));
        amount_of_spindles(i) = length(Spindle_start_times)-length(find(sleep_stage_spindles{i}=='Wake'))-length(find(sleep_stage_spindles{i}=='No score'));

        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score')];
        Twitch_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score')];
        Spindle_start_times(idx_to_del) = [];

        for iss=1:length(sleep_stages)
            sleep_stage_counter(i,iss) = length(find(data(i).sleep_scores==sleep_stages{iss}));
            idx_spindles = find(sleep_stage_spindles{i}==sleep_stages{iss});
            spindle_stage_counter(i,iss) = length(idx_spindles);
            idx_twitches = find(sleep_stage_twitches{i}==sleep_stages{iss});
            twitch_stage_counter(i,iss) = length(idx_twitches);

            if length(idx_spindles)> 1
                duration_spindles(i,iss) = mean(SpindleOutput.duration_event(idx_spindles));
                height_spindles(i,iss) = mean(SpindleOutput.heightOfEvents(idx_spindles));
            end

            if length(idx_twitches)> 1
                duration_twitches(i,iss) = mean(TwitchOutput.duration_event(idx_twitches));
                height_twitches(i,iss) = mean(TwitchOutput.heightOfEvents(idx_twitches));
            end
        end

        sleep_stages_temp = sleep_stage_spindles{i};
        clear r
        for ispindle = 1:length(SpindleOutput.idx_start)
            if sleep_stages_temp(ispindle) == 'Wake' || sleep_stages_temp(ispindle) == 'No score'
                r(ispindle,:) = nan(1,4001);
            elseif SpindleOutput.idx_start(ispindle)-1000> 0 && SpindleOutput.idx_start(ispindle)+1000 < length(eeg)
                idx = SpindleOutput.idx_start(ispindle)-1000:SpindleOutput.idx_start(ispindle)+1000;
                [r(ispindle,:),lags] = xcorr(eeg(idx),eeg2(idx),2000);
            end
        end

        % get cross-correlation from random points
        try
        if length(SpindleOutput.idx_start) > 5
            for i_rand = 1:numRand
                disp(num2str(i_rand))
                spindle_idx_random = shuffle_events_sb(SpindleOutput.idx_start');
                clear rr
                for ispindle = 1:length(spindle_idx_random)
                    if data(i).sleep_scores(spindle_idx_random(ispindle)) == 'Wake' || data(i).sleep_scores(spindle_idx_random(ispindle)) == 'No score'
                    else
                        idx = spindle_idx_random(ispindle)-1000:spindle_idx_random(ispindle)+1000;
                        [rr(ispindle,:),lagsrandom] = xcorr(eeg(idx),eeg2(idx),2000);
                        figure(imouse)
                        subplot(length(data),1,i)
                        hold on
                        plot(lagsrandom,rr(ispindle,:),'Color',[.6 .6 .6])
                    end
                end
                rrandom(i_rand,:) = mean(rr,'omitnan');
            end
            mean_real_value = mean(r,'omitnan');
            mean_random_value = mean(rrandom,'omitnan');
            std_random_value = std(rrandom,'omitnan');
            zscore_r(i,:) = (mean_real_value-mean_random_value)./std_random_value;

            figure(imouse)
            subplot(length(data),1,i)
            plot(lags,r,'Color','k')
            plot(lags,mean(r,'omitnan'),'Color','r')
            multiplier = 1e6;
            plot(lags,zscore_r(i,:).*multiplier,'LineWidth',3)
            xlim([-1500 1500])
        end
        catch me
            disp(me.message)
        end
    end
    mean_zscore_r(imouse,:) = mean(zscore_r);
end
data = data_all;
%
toc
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


%% FUNCTIONS

function makebarplot(matrix,sleep_stages)
% matrix(matrix == 0)= nan;
hold off
NEG = median(matrix,'omitnan')-prctile(matrix,25);
POS = prctile(matrix,75)-median(matrix,'omitnan');
bar(sleep_stages,median(matrix,'omitnan'))
hold on
errorbar([1:5],median(matrix,'omitnan'),NEG,POS,'.');
end





clearvars -except data*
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
twitch_n_std = 5;
n_sec = 4;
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
rand_color(6,:) = [0.1 0.4470 0.7410];
rand_color(7,:) = [0.9290 0.6940 0.1250]/2;
rand_color(8,:) = [0.4940 0.1840 0.5560]/2;
rand_color(9,:) = [0.4660 0.6740 0.1880]/2;
rand_color(10,:) = [0.3010 0.7450 0.9330]/2;
psth_size = 501;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];
counter = 0;
counter2 = 0;
counter3 = 0;
counter_new = 1;
for imouse = Mouse_nrs%Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct counter counter2 freqcb freqm1 freqcb2 freqm12 cc_spindle cc_spindle2 lags ...
        cc_spindle_only_m1 counter3 coh coh2 coh_only_m1 keep_all* counter_new mean_snippet_mouse all_mice_* duration* freqm1*

    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    counter_rem =0;
    counter_nrem1 =0;
    counter_nrem2 =0;
    counter_nrem3 =0;
    
    for i=1:length(data)
        mouse_counter = mouse_counter +1;
        fs = data(i).fs;
        windowSizeToCheck = 5*fs;

        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        emg = filter_staf(emg,fs,150,0,5);

        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
%             eeg = filter_staf(eeg,fs,0.5,30,5);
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

        eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
        emgClean = makeSleepSignalClean(emg,data(i).sleep_scores);
        cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
        hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);
        
        emgClean(1:10*fs) = nan;
        eegClean(1:10*fs) = nan;
        cbClean(1:10*fs) = nan;

        %     tv = data(i).tv;
        tv = createtimevector(eeg,fs);

%         SpindleOutput = ExtractSpindleEvents(eegClean,fs);
%         SpindleCbOutput = ExtractSpindleEvents(cbClean,fs);
        [~, mean_snippet_M1_SW(i,:), SpindleOutput, ~, ~] = TemporalRelationSpindleSlowWave(eegClean,fs,tv);
        [~, mean_snippet_cb_SW(i,:), SpindleCbOutput, ~, ~] = TemporalRelationSpindleSlowWave(cbClean,fs,tv);
            
        %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emgClean,fs,MinPeakDistance,twitch_n_std);
        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;

        wcoh_data = wcoherence(eeg,cb,fs,"FrequencyLimits",[9,16]);
        mean_wcoh = mean(wcoh_data);

        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        SpindleCb_start_times = tv(SpindleCbOutput.idx_start)';
%         Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
%         SpindleCb_start_times = tv(SpindleCbOutput.idxPeakOfEvents)';

        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_spindlescb{i} = data(i).sleep_scores(SpindleCbOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);

        % save emg snippet of twitch per sleep stage
        snippets_nrem = [];
        snippets_nrem1 = [];
        snippets_nrem2 = [];
        snippets_nrem3 = [];
        duration_twitch_nrem = [];
        duration_twitch_nrem1 = [];
        duration_twitch_nrem2 = [];
        duration_twitch_nrem3 = [];
        rect_emg = rectify(emg,fs);

        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleCb_start_times(idx_to_del) = [];
        
        % store amount of twitches
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);
        amount_of_spindlescb(i) = length(SpindleCb_start_times);

        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);
        %
%         for ispindle = 10:50%length(SpindleOutput.idx_start)
%             idx_spindle = SpindleOutput.idx_event{ispindle};
%             eegSpindle = eegClean(idx_spindle);
%             eegSpindleFiltered = SpindleOutput.filtered_spindle{ispindle};
%             figure(1)
%             hold off
%             plot(eegSpindle)
%             hold on
%             plot(eegSpindleFiltered)
%             yline(SpindleOutput.threshold_start_end)
%             title(num2str(SpindleOutput.cycleFreq(ispindle)))
%             pause(1)
%         end
%         error('s')
        windowSize = 1;
        
%         clear freqcb freqm1
        counter_i = 0;
        for ispindle = 1:length(Spindle_start_times)
            idx_SpindleOutput = find(tv(SpindleOutput.idx_start)==Spindle_start_times(ispindle));
%             idx_SpindleOutput = find(tv(SpindleOutput.idxPeakOfEvents)==Spindle_start_times(ispindle));
            idx_m1_spindle = SpindleOutput.idx_event{idx_SpindleOutput};
            wcoh_spindle = mean_wcoh(idx_m1_spindle(1)-fs:idx_m1_spindle(1)+2*fs);

            spindleOnset = Spindle_start_times(ispindle);
            SpindleCb_start_times_temp = SpindleCb_start_times;
            SpindleCb_start_times_temp(SpindleCb_start_times_temp<spindleOnset-windowSize) = [];
            SpindleCb_start_times_temp(SpindleCb_start_times_temp>spindleOnset+windowSize) = [];
            
            Twitch_start_times_temp = Twitch_start_times;
            Twitch_start_times_temp(Twitch_start_times_temp<spindleOnset-windowSize*4) = [];
            Twitch_start_times_temp(Twitch_start_times_temp>spindleOnset+windowSize*4) = [];
            
            [C,lags] = xcorr(eegClean(idx_m1_spindle),cbClean(idx_m1_spindle),fs,'normalized');            

            if length(SpindleCb_start_times_temp) == 1 && length(Twitch_start_times_temp) == 0
                idx_cbSpindle = find(SpindleCb_start_times == SpindleCb_start_times_temp);                
                counter = counter +1;
                freqcb(counter) = SpindleCbOutput.fftStrongestFreq(idx_cbSpindle);
                freqm1(counter) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                cc_spindle(counter,:) = C;
                coh(counter,:) = wcoh_spindle;
                durationm1(counter) = length(idx_m1_spindle);
                durationcb(counter) = length(SpindleCbOutput.idx_event{idx_cbSpindle});
                
                counter_i = counter_i +1;
                M1_spindles(counter_i) = spindleOnset;
                Cb_spindles(counter_i) = SpindleCb_start_times_temp;
            else
                counter3 = counter3 + 1;
                cc_spindle_only_m1(counter3,:) = C;
                coh_only_m1(counter3,:) = wcoh_spindle;
            end 

            if length(SpindleCb_start_times_temp) == 1 && length(Twitch_start_times_temp) > 0
                idx_cbSpindle = find(SpindleCb_start_times == SpindleCb_start_times_temp);                
                counter2 = counter2 +1;
                freqcb2(counter2) = SpindleCbOutput.fftStrongestFreq(idx_cbSpindle);
                freqm12(counter2) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                cc_spindle2(counter2,:) = C;
                coh2(counter2,:) = wcoh_spindle;
            end

            sleep_stage_current_spindle = data(i).sleep_scores(SpindleOutput.idx_start(idx_SpindleOutput));
            if contains(string(sleep_stage_current_spindle),'NREM3')
                counter_nrem3 = counter_nrem3 + 1;
                freqm1_nrem3(counter_nrem3) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                durationm1_nrem3(counter_nrem3) = length(SpindleOutput.idx_event{idx_SpindleOutput});
            elseif contains(string(sleep_stage_current_spindle),'NREM2')
                counter_nrem2 = counter_nrem2 + 1;
                freqm1_nrem2(counter_nrem2) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                durationm1_nrem2(counter_nrem2) = length(SpindleOutput.idx_event{idx_SpindleOutput});
            elseif contains(string(sleep_stage_current_spindle),'NREM1')
                counter_nrem1 = counter_nrem1 + 1;
                freqm1_nrem1(counter_nrem1) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                durationm1_nrem1(counter_nrem1) = length(SpindleOutput.idx_event{idx_SpindleOutput});
            elseif contains(string(sleep_stage_current_spindle),'REM')
                counter_rem = counter_rem + 1;
                freqm1_rem(counter_rem) = SpindleOutput.fftStrongestFreq(idx_SpindleOutput);
                durationm1_rem(counter_rem) = length(SpindleOutput.idx_event{idx_SpindleOutput});
            end


        end

        if length(Spindle_start_times) > 10 && length(SpindleCb_start_times) > 10 && length(Twitch_start_times) > 10
            [psth_line(i,:), xvector_psth] = PETH_plot(Twitch_start_times',SpindleCb_start_times',n_sec,0,1);
%             [psth_line(i,:), xvector_psth] = PETH_plot(Spindle_start_times',SpindleCb_start_times',n_sec,0,1);
%             [psth_line(i,:), xvector_psth] = PETH_plot(Twitch_start_times',Spindle_start_times',n_sec,0,1);
            
        else
            disp(['imouse', num2str(imouse),' - i ',num2str(i)])
            length(Spindle_start_times)
            length(SpindleCb_start_times)
            length(Twitch_start_times)
            
            psth_line(i,:) = nan(1,1001);
        end

        try
        figure(10)
        subplot(2,1,1)
        hist(freqcb,25)
        
        subplot(2,1,2)
        hist(freqm1,25)
        
        pause(1)
        catch
        end

        
    keep_all_twitch{counter_new} = Twitch_start_times;
    keep_all_cb_spindles{counter_new} = SpindleCb_start_times;
    keep_all_spindles{counter_new} = Spindle_start_times;  
    counter_new = counter_new+1;
    end
    try
    all_mice_freqm1_nrem1(imouse) = mean(freqm1_nrem1,'omitnan');
    end
    all_mice_freqm1_nrem2(imouse) = mean(freqm1_nrem2,'omitnan');
    all_mice_freqm1_nrem3(imouse) = mean(freqm1_nrem3,'omitnan');
    all_mice_freqm1_rem(imouse) = mean(freqm1_rem,'omitnan');
    try
    all_mice_duration_nrem1(imouse) = mean(durationm1_nrem1,'omitnan');
    end
    all_mice_duration_nrem2(imouse) = mean(durationm1_nrem2,'omitnan');
    all_mice_duration_nrem3(imouse) = mean(durationm1_nrem3,'omitnan');
    all_mice_duration_rem(imouse) = mean(durationm1_rem,'omitnan');
    


    mean_psth_line(imouse,:) = mean(psth_line,'omitnan');
    mean_snippet_mouse_m1(imouse,:) = mean(mean_snippet_M1_SW,'omitnan');
    mean_snippet_mouse_cb(imouse,:) = mean(mean_snippet_cb_SW,'omitnan');
    
    clear psth_line durationm1_* freqm1_*
    
    figure(100),scatter(durationm1,freqm1), hold on, scatter(durationcb,freqcb,'.')
end
data = data_all;
clear data_all;
figure;
ax(1) = subplot(1,2,1);
boxplot(freqcb);
ax(2) = subplot(1,2,2);
boxplot(freqm1)
linkaxes(ax,'y')

figure;
ax(1) = subplot(1,2,1);
boxplot(freqcb2);
ax(2) = subplot(1,2,2);
boxplot(freqm12)
linkaxes(ax,'y')

figure
plotmeanandstd(cc_spindle,lags,1,rand(1,3),'Spindle in both M1 and cb without twitch')
plotmeanandstd(cc_spindle2,lags,1,rand(1,3),'Spindle in both M1 and cb with twitch')
xlim([-250 250])
toc

all_mice_freqm1(1,:) = all_mice_freqm1_nrem1;
all_mice_freqm1(2,:) = all_mice_freqm1_nrem2;
all_mice_freqm1(3,:) = all_mice_freqm1_nrem3;
all_mice_freqm1(4,:) = all_mice_freqm1_rem;
all_mice_freqm1(all_mice_freqm1 == 0) = nan;
boxplot_sb(all_mice_freqm1)

all_mice_durationm1(1,:) = all_mice_duration_nrem1;
all_mice_durationm1(2,:) = all_mice_duration_nrem2;
all_mice_durationm1(3,:) = all_mice_duration_nrem3;
all_mice_durationm1(4,:) = all_mice_duration_rem;
all_mice_durationm1(all_mice_durationm1== 0) = nan;
all_mice_durationm1 = all_mice_durationm1./fs;
boxplot_sb(all_mice_durationm1)



%%
aa(1,:) = freqcb;
aa(2,:) = freqm1;
boxplot_sb(aa)
title('Frequency cb spindles vs m1 spindles without twitch')
[h,p]= ttest(freqcb,freqm1);
text(1.5,15,['p = ', num2str(p)],'HorizontalAlignment','center')
ylim([8 16])

bb(1,:) = freqcb2;
bb(2,:) = freqm12;
boxplot_sb(bb)
title('Frequency cb spindles vs m1 spindles with a twitch')
[h,p]= ttest(freqcb2,freqm12);
text(1.5,15,['p = ', num2str(p)],'HorizontalAlignment','center')
ylim([8 16])

cc(1,1:size(cc_spindle,1)) = max(cc_spindle,[],2);
cc(2,1:size(cc_spindle_only_m1,1)) = max(cc_spindle_only_m1,[],2);
cc(cc == 0) = nan;
boxplot_sb(cc)
[h,p]= ttest2(max(cc_spindle,[],2),max(cc_spindle_only_m1,[],2));
text(1.5,0.9,['p = ', num2str(p)],'HorizontalAlignment','center')


figure 
plotmeanandstd(coh)
plotmeanandstd(coh2)

figure
plotmeanandstd(coh_only_m1)

figure
xvector2 = -n_sec:(2*n_sec)/1000:n_sec;
plotmeanandsem(mean_psth_line,xvector2)

ClassifySleepOutput
%% FUNCTIONS

function makebarplot(matrix,sleep_stages,color_matrix)
% matrix(matrix == 0)= nan;
hold off
NEG = median(matrix,'omitnan')-prctile(matrix,25);
POS = prctile(matrix,75)-median(matrix,'omitnan');
for ib = 1:length(sleep_stages)
    h = bar(sleep_stages(ib),median(matrix(:,ib),'omitnan'));
    set(h,"FaceColor",color_matrix(ib,:))
    hold on
    errorbar(ib,median(matrix(:,ib),'omitnan'),NEG(ib),POS(ib),'k.');
end
end



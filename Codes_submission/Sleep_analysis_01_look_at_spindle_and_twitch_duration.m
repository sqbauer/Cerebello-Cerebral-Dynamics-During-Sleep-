%%
clearvars -except data*
for i=1:length(data)
    data(i).sleep_scores(data(i).sleep_scores=="NREM1") = "NREM";
    data(i).sleep_scores(data(i).sleep_scores=="NREM2") = "NREM";
    data(i).sleep_scores(data(i).sleep_scores=="NREM3") = "NREM";
end
%%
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
n_sec = 20;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
% sleep_stages{1} = "NREM1";
% sleep_stages{2} = "NREM2";
% sleep_stages{3} = "NREM3";
% sleep_stages{4} = "REM";
% sleep_stages{5} = "Wake";
sleep_stages{1} = "NREM";
sleep_stages{2} = "REM";
sleep_stages{3} = "Wake";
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
psth_size = 1001;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];

for imouse = Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct
    
    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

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
%         eeg = filter_staf(eeg,fs,0.5,30,5);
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

%     try
%     emg = data(i).Ch_66;
%     eeg = data(i).Ch_27;
%     eeg2 = data(i).Ch_28;
%     catch
%         try
%             emg = data(i).Fi_45;
%             eeg = data(i).Fi_48;
%             eeg(10);
%         catch
%             emg = data(i).El_45-data(i).El_37;
% %             emg = filter_staf(data(i).El_28,fs,100,0,5);
% %             emg = smooth(emg,fs/100);
%             eeg = data(i).El_48-data(i).El_37;
%             twitch_n_std = 3;
%         end
%     end

    emg((data(i).sleep_scores=="Movement")) = nan;
    emg((data(i).sleep_scores=="Unknown")) = nan;
    emg((data(i).sleep_scores=="Undefined")) = nan;
    emg((data(i).sleep_scores=="Wake")) = nan;
    eeg((data(i).sleep_scores=="Movement")) = nan;
    eeg((data(i).sleep_scores=="Unknown")) = nan;
    eeg((data(i).sleep_scores=="Undefined")) = nan;
    eeg((data(i).sleep_scores=="Wake")) = nan;
    emg(1:10*fs) = nan;
    eeg(1:10*fs) = nan;
    

%     tv = data(i).tv;
    tv = createtimevector(eeg,fs);
    
    SpindleOutput = ExtractSpindleEvents(eeg,fs);
%     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
%     SpindleOutput = data(i).CheckedSpindles;
%     TwitchOutput = data(i).CheckedTwitches;

    % get starting times
    Twitch_start_times = tv(TwitchOutput.idx_start)';
    Spindle_start_times = tv(SpindleOutput.idx_start)';
%     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
%     Twitch_start_times = tv(SpindleOutput2.idx_start)';
%     data(i).Twitch_start_times = Twitch_start_times;
%     data(i).Spindle_start_times = Spindle_start_times;

    % store sleep stage of twitches and spindles
    sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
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
    for iss =1:length(sleep_stages)
        idx = find(sleep_stage_twitches{i} == sleep_stages{iss});
        events = Twitch_start_times(idx);
        if length(events) > 1
        snippets = ExtractSnippetAroundEvent(events,rect_emg,tv,fs);
        duration_temp = TwitchOutput.duration_event(idx);
        if contains(sleep_stages{iss},'NREM')
            snippets_nrem = [snippets_nrem;snippets]; 
            duration_twitch_nrem = [duration_twitch_nrem,duration_temp];
        elseif contains(sleep_stages{iss},'REM')
            snippets_rem = snippets;
            duration_twitch_rem = duration_temp;
        end
        try
        if contains(sleep_stages{iss},'NREM1')
            snippets_nrem1 = [snippets_nrem1;snippets]; 
            duration_twitch_nrem1 = [duration_twitch_nrem1,duration_temp];
        elseif contains(sleep_stages{iss},'NREM2')
            snippets_nrem2 = [snippets_nrem2;snippets]; 
            duration_twitch_nrem2 = [duration_twitch_nrem2,duration_temp];
        elseif contains(sleep_stages{iss},'NREM3')
            snippets_nrem3 = [snippets_nrem3;snippets]; 
            duration_twitch_nrem3 = [duration_twitch_nrem3,duration_temp];
        end
        catch
        end

        end
    end


    % only keep events during sleep
    idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),...
        find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
%     idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
    Twitch_start_times(idx_to_del) = [];
    idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),...
        find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
%     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
    Spindle_start_times(idx_to_del) = [];
    


    % store amount of twitches
    amount_of_twitches(i) = length(Twitch_start_times);
    amount_of_spindles(i) = length(Spindle_start_times);
    
    disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',...
        num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>'])

%     displaySpindlesAndTwitchesOfIndividualMouse
%     error('stop')

    % get information about transition of sleep stage around twitches
    itcounter = 0;
    twitch_transitions = categorical("Empty");
    for it=1:length(Twitch_start_times)
        [~,idx] = min(abs(tv-Twitch_start_times(it)));
        idx_window = idx-(4*fs):idx+(4*fs);
        if idx> 4*fs && idx<length(data(i).sleep_scores)-(4*fs)-1 && length(unique(data(i).sleep_scores(idx_window))) > 1
            transition_temp = string(data(i).sleep_scores(idx-(4*fs)))+"_"+string(data(i).sleep_scores(idx+(4*fs)));
            if ~contains(transition_temp,'Movement') && ~contains(transition_temp,'Undefined') && ~contains(transition_temp,'Unknown') && ~contains(transition_temp,'No_score')
                itcounter = itcounter + 1;
                twitch_transitions(itcounter) = categorical(transition_temp);
%                 try
%                 twitch_transitions_struct(2).(transition_temp) = twitch_transitions_struct(2).(transition_temp)+1; 
%                 catch
%                 twitch_transitions_struct(2).(transition_temp) = 1;
%                 twitch_transitions_struct(1).(transition_temp) = 0;
%                 end
            end
        end
    end

    
%     figure(imouse*100+i)
%     pie(twitch_transitions)
%     title(num2str(it))
    unique_transitions = unique(twitch_transitions);
    for itrans = unique_transitions
        data_about_transitions(mouse_counter).(string(itrans)) = length(find(twitch_transitions == itrans));
        data_about_transitions_perc(mouse_counter).(string(itrans)) = length(find(twitch_transitions == itrans))/itcounter;
    end
    data_about_transitions(mouse_counter).ZZNumTwitches = it;
    data_about_transitions(mouse_counter).ZZNumTwitchesWithTransition = itcounter;
    data_about_transitions_perc(mouse_counter).ZZNumTwitches = it;
    data_about_transitions_perc(mouse_counter).ZZNumTwitchesWithTransition = itcounter;

    % get information about transition of sleep stage around spindles
    iscounter = 0;
    spindle_transitions = categorical("Empty");
    for it=1:length(Spindle_start_times)
        [~,idx] = min(abs(tv-Spindle_start_times(it)));
        if idx> fs && idx<length(data(i).sleep_scores)-fs-1 && data(i).sleep_scores(round(idx-fs)) ~=data(i).sleep_scores(idx+fs)

            transition_temp = string(data(i).sleep_scores(idx-fs))+"_"+string(data(i).sleep_scores(idx+fs));
            if ~contains(transition_temp,'Movement') && ~contains(transition_temp,'Undefined') && ~contains(transition_temp,'Unknown') && ~contains(transition_temp,'No_score')
                iscounter = iscounter + 1;
                spindle_transitions(iscounter) = categorical(transition_temp);
            end
        end
    end

% %     figure(imouse*100+i)
% %     pie(twitch_transitions)
% %     title(num2str(it))
%     unique_transitions = unique(spindle_transitions);
%     for itrans = unique_transitions
%         data_about_transitions(mouse_counter).(string(itrans)) = length(find(spindle_transitions == itrans));
%         data_about_transitions_perc(mouse_counter).(string(itrans)) = length(find(spindle_transitions == itrans))/iscounter;
%     end
%     data_about_transitions(mouse_counter).NumTwitches = it;
%     data_about_transitions(mouse_counter).NumTwitchesWithTransition = iscounter;
%     data_about_transitions_perc(mouse_counter).NumTwitches = it;
%     data_about_transitions_perc(mouse_counter).NumTwitchesWithTransition = iscounter;


    % get logical vector with spindles and twitches
    if length(Twitch_start_times) > 10 && length(Spindle_start_times)> 10

        logical_vector_twitch = zeros(1,length(tv));
        for itwitch = 1:length(TwitchOutput.idx_event)
            logical_vector_twitch(TwitchOutput.idx_event{itwitch}) = 1;
        end
        twitch_prob_around_spindle_temp = ExtractSnippetAroundEvent(Spindle_start_times,logical_vector_twitch,tv,40*fs);
        twitch_prob_around_spindle(i,:) = sum(twitch_prob_around_spindle_temp,'omitnan');


        logical_vector_spindle= zeros(1,length(tv));
        for ispindle = 1:length(SpindleOutput.idx_event)
            logical_vector_spindle(SpindleOutput.idx_event{ispindle}) = 1;
        end
        spindle_prob_around_twitch_temp = ExtractSnippetAroundEvent(Twitch_start_times,logical_vector_spindle,tv,40*fs);
        spindle_prob_around_twitch(i,:) = sum(spindle_prob_around_twitch_temp,'omitnan');
        xvector_prob = -10:1/fs:10;
    end

    
    % save twitch and spindle duration, per sleep stage
    for iss=1:length(sleep_stages)
        sleep_stage_counter(i,iss) = length(find(data(i).sleep_scores==sleep_stages{iss}));
        idx_spindles = find(sleep_stage_spindles{i}==sleep_stages{iss});
        spindle_stage_counter(i,iss) = length(idx_spindles);
        idx_twitches = find(sleep_stage_twitches{i}==sleep_stages{iss});
        twitch_stage_counter(i,iss) = length(idx_twitches);
        
        if length(idx_spindles)> 0
        duration_spindles(i,iss) = mean(SpindleOutput.duration_event(idx_spindles));
        height_spindles(i,iss) = mean(SpindleOutput.heightOfEvents(idx_spindles));   
        end

        if length(idx_twitches)> 0
        duration_twitches(i,iss) = mean(TwitchOutput.duration_event(idx_twitches));
        height_twitches(i,iss) = mean(TwitchOutput.heightOfEvents(idx_twitches));   
        end
    end
    
    % get changes in sleep stages as events, exclude events during movement
    % or when state is unclear
    sleep_stage_score = data(i).sleep_stage_score;
    diff_sleep_stage_score = diff(sleep_stage_score);
    abs_diff_sleep_stage_score = abs(diff_sleep_stage_score);
    idx_changes_in_sleep_state = find(abs_diff_sleep_stage_score>0);
    changes_in_sleep_state = tv(idx_changes_in_sleep_state);
    
    for issc = 1:length(changes_in_sleep_state)
        if idx_changes_in_sleep_state(issc) > 4*fs && idx_changes_in_sleep_state(issc) <length(data(i).sleep_scores)-(4*fs)-1
            transition_temp = string(data(i).sleep_scores(idx_changes_in_sleep_state(issc)-(4*fs))) + '_'+ string(data(i).sleep_scores(idx_changes_in_sleep_state(issc)+(4*fs)));
            if ~contains(transition_temp,'Movement') && ~contains(transition_temp,'Undefined') && ~contains(transition_temp,'Unknown') && ~contains(transition_temp,'No_score')
                try
                twitch_transitions_struct(1).(transition_temp) = twitch_transitions_struct(1).(transition_temp) +1;
                catch
                twitch_transitions_struct(1).(transition_temp) = 1;
                twitch_transitions_struct(2).(transition_temp) = 0;
                end
            end

            Twitch_start_times_temp = Twitch_start_times;
            Twitch_start_times_temp(Twitch_start_times_temp<tv(idx_changes_in_sleep_state(issc)-(4*fs))) = [];
            Twitch_start_times_temp(Twitch_start_times_temp>tv(idx_changes_in_sleep_state(issc)+(4*fs))) = [];
            if length(Twitch_start_times_temp) > 0
                if ~contains(transition_temp,'Movement') && ~contains(transition_temp,'Undefined') && ~contains(transition_temp,'Unknown') && ~contains(transition_temp,'No_score')
                try
                twitch_transitions_struct(2).(transition_temp) = twitch_transitions_struct(2).(transition_temp) +1;
                catch
                twitch_transitions_struct(2).(transition_temp) = 1;
                twitch_transitions_struct(1).(transition_temp) = 0;
                end
            end
            end
        end
    end
    
    idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Movement") = [];
    idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Undefined") = [];
    idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="Unknown") = [];
    idx_changes_in_sleep_state(data(i).sleep_scores(idx_changes_in_sleep_state)=="No score") = [];
    changes_in_sleep_state = tv(idx_changes_in_sleep_state);

    if length(Twitch_start_times) > 10 && length(Spindle_start_times)> 10
    [psth_line_spindles_around_spindles(i,:),xvector] = PETH_plot(Spindle_start_times,Spindle_start_times,n_sec,0,1);
    psth_line_twitches_around_twitches(i,:) = PETH_plot(Twitch_start_times,Twitch_start_times,n_sec,0,1);
    psth_line_spindles_around_twitches(i,:) = PETH_plot(Twitch_start_times,Spindle_start_times,n_sec,0,1);
    psth_line_twitches_around_spindles(i,:) = PETH_plot(Spindle_start_times,Twitch_start_times,n_sec,0,1);
    if length(changes_in_sleep_state) > 10
    psth_change_in_state_around_twitch(i,:) = PETH_plot(Twitch_start_times,changes_in_sleep_state',n_sec,0,1);
    psth_change_in_state_around_spindle(i,:) = PETH_plot(Spindle_start_times,changes_in_sleep_state',n_sec,0,1);
    else
    psth_change_in_state_around_twitch(i,:) = nan(1,psth_size);
    psth_change_in_state_around_spindle(i,:) = nan(1,psth_size);
    end
%     break
    else
    psth_line_spindles_around_spindles(i,:) = nan(1,psth_size);
    psth_line_twitches_around_twitches(i,:) = nan(1,psth_size);
    psth_line_spindles_around_twitches(i,:) = nan(1,psth_size);
    psth_line_twitches_around_spindles(i,:) = nan(1,psth_size);
    psth_change_in_state_around_twitch(i,:) = nan(1,psth_size);
    psth_change_in_state_around_spindle(i,:) = nan(1,psth_size);
    end 
    
%     figure(50)
%     subplot(length(sleep_stages),1,imouse)
%     hold on
%     if length(Twitch_start_times) > 1
%     snippets = ExtractSnippetAroundEvent(Twitch_start_times,data(i).sleep_stage_score(1:length(tv)),tv,windowSizeToCheck);
%     plot(snippets','Color',[.6 .6 .6])
%     ylim([-4 1])
%     xticks([1 windowSizeToCheck/2 windowSizeToCheck+1])
%     xticklabels({[num2str((windowSizeToCheck/2)/fs),' sec before twitch'],'Twitch',[num2str((windowSizeToCheck/2)/fs),' sec after twitch']})
%     end
%     
%     figure(51)
%     subplot(length(sleep_stages),1,imouse)
%     hold on
%     if length(Spindle_start_times) > 1
%     snippets = ExtractSnippetAroundEvent(Spindle_start_times,data(i).sleep_stage_score(1:length(tv)),tv,windowSizeToCheck);
%     plot(snippets','Color',[.6 .6 .6])
%     ylim([-4 1])
%     xticks([1 windowSizeToCheck/2 windowSizeToCheck+1])
%     xticklabels({[num2str((windowSizeToCheck/2)/fs),' sec before spindle'],'Spindle',[num2str((windowSizeToCheck/2)/fs),' sec after spindle']})
%     end 
    twitch_snippets_nrem(i,:) = mean(snippets_nrem,'omitnan');
    duration_twitch_nrem_per_mouse(i) = mean(duration_twitch_nrem,'omitnan');
    try
    twitch_snippets_rem(i,:) = mean(snippets_rem,'omitnan');
    duration_twitch_rem_per_mouse(i) = mean(duration_twitch_rem,'omitnan');
    catch
    twitch_snippets_rem(i,:) = nan(1,fs+1);
    end

    try
        twitch_snippets_nrem1(i,:) = mean(snippets_nrem1,'omitnan');
    duration_twitch_nrem1_per_mouse(i) = mean(duration_twitch_nrem1,'omitnan');
    catch
    end
    try
        twitch_snippets_nrem2(i,:) = mean(snippets_nrem2,'omitnan');
    duration_twitch_nrem2_per_mouse(i) = mean(duration_twitch_nrem2,'omitnan');
    catch
    end
    try
        twitch_snippets_nrem3(i,:) = mean(snippets_nrem3,'omitnan');
    duration_twitch_nrem3_per_mouse(i) = mean(duration_twitch_nrem3,'omitnan');
    catch
    end


    end
    twitch_snippets_nrem_mouse(imouse,:) = mean(twitch_snippets_nrem,'omitnan');
    twitch_snippets_nrem1_mouse(imouse,:) = mean(twitch_snippets_nrem1,'omitnan');
    twitch_snippets_nrem2_mouse(imouse,:) = mean(twitch_snippets_nrem2,'omitnan');
    twitch_snippets_nrem3_mouse(imouse,:) = mean(twitch_snippets_nrem3,'omitnan');
    twitch_snippets_rem_mouse(imouse,:) = mean(twitch_snippets_rem,'omitnan');
    duration_twitch_nrem_all_mice(imouse) = mean(duration_twitch_nrem_per_mouse,'omitnan');
    duration_twitch_nrem1_all_mice(imouse) = mean(duration_twitch_nrem1_per_mouse,'omitnan');
    duration_twitch_nrem2_all_mice(imouse) = mean(duration_twitch_nrem2_per_mouse,'omitnan');
    duration_twitch_nrem3_all_mice(imouse) = mean(duration_twitch_nrem3_per_mouse,'omitnan');
    duration_twitch_rem_all_mice(imouse) = mean(duration_twitch_rem_per_mouse,'omitnan');
    

mean_psth_line_spindles_around_twitches(imouse,:) = mean(psth_line_spindles_around_twitches,'omitnan');%./max(mean(psth_line_spindles_around_twitches,'omitnan'));
mean_psth_line_twitches_around_spindles(imouse,:) = mean(psth_line_twitches_around_spindles,'omitnan');%./max(mean(psth_line_twitches_around_spindles,'omitnan'));
mean_psth_line_twitches_around_twitches(imouse,:) = mean(psth_line_twitches_around_twitches,'omitnan');%./max(mean(psth_line_twitches_around_twitches,'omitnan'));
mean_psth_line_spindles_around_spindles(imouse,:) = mean(psth_line_spindles_around_spindles,'omitnan');%./max(mean(psth_line_spindles_around_spindles,'omitnan'));
clear psth_line_spindles_around_twitches
mean_psth_change_in_state_around_spindle(imouse,:) = mean(psth_change_in_state_around_spindle,'omitnan');%./max(mean(psth_change_in_state_around_spindle,'omitnan'));
mean_psth_change_in_state_around_twitch(imouse,:) = mean(psth_change_in_state_around_twitch,'omitnan');%./max(mean(psth_change_in_state_around_twitch,'omitnan'));


sum_sleep_stage_counter(imouse,:) = sum(sleep_stage_counter,'omitnan');%./sum(sum(sleep_stage_counter,'omitnan'));
sum_spindle_stage_counter(imouse,:) = sum(spindle_stage_counter,'omitnan');
sum_twitch_stage_counter(imouse,:) = sum(twitch_stage_counter,'omitnan');

median_amount_of_twitches(imouse) = median(amount_of_twitches,'omitnan');
NEG_twitches(imouse) = median_amount_of_twitches(imouse)-prctile(amount_of_twitches,25);
POS_twitches(imouse) = prctile(amount_of_twitches,75)-median_amount_of_twitches(imouse);

median_amount_of_spindles(imouse) = median(amount_of_spindles,'omitnan');
NEG_spindles(imouse) = median_amount_of_spindles(imouse)-prctile(amount_of_spindles,25);
POS_spindles(imouse) = prctile(amount_of_spindles,75)-median_amount_of_spindles(imouse);

% sum_twitch_prob_around_spindle(imouse,:) = sum(twitch_prob_around_spindle,'omitnan');
% sum_spindle_prob_around_twitch(imouse,:) = sum(spindle_prob_around_twitch,'omitnan');

RRtemp = corrcoef(amount_of_spindles,amount_of_twitches);
RR(imouse) = RRtemp(1,2);
try
    figure(100)
    aax(1) = subplot(2,1,1);
    plot(xvector,mean_psth_line_spindles_around_twitches(imouse,:),'color',rand_color(imouse,:))
    hold on
    title('Spindle around twitch')

    aax(2) = subplot(2,1,2);
    plot(xvector,mean_psth_line_twitches_around_spindles(imouse,:),'color',rand_color(imouse,:))
    hold on
    title('Twitch around spindle')

    linkaxes(aax,'x')
    xlim([xvector(1) xvector(end)])
%     pause(.1)
catch
end

try
    figure(20)
    plot(xvector,mean_psth_change_in_state_around_twitch(imouse,:),'color',[.6 .6 .6])
    hold on
    plot(xvector,psth_change_in_state_around_twitch,'-.','color',[.8 .8 .8])
%     plotmeanandstd(psth_change_in_state_around_twitch,xvector,1,[.6 .6 .6]);
catch
end

try
    figure(30)
    plot(xvector,mean_psth_change_in_state_around_spindle(imouse,:),'color',[.6 .6 .6])
    hold on
    plot(xvector,psth_change_in_state_around_spindle,'-.','color',[.8 .8 .8])
%     plotmeanandstd(psth_change_in_state_around_spindle,xvector,1,[.6 .6 .6]);
    
catch
end

try
    figure(40)
    scatter(amount_of_twitches,amount_of_spindles,'x','MarkerEdgeColor',rand_color(imouse,:))
    hold on
    errorbar(median_amount_of_twitches(imouse),median_amount_of_spindles(imouse),NEG_spindles(imouse),POS_spindles(imouse),NEG_twitches(imouse),POS_twitches(imouse),'.','Color',rand_color(imouse,:))
catch
end

try
    figure(52)
    ax(imouse) = subplot(1,length(Mouse_nrs),imouse);
    twitch_stage_counter(sleep_stage_counter==0) = nan;
    boxplot(twitch_stage_counter,'Colors',twitch_color)
    linkaxes(ax,'y')
    ylim([0 120])
%     sgtitle('Number of twitches')
    catch
end

try
    figure(53)
    bx(imouse) = subplot(1,length(Mouse_nrs),imouse);
    spindle_stage_counter(sleep_stage_counter==0) = nan;
    boxplot(spindle_stage_counter,'Colors',spindle_color)
    linkaxes(bx,'y')
    ylim([0 150])
%     sgtitle('Number of spindles')
catch
end

try
    figure(60)
    cx(imouse) = subplot(1,length(Mouse_nrs),imouse);
    duration_spindles(duration_spindles == 0) = nan;
    boxplot(duration_spindles/fs,'Colors',spindle_color)
    ylim([0 2])
%     sgtitle('Duration of spindles per sleep stage')
    linkaxes(cx,'y')
catch
end

try
    figure(70)
    dx(imouse) = subplot(1,length(Mouse_nrs),imouse);
    hold on
    duration_twitches(duration_twitches == 0) = nan;
    boxplot(duration_twitches/fs,'Colors',twitch_color)
    ylim([0 .1])
%     sgtitle('Duration of twitches per sleep stage')
    linkaxes(dx,'y')
catch
end

    mean_duration_spindles(imouse,:) = mean(duration_spindles,'omitnan');
    mean_duration_spindles(mean_duration_spindles(imouse,:)==0) =nan;
    mean_duration_twitches(imouse,:) = mean(duration_twitches,'omitnan');
    mean_duration_twitches(mean_duration_twitches(imouse,:)==0) =nan;
    
end
data = data_all;
clear data_all;
% figure(910)
% subplot(2,1,1)
% hold off
% plot(xvector,psth_line_spindles_around_twitches,'color',[.8 .8 .8])
% hold on
% plotmeanandstd(psth_line_spindles_around_twitches,xvector,1,twitch_color)
% ylim([0 1])
% 
% subplot(2,1,2)
% hold off
% plot(xvector,psth_line_twitches_around_spindles,'color',[.8 .8 .8])
% hold on
% plotmeanandstd(psth_line_twitches_around_spindles,xvector,1,spindle_color)
% ylim([0 1])
% figName = ['psth_of_spindle_and_twitch_around_eachoter_individual_mouse_nr_',num2str(imouse)];
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)
% 
% figure(20)
% plotmeanandstd(psth_change_in_state_around_twitch,xvector,1,twitch_color)
% figName = ['State_change_around_twitches_individual_mouse_nr_',num2str(imouse)];
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)
% 
% figure(30)
% plotmeanandstd(psth_change_in_state_around_spindle,xvector,1,spindle_color)
% figName = ['State_change_around_spindles_individual_mouse_nr_',num2str(imouse)];
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)
%%

% figure(10000)
% xxvector = -.5:1/fs:.5;
% hold off
% plotmeanandsem(twitch_snippets_nrem_mouse,xxvector,rand_color(1,:));
% plotmeanandsem(twitch_snippets_rem_mouse,xxvector,rand_color(2,:));
% % plotmeanandsem(twitch_snippets_nrem1_mouse,xxvector,rand_color(1,:));
% % plotmeanandsem(twitch_snippets_nrem2_mouse,xxvector,rand_color(2,:));
% % plotmeanandsem(twitch_snippets_nrem3_mouse,xxvector,rand_color(3,:));
% filePath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Twitch_nrem_vs_rem\rect_emg_signal_nrem_vs_rem';
% % MakeSuitableForIllustratorAndSaveFigure(filePath)

duration_twitch_nrem_all_mice(duration_twitch_nrem_all_mice==0) = [];
duration_twitch_rem_all_mice(duration_twitch_rem_all_mice==0) = [];

figure(10001)
subplot(1,2,1)
h = boxplot(duration_twitch_nrem_all_mice,'Colors',rand_color(1,:),'BoxStyle','filled');
ylim([0 500])

subplot(1,2,2)
h = boxplot(duration_twitch_rem_all_mice,'Colors',rand_color(2,:),'BoxStyle','filled');
ylim([0 500])
filePath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Twitch_nrem_vs_rem\boxplot_duration_twitch_nrem_vs_rem';
MakeSuitableForIllustratorAndSaveFigure(filePath)
%%
[hh,pp] = ttest(duration_twitch_nrem_all_mice,duration_twitch_rem_all_mice)
[hh,pp] = ttest(duration_twitch_nrem2_all_mice,duration_twitch_rem_all_mice)
[hh,pp] = ttest(duration_twitch_nrem3_all_mice,duration_twitch_rem_all_mice)

figure(10001)
subplot(1,4,2)
h = boxplot(duration_twitch_nrem_all_mice,'Colors',rand_color(7,:),'BoxStyle','filled');
ylim([0 500])

subplot(1,4,1)
h = boxplot(duration_twitch_rem_all_mice,'Colors',rand_color(4,:),'BoxStyle','filled');
ylim([0 500])

subplot(1,4,3)
h = boxplot(duration_twitch_nrem2_all_mice,'Colors',rand_color(2,:),'BoxStyle','filled');
ylim([0 500])

subplot(1,4,4)
h = boxplot(duration_twitch_nrem3_all_mice,'Colors',rand_color(3,:),'BoxStyle','filled');
ylim([0 500])

%% close all
%
figure(10)
ax(1) = subplot(2,1,1);
plotmeanandsem(mean_psth_line_spindles_around_twitches,xvector,twitch_color);
title('Spindle around twitch')

ax(2) = subplot(2,1,2);
plotmeanandsem(mean_psth_line_twitches_around_spindles,xvector,spindle_color);
title('Twitch around spindle')
xlabel('Time (sec)')

figure(100)
ax(1) = subplot(2,1,1);
plotmeanandsem(mean_psth_line_spindles_around_twitches,xvector,twitch_color);
title('Spindle around twitch')

ax(2) = subplot(2,1,2);
plotmeanandsem(mean_psth_line_twitches_around_spindles,xvector,spindle_color);
title('Twitch around spindle')
xlabel('Time (sec)')

figure(101)
ax(1) = subplot(2,1,1);
plotmeanandsem(mean_psth_line_spindles_around_spindles,xvector,twitch_color);
title('Spindle around Spindle')
ylim([0 .05])

ax(2) = subplot(2,1,2);
plotmeanandsem(mean_psth_line_twitches_around_twitches,xvector,spindle_color);
title('Twitch around twitch')
xlabel('Time (sec)')
ylim([0 .05])

figure(20)
plotmeanandsem(mean_psth_change_in_state_around_twitch,xvector,twitch_color);
title('State change around twitches')

figure(30)
plotmeanandsem(mean_psth_change_in_state_around_spindle,xvector,spindle_color);
title('State change around spindles')

% figure(40)
% % hold off
% scatter(median_amount_of_twitches,median_amount_of_spindles)
% xlabel('Median number of twitches')
% ylabel('Median number of spindles')
% hold on
% errorbar(median_amount_of_twitches,median_amount_of_spindles,NEG_spindles,POS_spindles,NEG_twitches,POS_twitches,'.')
[R,P] = corrcoef(median_amount_of_twitches,median_amount_of_spindles);
R_2 = R.*R;
% text(20,20,['R^2 = ',num2str(R_2(1,2))])
toc
data_about_transitions = orderfields(data_about_transitions);
fn_trans = fieldnames(data_about_transitions);
%% Save figures
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\19062023 Labtalk 1\Matlab figures\Spindles vs Twitches';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Spindles_vs_twitches';

figure(10)
figName = 'psth_of_spindle_and_twitch_around_eachoter_only_mean';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(20)
figName = 'State_change_around_twitches';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(30)
figName = 'State_change_around_spindles';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(40)
figName = 'Scatterplot_median_amount_of_twitches_vs_spindles';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

% figure(50)
% figName = 'Sleep_states_around_twitches';
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)
% 
% figure(51)
% figName = 'Sleep_states_around_spindles';
% filePath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(52)
figName = 'Number_of_twitches';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(53)
figName = 'Number_of_spindles';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(60)
figName = 'Duration_of_spindles';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(70)
figName = 'Duration_of_twitches';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(100)
figName = 'psth_of_spindle_and_twitch_around_eachoter';
filePath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(filePath)

%%
rand_color(1,:) = [0 0.4470 0.7410];
rand_color(2,:) = [0.9290 0.6940 0.1250];
rand_color(3,:) = [0.4940 0.1840 0.5560];
% rand_color(4,:) = [0.4660 0.6740 0.1880];
% rand_color(5,:) = [0.3010 0.7450 0.9330];
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\19062023 Labtalk 1\Matlab figures\pie_charts_twitch_and_spindle_distribution';
folderPath ='\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\pie_charts_twitch_and_spindle_distribution';
for imouse = Mouse_nrs
    figNameTwitch = ['pie_twitches_sleep_stage_mouse_nr_',num2str(imouse)];
    figNameSpindle = ['pie_spindles_sleep_stage_mouse_nr_',num2str(imouse)];
    figNameSleepDistr = ['pie_sleep_stage_mouse_nr_',num2str(imouse)];
    
    figure(1)
    spindle_distr_sleep = sum_spindle_stage_counter(imouse,:);
%     spindle_distr_sleep(5) = 0;
    hPieComponentHandles = pie(spindle_distr_sleep,sleep_stages);
    for k = 1 : length(sleep_stages)
      pieColorMap = rand_color(k,:);  % Color for this segment.
      set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
    end
    filePath = fullfile(folderPath,figNameSpindle);
    MakeSuitableForIllustratorAndSaveFigure(filePath)
    sum(sum_spindle_stage_counter,2)

    figure(2)
    hPieComponentHandles = pie(sum_twitch_stage_counter(imouse,:),sleep_stages);
    for k = 1 : length(sleep_stages)
      pieColorMap = rand_color(k,:);  % Color for this segment.
      set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
    end
    filePath = fullfile(folderPath,figNameTwitch);
    MakeSuitableForIllustratorAndSaveFigure(filePath)
    sum(sum_twitch_stage_counter,2)

    figure(3)
    hPieComponentHandles = pie(sum_sleep_stage_counter(imouse,:),sleep_stages);
    for k = 1 : length(sleep_stages)
      pieColorMap = rand_color(k,:);  % Color for this segment.
      set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
    end
    filePath = fullfile(folderPath,figNameSleepDistr);
    MakeSuitableForIllustratorAndSaveFigure(filePath)
    (sum(sum_sleep_stage_counter,2)./fs)./60
end

%% make figure for all together
% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\19062023 Labtalk 1\Matlab figures\pie_charts_twitch_and_spindle_distribution';
folderPath ='\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\pie_charts_twitch_and_spindle_distribution';

figNameTwitch = ['pie_twitches_sleep_stage_mouse_nr_all_together'];
figNameSpindle = ['pie_spindles_sleep_stage_mouse_nr_all_together'];
figNameSleepDistr = ['pie_sleep_stage_mouse_nr_all_together'];

figure(1)
sum_spindle_stage_counter(:,1) = 0;
hPieComponentHandles = pie(sum(sum_spindle_stage_counter,1),sleep_stages);
for k = 1 : length(sleep_stages)
    pieColorMap = rand_color(k,:);  % Color for this segment.
    set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
end
filePath = fullfile(folderPath,figNameSpindle);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(2)
sum_twitch_stage_counter(:,1) = 0;
hPieComponentHandles = pie(sum(sum_twitch_stage_counter,1),sleep_stages);
for k = 1 : length(sleep_stages)
    pieColorMap = rand_color(k,:);  % Color for this segment.
    set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
end
filePath = fullfile(folderPath,figNameTwitch);
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(3)
hPieComponentHandles = pie(sum(sum_sleep_stage_counter,1),sleep_stages);
for k = 1 : length(sleep_stages)
    pieColorMap = rand_color(k,:);  % Color for this segment.
    set(hPieComponentHandles(k*2-1), 'FaceColor', pieColorMap);
end
filePath = fullfile(folderPath,figNameSleepDistr);
MakeSuitableForIllustratorAndSaveFigure(filePath)



%% make percentages 
clc
total_sleep_spindles = sum(spindle_stage_counter,2);
total_sleep_twitches = sum(twitch_stage_counter,2);
total_sleep_stages = sum(sleep_stage_counter,2);
clear sleep_stages
% sleep_stages(1) = categorical("NREM1");
% sleep_stages(2) = categorical("NREM2");
% sleep_stages(3) = categorical("NREM3");
% sleep_stages(4) = categorical("REM");
% sleep_stages(5) = categorical("Wake");

sleep_stages(1) = categorical("NREM");
sleep_stages(2) = categorical("REM");
sleep_stages(3) = categorical("Wake");


for i=1:length(Mouse_nrs)
    for iss = 1:length(sleep_stages)
        sleep_stage_perc(i,iss) = sleep_stage_counter(i,iss)/total_sleep_stages(i);
%         spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/total_sleep_spindles(i);
%         twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/total_sleep_twitches(i);

%         spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/total_sleep_spindles(i)/sleep_stage_perc(i,iss);
%         twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/total_sleep_twitches(i)/sleep_stage_perc(i,iss);

%         spindle_stage_perc(i,iss) = spindle_stage_counter(i,iss)/spindle_stage_counter(i,5);
%         twitch_stage_perc(i,iss) = twitch_stage_counter(i,iss)/twitch_stage_counter(i,5);

        spindle_stage_freq(i,iss) = 60*fs*spindle_stage_counter(i,iss)/sleep_stage_counter(i,iss);
        twitch_stage_freq(i,iss) = 60*fs*twitch_stage_counter(i,iss)/sleep_stage_counter(i,iss);
    end
end
spindle_stage_perc(sleep_stage_perc==0) = nan;
twitch_stage_perc(sleep_stage_perc==0) = nan;


% folderPath = 'C:\Users\staf\iCloudDrive\PhD\Presentations\19062023 Labtalk 1\Matlab figures\Sleep stages';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Sleep stages';

figure(1)
makebarplot(spindle_stage_freq,sleep_stages,rand_color)
title('Spindles/minute per stage')
filePath = fullfile(folderPath,'Spindles_per_min_per_sleep_stage');
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(2)
makebarplot(twitch_stage_freq,sleep_stages,rand_color)
title('Twitches/minute per stage')
filePath = fullfile(folderPath,'Twitches_per_min_per_sleep_stage');
MakeSuitableForIllustratorAndSaveFigure(filePath)

figure(3)
makebarplot(sleep_stage_perc,sleep_stages,rand_color)
ylim([0 1])
title('Time spent in sleep stage')
filePath = fullfile(folderPath,'Sleep_stage_distribution_bar_plot');
MakeSuitableForIllustratorAndSaveFigure(filePath)
%%
mean(sleep_stage_perc*100)
std(sleep_stage_perc*100)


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





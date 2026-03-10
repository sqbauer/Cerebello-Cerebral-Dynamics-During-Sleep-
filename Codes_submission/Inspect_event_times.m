%% Inspect events

clearvars -except data* keep_all*
n_sec = 2;
colorcode = [120 250 30]./255;

for i = 9%:length(data)
    fs = data(i).fs;
    window = n_sec*fs;
    timeWindowSpindles = 0.5*fs;
    tv = createtimevector(data(i).M1,fs);

    spindle_onset = keep_all_event_times(i).SpindleOutput.idx_start;
    spindle_offset = keep_all_event_times(i).SpindleOutput.idx_end;
    
    twitch_onset = keep_all_event_times(i).TwitchOutput.idx_start;
    twitch_offset = keep_all_event_times(i).TwitchOutput.idx_end;
    
    cbspindle_onset = keep_all_event_times(i).SpindleCbOutput.idx_start;
    cbspindle_offset = keep_all_event_times(i).SpindleCbOutput.idx_end;
    
    % get double spindle (both in M1 and cb)
    [dspindle_onset, dspindle_offset] = getDSpindles(spindle_onset,spindle_offset,cbspindle_onset,cbspindle_offset,tv);
    perc_spindle_with_cb_spindle(1,i) = 100*length(dspindle_onset)/length(spindle_onset);
    perc_spindle_with_cb_spindle(2,i) = 100*length(dspindle_onset)/length(cbspindle_onset);

    % get ripple onsets
    ripple_onset = keep_all_event_times(i).RippleOutput.idx_start;
    cbripple_onset = keep_all_event_times(i).RippleCbOutput.idx_start;
    hipripple_onset = keep_all_event_times(i).RippleHipOutput.idx_start;

    % M1
    [twitch_during_spindle, spindle_onset_with_twitch, spindle_offset_with_twitch] = findEventsBetweenOnsetAndOffset(spindle_onset,spindle_offset,twitch_onset);
    [ripple_during_spindle, spindle_onset_with_ripple, spindle_offset_with_ripple] = findEventsBetweenOnsetAndOffset(spindle_onset,spindle_offset,ripple_onset);
    [hipripple_during_spindle, spindle_onset_with_hipripple, spindle_offset_with_hipripple] = findEventsBetweenOnsetAndOffset(spindle_onset,spindle_offset,hipripple_onset);
   
    perc_twitch_during_spindle(i) = 100*length(spindle_onset_with_twitch)/length(spindle_onset);
    perc_ripple_during_spindle(i) = 100*length(spindle_onset_with_ripple)/length(spindle_onset);
    perc_hip_ripple_during_spindle(i) = 100*length(spindle_onset_with_hipripple)/length(spindle_onset);

    [lia, locb] = ismember(spindle_onset_with_twitch,spindle_onset_with_ripple);
    perc_of_spindles_with_twitch_and_ripple(i) = 100*sum(lia)./length(lia);
    spindle_onset_with_twitch_and_ripple = spindle_onset_with_twitch(lia);
    spindle_offset_with_twitch_and_ripple = spindle_offset_with_twitch(lia);
    
    [hiplia, hiplocb] = ismember(spindle_onset_with_twitch,spindle_onset_with_hipripple);
    perc_of_spindles_with_twitch_and_hipripple(i) = 100*sum(hiplia)./length(hiplia);
    
    perc_spindles_with_twitch_and_ripple(i) = 100*sum(lia)/length(spindle_onset);
    % Cb
    [twitch_during_cbspindle, cbspindle_onset_with_twitch, cbspindle_offset_with_twitch] = findEventsBetweenOnsetAndOffset(cbspindle_onset,cbspindle_offset,twitch_onset);
    [ripple_during_cbspindle, cbspindle_onset_with_ripple, cbspindle_offset_with_ripple] = findEventsBetweenOnsetAndOffset(cbspindle_onset,cbspindle_offset,cbripple_onset);
    [hipripple_during_cbspindle, cbspindle_onset_with_hipripple, cbspindle_offset_with_hipripple] = findEventsBetweenOnsetAndOffset(cbspindle_onset,cbspindle_offset,hipripple_onset);
   
    perc_twitch_during_cbspindle(i) = 100*length(cbspindle_onset_with_twitch)/length(cbspindle_onset);
    perc_ripple_during_cbspindle(i) = 100*length(cbspindle_onset_with_ripple)/length(cbspindle_onset);
    perc_hip_ripple_during_cbspindle(i) = 100*length(cbspindle_onset_with_hipripple)/length(cbspindle_onset);
    
    [cblia, cblocb] = ismember(cbspindle_onset_with_twitch,cbspindle_onset_with_ripple);
    perc_of_cbspindles_with_twitch_and_cbripple(i) = 100*sum(cblia)./length(cblia);
    cbspindle_onset_with_twitch_and_ripple = cbspindle_onset_with_twitch(cblia);
    cbspindle_offset_with_twitch_and_ripple = cbspindle_offset_with_twitch(cblia);

    [hipcblia, hipcblocb] = ismember(cbspindle_onset_with_twitch,cbspindle_onset_with_hipripple);
    perc_of_cbspindles_with_twitch_and_hipripple(i) = 100*sum(hipcblia)./length(hipcblia);

    perc_cbspindles_with_twitch_and_ripple(i) = 100*sum(cblia)/length(cbspindle_onset);

    % spindles in both M1 and cb
    [twitch_during_dspindle, dspindle_onset_with_twitch, dspindle_offset_with_twitch] = findEventsBetweenOnsetAndOffset(dspindle_onset,dspindle_offset,twitch_onset);
    [ripple_during_dspindle, dspindle_onset_with_ripple, dspindle_offset_with_ripple] = findEventsBetweenOnsetAndOffset(dspindle_onset,dspindle_offset,ripple_onset);
    [cbripple_during_dspindle, dspindle_onset_with_cbripple, dspindle_offset_with_cbripple] = findEventsBetweenOnsetAndOffset(dspindle_onset,dspindle_offset,cbripple_onset);
    [hipripple_during_dspindle, dspindle_onset_with_hipripple, dspindle_offset_with_hipripple] = findEventsBetweenOnsetAndOffset(dspindle_onset,dspindle_offset,hipripple_onset);
   
    perc_twitch_during_dspindle(i) = 100*length(dspindle_onset_with_twitch)/length(dspindle_onset);
    perc_ripple_during_dspindle(i) = 100*length(dspindle_onset_with_ripple)/length(dspindle_onset);
    perc_cbripple_during_dspindle(i) = 100*length(dspindle_onset_with_cbripple)/length(dspindle_onset);
    perc_hip_ripple_during_dspindle(i) = 100*length(dspindle_onset_with_hipripple)/length(dspindle_onset);
    
    [liads, locbds] = ismember(dspindle_onset_with_twitch,dspindle_onset_with_ripple);
    perc_of_dspindles_with_twitch_and_ripple(i) = 100*sum(liads)./length(liads);
    dspindle_with_twitch_and_ripple_onset = dspindle_onset_with_twitch(liads);
    dspindle_with_twitch_and_ripple_offset = dspindle_offset_with_twitch(liads);


    [hipcbliads, hipcblocbds] = ismember(dspindle_onset_with_twitch,dspindle_onset_with_hipripple);
    perc_of_dspindles_with_twitch_and_hipripple(i) = 100*sum(hipcbliads)./length(hipcbliads);
    
    [cbliads, cblocbds] = ismember(dspindle_onset_with_twitch,dspindle_onset_with_cbripple);
    perc_of_dspindles_with_twitch_and_cbripple(i) = 100*sum(cbliads)./length(cbliads);

    perc_dspindles_with_twitch_and_ripple(i) = 100*sum(liads)/length(dspindle_onset);

    
%     %% plot figure with spindle showing both twitch and ripple
% try
%         fs = data(i).fs;
%         % EMG
%         emg = data(i).emg;
%         if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
%             emg = emg-data(i).(data(i).ref_emg);
%         end
%         emg = filter_staf(emg,fs,150,0,5);
% 
%         % EEG
%         eeg = data(i).M1;
%         if ~isempty(data(i).ref)
%             eeg = eeg-data(i).(data(i).ref);
%             %             eeg = filter_staf(eeg,fs,0.5,30,5);
%         end
%         
%         % CB
%         if ~isempty(data(i).cb1)
%             if contains(data(i).ref_cb,'cb1')
%                 cb = data(i).cb2;
%             else
%                 cb = data(i).cb1;
%             end
%         else
%             cb = data(i).cb2;
%         end
% 
%         if ~isempty(data(i).ref_cb) && ~ismissing(data(i).ref_cb)
%             cb = cb-data(i).(data(i).ref);
%         end
%         tv = createtimevector(eeg,fs);
% 
%     figure(1)
%     ax(1) = subplot(1,1,1);
%     hold off
%     plot(tv,eeg,'k')
%     hold on
%     scatter(tv(spindle_onset),eeg(spindle_onset),'ro','filled')
%     scatter(tv(spindle_offset),eeg(spindle_offset),'ro')
%     scatter(tv(ripple_onset),eeg(ripple_onset),'g.')
%     xline(tv(spindle_onset_with_twitch_and_ripple))
%     title(num2str(i))
% 
%     figure(2)
%     ax(2) = subplot(1,1,1);
%     hold off
%     plot(tv,cb,'k')
%     hold on
%     scatter(tv(cbspindle_onset),cb(cbspindle_onset),'ro','filled')
%     scatter(tv(cbripple_onset),cb(cbripple_onset),'g.')
%     scatter(tv(cbspindle_offset),cb(cbspindle_offset),'ro')
%     xline(tv(cbspindle_onset_with_twitch_and_ripple))
% 
%     figure(3)
%     ax(3) = subplot(1,1,1);
%     hold off
%     rect_emg=rectify(emg,fs);
%     plot(tv,rect_emg,'b')
%     hold on
%     scatter(tv(twitch_onset),rect_emg(twitch_onset),'ro','filled')
% 
%     linkaxes(ax,'x')
%     
%     for ii=1:length(spindle_onset_with_twitch_and_ripple)
%         xlim([tv(spindle_onset_with_twitch_and_ripple(ii))-.1 tv(spindle_offset_with_twitch_and_ripple(ii))+.1])
%         title(num2str(ii))
%         pause(2)
%     end
% catch me
%     disp(me.message)
% end

end
%%
figure(1),boxplot_unpaired_sb(perc_of_spindles_with_twitch_and_ripple)
ylim([0 100])
title('Perc of finding a ripple when a twitch occurs during a spindle')

% figure(2),boxplot_unpaired_sb(perc_of_spindles_with_twitch_and_hipripple)
% ylim([0 100])
% title('Perc of finding a hippocampal ripple when a twitch occurs during a spindle')

figure(3),boxplot_unpaired_sb(perc_of_cbspindles_with_twitch_and_cbripple)
ylim([0 100])
title('Perc of finding a ripple when a twitch occurs during a cb spindle')

% figure(4),boxplot_unpaired_sb(perc_of_cbspindles_with_twitch_and_hipripple)
% ylim([0 100])
% title('Perc of finding a hippocampal ripple when a twitch occurs during a cb spindle')

figure(5),boxplot_unpaired_sb(perc_of_dspindles_with_twitch_and_ripple)
ylim([0 100])
title('Perc of finding a ripple when a twitch occurs during a cb spindle')

% figure(6),boxplot_unpaired_sb(perc_of_dspindles_with_twitch_and_hipripple)
% ylim([0 100])
% title('Perc of finding a hippocampal ripple when a twitch occurs during a cb spindle')

figure(7),boxplot_unpaired_sb(perc_of_dspindles_with_twitch_and_cbripple)
ylim([0 100])
title('Perc of finding a ripple when a twitch occurs during a cb spindle')

colorcodes(1,:) = [237 177 32]./255;
colorcodes(2,:) = [57 170 215]./255;
colorcodes(3,:) = [150 177 115]./255;
colorcodes(4,:) = [237 177 115]./255;

matrix_twitch_during_spindle(1,:) = perc_twitch_during_spindle;
matrix_twitch_during_spindle(2,:) = perc_twitch_during_cbspindle;
matrix_twitch_during_spindle(3,:) = perc_twitch_during_dspindle;

clear matrix_ripple_when_spindle_and_twitch
matrix_ripple_when_spindle_and_twitch(1,:) = perc_of_spindles_with_twitch_and_ripple;
% matrix_ripple_when_spindle_and_twitch(2,:) = perc_of_dspindles_with_twitch_and_ripple;
matrix_ripple_when_spindle_and_twitch(2,:) = perc_of_cbspindles_with_twitch_and_cbripple;
% matrix_ripple_when_spindle_and_twitch(4,:) = perc_of_dspindles_with_twitch_and_cbripple;

matrix_spindles_with_twitch_and_ripple(1,:) = perc_spindles_with_twitch_and_ripple;
matrix_spindles_with_twitch_and_ripple(2,:) = perc_cbspindles_with_twitch_and_ripple;
matrix_spindles_with_twitch_and_ripple(3,:) = perc_dspindles_with_twitch_and_ripple;


mouse_nrs = [data.Mouse];
%%
close all
avg_twitch_during_spindle  = avgMatrixPerMouse(matrix_twitch_during_spindle,mouse_nrs);
avg_spindle_with_cb_spindle = avgMatrixPerMouse(perc_spindle_with_cb_spindle,mouse_nrs);
avg_matrix_ripple_when_spindle_and_twitch = avgMatrixPerMouse(matrix_ripple_when_spindle_and_twitch,mouse_nrs);
avg_matrix_spindles_with_twitch_and_ripple = avgMatrixPerMouse(matrix_spindles_with_twitch_and_ripple,mouse_nrs);

figure
boxplot_unpaired_sb(avg_twitch_during_spindle',colorcodes)
ylim([0 100])

figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Event_time_inspection\Perc_twitch_during_spindles';
% MakeSuitableForIllustratorAndSaveFigure(figPath)

figure
boxplot_unpaired_sb(avg_spindle_with_cb_spindle',colorcodes)
ylim([0 100])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Event_time_inspection\Perc_double_during_spindles';
% MakeSuitableForIllustratorAndSaveFigure(figPath)

colorcodes(1,:) = [237 177 32]./255;
colorcodes(2,:) = [57 170 215]./255;
colorcodes(3,:) = [150 177 215]./255;
colorcodes(4,:) = [237 177 115]./255;

figure
boxplot_unpaired_sb(avg_matrix_ripple_when_spindle_and_twitch',colorcodes)
ylim([0 100])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Event_time_inspection\Perc_ripple_when_spindle_and_ripple';
% MakeSuitableForIllustratorAndSaveFigure(figPath)
pointplot_sb(avg_matrix_ripple_when_spindle_and_twitch')

figure
boxplot_unpaired_sb(avg_matrix_spindles_with_twitch_and_ripple',colorcodes)
ylim([0 100])
figPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Event_time_inspection\Perc_ripple_when_spindle_and_ripple';
% MakeSuitableForIllustratorAndSaveFigure(figPath)

%%
mouse_nrs = [data.Mouse];
counter = 0;
for i=unique(mouse_nrs)
    counter = counter + 1;
    matrix1(counter,:) = mean(matrix_twitch_during_spindle(1:2,find(mouse_nrs==i)),2);
end
pointplot_sb(matrix1')

%% save figures with examples of spindles/twitch/ripple
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Event_time_inspection\Example_sequence';
extra_string = 'Sequence_example_only_in_M1';

figure(1)
figName = ['M1_signal_',num2str(i),'_',extra_string];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(2)
figName = ['Cb_signal_',num2str(i),'_',extra_string];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(3)
figName = ['EMG_signal_',num2str(i),'_',extra_string];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)


%%




function avg_matrix = avgMatrixPerMouse(matrix,mouse_nrs)
counter = 0;

for i=unique(mouse_nrs)
    counter = counter + 1;
    avg_matrix(counter,:) = mean(matrix(:,find(mouse_nrs==i)),2,'omitnan');
end
end

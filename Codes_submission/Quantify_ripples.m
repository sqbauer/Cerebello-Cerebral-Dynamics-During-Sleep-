% load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\struct_7_mice_24_blocks_selected_based_on_data_quality_labtalk2.mat')
% load('C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\DataSets\keep_all_event_times_sleep_analysis_05_cb_and_m1_spindles_V02.mat')

%% quantify ripple events

clearvars -except data keep_*
rip_freq = zeros(3,length(data));
rip_freq_of_event_rem = rip_freq;
rip_freq_of_event_nrem = rip_freq;
rip_freq_of_event_nrem1 = rip_freq;
rip_freq_of_event_nrem2 = rip_freq;
rip_freq_of_event_nrem3 = rip_freq;

rip_dur = rip_freq;

for i=1:length(data)
    if isempty(keep_all_event_times(i).mousenr)

         rip_freq(1,i) = nan;
         rip_freq(2,i) = nan;
         rip_freq(3,i) = nan;

         rip_dur(1,i) = nan;
         rip_dur(2,i) = nan;
         rip_dur(3,i) = nan;
         
        rip_freq_of_event_rem(1,i)= nan;
        rip_freq_of_event_nrem(1,i)= nan;
        rip_freq_of_event_nrem1(1,i)= nan;
        rip_freq_of_event_nrem2(1,i)= nan;
        rip_freq_of_event_nrem3(1,i)= nan;
        num_events_rem(i)= nan;
        total_events_nrem(i) = nan; 
        
        rip_freq_of_event_rem(2,i)= nan;
        rip_freq_of_event_nrem(2,i)= nan;
        rip_freq_of_event_nrem1(2,i)= nan;
        rip_freq_of_event_nrem2(2,i)= nan;
        rip_freq_of_event_nrem3(2,i)= nan;
        num_events_remCb(i)= nan;
        total_events_nremCb(i)= nan;

        rip_freq_of_event_rem(3,i)= nan;
        rip_freq_of_event_nrem(3,i)= nan;
        rip_freq_of_event_nrem1(3,i)= nan;
        rip_freq_of_event_nrem2(3,i)= nan;
        rip_freq_of_event_nrem3(3,i)= nan;
        num_events_remHip(i)= nan;
        total_events_nremHip(i)= nan;
        continue
    end
    rip_freq(1,i) = mean(keep_all_event_times(i).RippleOutput.cycleFreq);
    rip_freq(2,i) = mean(keep_all_event_times(i).RippleCbOutput.cycleFreq);
    rip_freq(3,i) = mean(keep_all_event_times(i).RippleHipOutput.cycleFreq);
    
    rip_dur(1,i) = mean(keep_all_event_times(i).RippleOutput.duration_event);
    rip_dur(2,i) = mean(keep_all_event_times(i).RippleCbOutput.duration_event);
    rip_dur(3,i) = mean(keep_all_event_times(i).RippleHipOutput.duration_event);
    
    sleep_scores = data(i).sleep_scores;
    sleep_scores(sleep_scores=='NREM1') = "NREM2";
    [rip_freq_of_event_rem(1,i), rip_freq_of_event_nrem(1,i), rip_freq_of_event_nrem1(1,i), rip_freq_of_event_nrem2(1,i), rip_freq_of_event_nrem3(1,i), num_events_rem(i), total_events_nrem(i)]  = freqEvent(keep_all_event_times(i).RippleOutput.idx_start,sleep_scores);
    [rip_freq_of_event_rem(2,i), rip_freq_of_event_nrem(2,i), rip_freq_of_event_nrem1(2,i), rip_freq_of_event_nrem2(2,i), rip_freq_of_event_nrem3(2,i), num_events_remCb(i), total_events_nremCb(i)]  = freqEvent(keep_all_event_times(i).RippleCbOutput.idx_start,sleep_scores);
    [rip_freq_of_event_rem(3,i), rip_freq_of_event_nrem(3,i), rip_freq_of_event_nrem1(3,i), rip_freq_of_event_nrem2(3,i), rip_freq_of_event_nrem3(3,i), num_events_remHip(i), total_events_nremHip(i)]  = freqEvent(keep_all_event_times(i).RippleHipOutput.idx_start,sleep_scores);
end

%%
close all
colorcodes(1,:) = [237 177 32]./255;
colorcodes(2,:) = [57 170 215]./255;
colorcodes(3,:) = [15 177 32]./255;
mouse_nrs = [data.Mouse];
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Quantify_ripples'; 
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Quantify_ripples'; 
saveFig = 0;

avg_freq = avgMatrixPerMouse(rip_freq,mouse_nrs);
figure
boxplot_sb(avg_freq',colorcodes)
ylim([125 140])
figName = 'Mean_freq_of_rip_per_loc';
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

avg_dur = avgMatrixPerMouse(rip_dur,mouse_nrs);
figure
boxplot_sb(avg_dur',colorcodes)
ylim([20 40])
figName = 'Mean_dur_of_rip_per_loc';
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

avg_rem_rip = avgMatrixPerMouse(rip_freq_of_event_rem,mouse_nrs);
figure
boxplot_sb(avg_rem_rip',colorcodes)
ylim([0 8])
figName = 'Event_freq_rip_rem';
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end

avg_nrem_rip = avgMatrixPerMouse(rip_freq_of_event_nrem,mouse_nrs);
figure
boxplot_sb(avg_nrem_rip',colorcodes)
ylim([0 16])
figName = 'Event_freq_rip_nrem';
if saveFig == 1; MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath,figName)); end
%%
disp('Frequency')
[statsTable_avg_freq, posthocTbl_avg_freq] = test3LocationRMANOVA(avg_freq);
disp('Duration')
[statsTable_avg_dur, posthocTbl_avg_dur] = test3LocationRMANOVA(avg_dur);
disp('REM Ripples')
[statsTable_rem_rip, posthocTbl_rem_rip] = test3LocationRMANOVA(avg_rem_rip);
disp('NREM Ripples')
[statsTable_nrem_rip, posthocTbl_nrem_rip] = test3LocationRMANOVA(avg_nrem_rip);

varName = 'stats_quantification_ripple.mat';
varPath = fullfile(folderPath,varName);
save(varPath,"statsTable_nrem_rip","posthocTbl_nrem_rip","posthocTbl_rem_rip","statsTable_rem_rip","statsTable_avg_freq","posthocTbl_avg_freq","statsTable_avg_dur","posthocTbl_avg_dur")

%%
clc

colToUse = 1;
disp('MC')
disp(['Amount of NREM ripples <', num2str(sum(total_events_nrem,'omitnan')),'>'])
disp(['Amount of REM ripples <', num2str(sum(num_events_rem,'omitnan')),'>'])
disp(['Duration of ripples. Min <', ...
    num2str(min(avg_dur(:,colToUse),[],'omitnan')),'> ms to max <', ...
    num2str(max(avg_dur(:,colToUse),[],'omitnan')),'> ms'])

disp(['Duration of ripples. Mean <', ...
    num2str(mean(avg_dur(:,colToUse),'omitnan')),'> ms with standard deviation <', ...
    num2str(std(avg_dur(:,colToUse),'omitnan')),'> ms and median <', ...
    num2str(median(avg_dur(:,colToUse),'omitnan')),'> ms'])

disp(['Frequency within ripples. Min <', ...
    num2str(min(avg_freq(:,colToUse),[],'omitnan')),'> Hz to max <', ...
    num2str(max(avg_freq(:,colToUse),[],'omitnan')),'> Hz'])

disp(['Frequency within ripples. Mean <', ...
    num2str(mean(avg_freq(:,colToUse),'omitnan')),'> Hz with standard deviation <', ...
    num2str(std(avg_freq(:,colToUse),'omitnan')),'> Hz and median <', ...
    num2str(median(avg_freq(:,colToUse),'omitnan')),'> Hz'])

disp(['Frequency of ripples REM. Min <', ...
    num2str(min(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. REM Mean <', ...
    num2str(mean(avg_rem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_rem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_rem_rip(:,colToUse),'omitnan')),'> events/min'])

disp(['Frequency of ripples NREM. Min <', ...
    num2str(min(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. NREM Mean <', ...
    num2str(mean(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min'])



colToUse = 2;
disp('CB')
disp(['Amount of NREM ripples <', num2str(sum(total_events_nremCb,'omitnan')),'>'])
disp(['Amount of REM ripples <', num2str(sum(num_events_remCb,'omitnan')),'>'])
disp(['Duration of ripples. Min <', ...
    num2str(min(avg_dur(:,colToUse),[],'omitnan')),'> ms to max <', ...
    num2str(max(avg_dur(:,colToUse),[],'omitnan')),'> ms'])

disp(['Duration of ripples. Mean <', ...
    num2str(mean(avg_dur(:,colToUse),'omitnan')),'> ms with standard deviation <', ...
    num2str(std(avg_dur(:,colToUse),'omitnan')),'> ms and median <', ...
    num2str(median(avg_dur(:,colToUse),'omitnan')),'> ms'])

disp(['Frequency within ripples. Min <', ...
    num2str(min(avg_freq(:,colToUse),[],'omitnan')),'> Hz to max <', ...
    num2str(max(avg_freq(:,colToUse),[],'omitnan')),'> Hz'])

disp(['Frequency within ripples. Mean <', ...
    num2str(mean(avg_freq(:,colToUse),'omitnan')),'> Hz with standard deviation <', ...
    num2str(std(avg_freq(:,colToUse),'omitnan')),'> Hz and median <', ...
    num2str(median(avg_freq(:,colToUse),'omitnan')),'> Hz'])

disp(['Frequency of ripples REM. Min <', ...
    num2str(min(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. REM Mean <', ...
    num2str(mean(avg_rem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_rem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_rem_rip(:,colToUse),'omitnan')),'> events/min'])

disp(['Frequency of ripples NREM. Min <', ...
    num2str(min(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. NREM Mean <', ...
    num2str(mean(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min'])


colToUse = 3;
disp('Hip')
disp(['Amount of NREM ripples <', num2str(sum(total_events_nremHip,'omitnan')),'>'])
disp(['Amount of REM ripples <', num2str(sum(num_events_remHip,'omitnan')),'>'])
disp(['Duration of ripples. Min <', ...
    num2str(min(avg_dur(:,colToUse),[],'omitnan')),'> ms to max <', ...
    num2str(max(avg_dur(:,colToUse),[],'omitnan')),'> ms'])

disp(['Duration of ripples. Mean <', ...
    num2str(mean(avg_dur(:,colToUse),'omitnan')),'> ms with standard deviation <', ...
    num2str(std(avg_dur(:,colToUse),'omitnan')),'> ms and median <', ...
    num2str(median(avg_dur(:,colToUse),'omitnan')),'> ms'])

disp(['Frequency within ripples. Min <', ...
    num2str(min(avg_freq(:,colToUse),[],'omitnan')),'> Hz to max <', ...
    num2str(max(avg_freq(:,colToUse),[],'omitnan')),'> Hz'])

disp(['Frequency within ripples. Mean <', ...
    num2str(mean(avg_freq(:,colToUse),'omitnan')),'> Hz with standard deviation <', ...
    num2str(std(avg_freq(:,colToUse),'omitnan')),'> Hz and median <', ...
    num2str(median(avg_freq(:,colToUse),'omitnan')),'> Hz'])

disp(['Frequency of ripples REM. Min <', ...
    num2str(min(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_rem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. REM Mean <', ...
    num2str(mean(avg_rem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_rem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_rem_rip(:,colToUse),'omitnan')),'> events/min'])

disp(['Frequency of ripples NREM. Min <', ...
    num2str(min(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min to max <', ...
    num2str(max(avg_nrem_rip(:,colToUse),[],'omitnan')),'> events/min'])

disp(['Frequency of ripples. NREM Mean <', ...
    num2str(mean(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min with standard deviation <', ...
    num2str(std(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min and median <', ...
    num2str(median(avg_nrem_rip(:,colToUse),'omitnan')),'> events/min'])

function avg_matrix = avgMatrixPerMouse(matrix,mouse_nrs)
counter = 0;

for i=unique(mouse_nrs)
    counter = counter + 1;
    avg_matrix(counter,:) = mean(matrix(:,find(mouse_nrs==i)),2,'omitnan');
end
end

function [freq_of_event_rem, freq_of_event_nrem, freq_of_event_nrem1, freq_of_event_nrem2, freq_of_event_nrem3, num_events_rem, total_events_nrem]  = freqEvent(idx_start,sleep_scores)
    sleep_state_event = sleep_scores(idx_start);

    num_events_rem = length(find(sleep_state_event=='REM'));
    num_events_nrem1 = length(find(sleep_state_event=='NREM1'));
    num_events_nrem2 = length(find(sleep_state_event=='NREM2'));
    num_events_nrem3 = length(find(sleep_state_event=='NREM3'));
    
    amount_of_rem = length(find(sleep_scores=='REM'));
    amount_of_nrem1 = length(find(sleep_scores=='NREM1'));
    amount_of_nrem2 = length(find(sleep_scores=='NREM2'));
    amount_of_nrem3 = length(find(sleep_scores=='NREM3'));
    
    freq_of_event_rem = 1000*60*num_events_rem / amount_of_rem;
    freq_of_event_nrem1 = 1000*60*num_events_nrem1 / amount_of_nrem1;
    freq_of_event_nrem2 = 1000*60*num_events_nrem2 / amount_of_nrem2;
    freq_of_event_nrem3 = 1000*60*num_events_nrem3 / amount_of_nrem3;

    total_events_nrem = num_events_nrem1 + num_events_nrem2 + num_events_nrem3;
    total_amount_nrem = amount_of_nrem1 + amount_of_nrem2 +amount_of_nrem3; 

    freq_of_event_nrem = 1000*60*total_events_nrem / total_amount_nrem;
    
end

% function statsTable = test3LocationRMANOVA(dataMatrix)
%     % dataMatrix should be Nx3 (e.g., 7x3)
%     if size(dataMatrix,2) ~= 3
%         error('Input must be an N×3 matrix: rows = animals, columns = locations');
%     end
% 
%     % Make a table with one row per subject
%     T = array2table(dataMatrix, ...
%        'VariableNames', {'Loc1','Loc2','Loc3'});
% 
%     % Define the repeated measures design
%     % WithinDesign must match the 3 location conditions
%     Within = table([1;2;3], 'VariableNames', {'Location'});
% 
%     % Fit repeated measures model (no between factor)
%     rm = fitrm(T, 'Loc1-Loc3 ~ 1', 'WithinDesign', Within);
% 
%     % Run repeated measures ANOVA
%     statsTable = ranova(rm);
% 
%     disp(statsTable);
% 
%     % Optional: report whether main effect Location is significant
%     p = statsTable.pValue(1);  % first row is the Location effect
%     if p < 0.05
%         fprintf('Significant effect of location (p = %.4f)\n', p);
%     else
%         fprintf('No significant effect of location (p = %.4f)\n', p);
%     end
% end

function [statsTable, posthocTbl] = test3LocationRMANOVA(dataMatrix)

    % dataMatrix: N animals × 3 locations
    if size(dataMatrix,2) ~= 3
        error('Input must be N×3: rows = animals, columns = locations');
    end

    % Make table
    T = array2table(dataMatrix, ...
        'VariableNames', {'Loc1','Loc2','Loc3'});

    % Define within-subject factor
    Within = table([1 2 3]', 'VariableNames', {'Location'});

    % Fit repeated measures model
    rm = fitrm(T, 'Loc1-Loc3 ~ 1', 'WithinDesign', Within);

    % Check sphericity
    mT = mauchly(rm);
    fprintf('Mauchly''s test p = %.4f\n', mT.pValue);

    % Omnibus test
    statsTable = ranova(rm);
    disp(statsTable);

    % Initialize output
    posthocTbl = [];

    % If overall effect is significant/trending, do post-hoc
    if statsTable.pValue(1) < 0.05
        disp('Pairwise post-hoc comparisons (with default multiple-comparisons control):');
        posthocTbl = multcompare(rm,'Location');
        disp(posthocTbl);
    else
        disp(['Overall effect not significant — skipping post-hoc. p = ', num2str(statsTable.pValue(1))]);
    end

end


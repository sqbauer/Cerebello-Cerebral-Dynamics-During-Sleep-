load('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\analysis_files_read_with_ss_and_cs_used_for_draft_V02.mat')
%%
close all
clearvars -except data
ss_freq_rem = nan(1,length(data));
ss_freq_nrem = nan(1,length(data));
ss_freq_wake = nan(1,length(data)); 

cs_freq_rem = nan(1,length(data));
cs_freq_nrem = nan(1,length(data));
cs_freq_wake = nan(1,length(data));

for i=1:length(data)
    if length(data(i).ss)<10
        continue
    end
    if length(data(i).cs)<10
        continue
    end
    sleep_scores = data(i).sleep_scores;
    if length(sleep_scores) < 10
        continue
    end
    tv = createtimevector(data(i).An_A3,data(i).fs);
    
    cs = data(i).cs;
    ss = data(i).ss;

    idx_ss = round(data(i).ss*data(i).fs);
    idx_cs = round(data(i).cs*data(i).fs);

    sleep_scores = sleep_scores(1:max([max(idx_ss),max(idx_cs)]));

    sleep_scores(sleep_scores == 'NREM1') = 'NREM';
    sleep_scores(sleep_scores == 'NREM2') = 'NREM';
    sleep_scores(sleep_scores == 'NREM3') = 'NREM';
    length_rem = length(find(sleep_scores=='REM'));
    length_nrem = length(find(sleep_scores=='NREM'));
    length_wake = length(find(sleep_scores=='Wake'));
    

    ss_phase = sleep_scores(idx_ss);
    ss_rem = ss_phase(ss_phase=='REM');
    ss_nrem = ss_phase(ss_phase=='NREM');
    ss_wake = ss_phase(ss_phase=='Wake');
    diff_ss = [nan;diff(ss)];
    diff_ss_rem = diff_ss(ss_phase == 'REM');
    diff_ss_nrem = diff_ss(ss_phase == 'NREM');
    diff_ss_wake = diff_ss(ss_phase == 'Wake');
    
%     ss_freq_rem(i) = 1/mean(diff_ss_rem,'omitnan');
%     ss_freq_nrem(i) = 1/mean(diff_ss_nrem,'omitnan');
%     ss_freq_wake(i) = 1/mean(diff_ss_wake,'omitnan');  

    ss_freq_rem(i) = data(i).fs*(length(ss_rem)/length_rem);
    ss_freq_nrem(i) = data(i).fs*(length(ss_nrem)/length_nrem);
    ss_freq_wake(i) = data(i).fs*(length(ss_wake)/length_wake);

    cs_phase = sleep_scores(idx_cs);
    cs_rem = cs_phase(cs_phase=='REM');
    cs_nrem = cs_phase(cs_phase=='NREM');
    cs_wake = cs_phase(cs_phase=='Wake');

    cs_freq_rem(i) = data(i).fs*(length(cs_rem)/length_rem);
    cs_freq_nrem(i) = data(i).fs*(length(cs_nrem)/length_nrem);
    cs_freq_wake(i) = data(i).fs*(length(cs_wake)/length_wake);


end
colorcodes(1,:) = [224, 58, 75]./256;
colorcodes(2,:) = [0, 114, 187]./256;
colorcodes(3,:) = [102, 45, 143]./256;

%
matrix(1,:) = ss_freq_wake;
matrix(2,:) = ss_freq_nrem;
matrix(3,:) = ss_freq_rem;
% boxplot_unpaired_sb(matrix)
figure
boxplot_sb(matrix,colorcodes)


matrixcs(1,:) = cs_freq_wake;
matrixcs(2,:) = cs_freq_nrem;
matrixcs(3,:) = cs_freq_rem;
% boxplot_unpaired_sb(matrixcs)
figure
boxplot_sb(matrixcs,colorcodes)

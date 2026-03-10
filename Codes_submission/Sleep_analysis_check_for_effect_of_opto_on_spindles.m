close all
counter = 0;
counter_stim = 0;
miceWithStim = [];
fn = fieldnames(data);
numRand = 100;

for i=1:length(data)
    s1 = data(i).s1;
    s1 = makeSleepSignalClean(s1,data(i).sleep_score);
    m1 = data(i).m1;
    m1 = makeSleepSignalClean(m1,data(i).sleep_score);
    fs = data(i).fs;
    stim = data(i).stim;
    tv = createtimevector(stim,fs);
    if ~isempty(stim) && max(stim) > 1
        diff_stim = diff(stim);
        idx_stim_times = find(diff_stim>2);
        stim_times = idx_stim_times./fs;

        SpindleOutputM1 = ExtractSpindleEvents(m1,fs);
        m1spindles = SpindleOutputM1.idx_start./fs;
        SpindleOutputS1 = ExtractSpindleEvents(s1,fs);
        s1spindles = SpindleOutputS1.idx_start./fs;
        counter_stim = counter_stim +1;
        for ifn = 1:length(fn)
            data_stim(counter_stim).(fn{ifn}) = data(i).(fn{ifn});
        end
        if length(m1spindles) > 10 && length(s1spindles)>10 && length(stim_times)>10
        counter = counter+1;
        disp(['i = ',num2str(i),' - counter = ', num2str(counter)])
        [psth_line_m1_spindle_stim(counter,:), xvector] = PETH_plot(stim_times,m1spindles,20,0,0);
        psth_line_s1_spindle_stim(counter,:) = PETH_plot(stim_times,s1spindles,20,0,0);
        
        for irand = 1:numRand
%             disp(num2str(irand/numRand))
            randSpindles = shuffle_events_sb(m1spindles');
            psth_line_m1_rand_spindles_stim(irand,:) = PETH_plot(stim_times,randSpindles',20,0,0);
        end
        mean_psth_line_m1_rand_spindles_stim = mean(psth_line_m1_rand_spindles_stim);
        std_psth_line_m1_rand_spindles_stim = std(psth_line_m1_rand_spindles_stim);
        z_score_psth_line_m1_rand_spindles_stim(counter,:) = (psth_line_m1_spindle_stim(counter,:)-mean_psth_line_m1_rand_spindles_stim)./std_psth_line_m1_rand_spindles_stim;

        end


        if ~contains(string(miceWithStim),data(i).mouseName)
        miceWithStim = [miceWithStim,data(i).mouseName];
        end

%         [cwt_data, f_cwt] = spectrogram_cwt_sb(m1,fs,[0 30],0.1);
%         yvalues_scatter = ones(1,length(idx_stim_times));
%         yavlues_scatter2 = ones(1,length(SpindleOutputM1.idx_start));
%         error('s')
%         figure(i)
%         ax(1)= subplot(4,1,[1 2]);
%         imagesc(cwt_data,yData=f_cwt,xData=tv)
%         
%         ax(2) = subplot(4,1,3);
%         scatter(tv(idx_stim_times),yvalues_scatter)
% 
%         ax(3) = subplot(4,1,4);
%         scatter(tv(SpindleOutputM1.idx_start),yavlues_scatter2)
% 
%         linkaxes(ax,'x')

    end
end

figure(1), plotmeanandsem(psth_line_m1_spindle_stim,xvector);
figure(2), plot(xvector,psth_line_m1_spindle_stim')
figure(3), plotmeanandsem(psth_line_s1_spindle_stim,xvector);

figure(4), plotmeanandsem(z_score_psth_line_m1_rand_spindles_stim,xvector);
figure(5), plot(xvector,z_score_psth_line_m1_rand_spindles_stim')

folderPath = 'C:\Users\staf\iCloudDrive\PhD\Projects\Sleep\Figures\Stim vs spindles';
figure(1)
figPath = fullfile(folderPath,'psth_line_m1_spindle_stim');
MakeSuitableForPptAndSaveFigure(figPath)

figure(2)
figPath = fullfile(folderPath,'psth_line_m1_spindle_stim_indivual_lines');
MakeSuitableForPptAndSaveFigure(figPath)

figure(3)
figPath = fullfile(folderPath,'psth_line_s1_spindle_stim');
MakeSuitableForPptAndSaveFigure(figPath)

figure(4)
figPath = fullfile(folderPath,'z_score_psth_line_m1_rand_spindles_stim');
MakeSuitableForPptAndSaveFigure(figPath)

figure(5)
figPath = fullfile(folderPath,'z_score_psth_line_m1_rand_spindles_stim_individual_lines');
MakeSuitableForPptAndSaveFigure(figPath)

%% Same analysis per stimulation frequency
clearvars -except data
close all
counter = 0;
counter_stim = 0;
miceWithStim = [];
fn = fieldnames(data);
numRand = 100;

for i=1:length(data)
    s1 = data(i).s1;
    s1 = makeSleepSignalClean(s1,data(i).sleep_score);
    m1 = data(i).m1;
    m1 = makeSleepSignalClean(m1,data(i).sleep_score);
    fs = data(i).fs;
    stim = data(i).stim;
    tv = createtimevector(stim,fs);
    if ~isempty(stim) && max(stim) > 1
        for istim = 1:length(data(i).stimStruct)
        stim_times = data(i).stimStruct.stim_times;

        SpindleOutputM1 = ExtractSpindleEvents(m1,fs);
        m1spindles = SpindleOutputM1.idx_start./fs;
        SpindleOutputS1 = ExtractSpindleEvents(s1,fs);
        s1spindles = SpindleOutputS1.idx_start./fs;
        counter_stim = counter_stim +1;
        for ifn = 1:length(fn)
            data_stim(counter_stim).(fn{ifn}) = data(i).(fn{ifn});
        end
        if length(m1spindles) > 10 && length(s1spindles)>10 % && length(stim_times)>10
        counter = counter+1;
        disp(['i = ',num2str(i),' - counter = ', num2str(counter)])
        [psth_line_m1_spindle_stim(counter,:), xvector] = PETH_plot(stim_times,m1spindles,20,0,0);
        psth_line_s1_spindle_stim(counter,:) = PETH_plot(stim_times,s1spindles,20,0,0);
        
        for irand = 1:numRand
%             disp(num2str(irand/numRand))
            randSpindles = shuffle_events_sb(m1spindles');
            psth_line_m1_rand_spindles_stim(irand,:) = PETH_plot(stim_times,randSpindles',20,0,0);
        end
        mean_psth_line_m1_rand_spindles_stim = mean(psth_line_m1_rand_spindles_stim);
        std_psth_line_m1_rand_spindles_stim = std(psth_line_m1_rand_spindles_stim);
        z_score_psth_line_m1_rand_spindles_stim(counter,:) = (psth_line_m1_spindle_stim(counter,:)-mean_psth_line_m1_rand_spindles_stim)./std_psth_line_m1_rand_spindles_stim;

        end


        if ~contains(string(miceWithStim),data(i).mouseName)
        miceWithStim = [miceWithStim,data(i).mouseName];
        end
        end
    end
end



figure(1), plotmeanandsem(psth_line_m1_spindle_stim,xvector);
figure(2), plot(xvector,psth_line_m1_spindle_stim')
figure(3), plotmeanandsem(psth_line_s1_spindle_stim,xvector);

figure(4), plotmeanandsem(z_score_psth_line_m1_rand_spindles_stim,xvector);
figure(5), plot(xvector,z_score_psth_line_m1_rand_spindles_stim')

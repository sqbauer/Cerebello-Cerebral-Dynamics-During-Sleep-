%%  check the raw signal with a figure

clearvars -except data

for i=1%:length(data)

    m1 = data(i).m1;
    fs = data(i).fs;
    tv = createtimevector(m1,fs);
    emg = data(i).emg;
    stim = data(i).stim;
    emg = rectify(emg,fs);
    m1_filtered = filter_staf(normalize(m1),fs,9,16,5);
    
    diff_stim = diff(stim);
%     idx_stim_times = find(diff_stim>1.2);
    idx_stim_times = extractIdxStim(stim);
    stim_times = idx_stim_times./fs;
%     if length(data(i).idx_sleep) > 10
%     m1 = m1(data(i).idx_sleep);
%     tv = tv(data(i).idx_sleep);
%     emg = emg(data(i).idx_sleep);
%     m1_filtered = m1_filtered(data(i).idx_sleep);
%     stim = stim(data(i).idx_sleep);
%     end

    SpindleOutputM1 = ExtractSpindleEvents(m1,fs);
    m1spindles = SpindleOutputM1.idx_start./fs;
    
    snippetSize = .5*fs;
    m1snippets = ExtractSnippetAroundEvent(stim_times,m1,tv,snippetSize);
    emgsnippets = ExtractSnippetAroundEvent(stim_times,emg,tv,snippetSize);
    figure, plotmeanandstd(emgsnippets)

    [cwt_data, f_cwt] = spectrogram_cwt_sb(m1,fs,[0 30],0.1);
    


    figure(1)
    ax(1) = subplot(5,1,1);
    hold off
    plot(tv,normalize(m1))
    hold on
    plot(tv,m1_filtered)
    scatter(tv(SpindleOutputM1.idx_start),ones(1,length(SpindleOutputM1.idx_start)))

    ax(2) = subplot(5,1,2);
    hold off
    plot(tv,normalize(emg))
    hold on
    plot(tv,normalize(stim))
    norm_stim = normalize(stim);
    scatter(tv(idx_stim_times),norm_stim(idx_stim_times),'r.')

    ax(3) = subplot(5,1,[3 4 5]);
    imagesc(cwt_data,XData=tv,YData=f_cwt)

    clim([0 .5e-4])
    linkaxes(ax,'x')

    if length(m1spindles) > 10 && length(stim_times)>10
        [psth_line_m1_spindle_stim, xvector] = PETH_plot(stim_times,m1spindles,20,0,0);
%         psth_line_s1_spindle_stim = PETH_plot(stim_times,s1spindles,20,0,0);
    end
    sgtitle([data(i).mouseName,' --- ',data(i).exp_log])
    
    
end

try
figure, plot(xvector,psth_line_m1_spindle_stim)
catch
    close
end



%% set the stimulation frequencies to fill the structure

stim_freqs = [.5,3.7,11,6.8,17.8,1.9,1];
stim_nrs = [10,80,280,140,660,40,20];
% stim_freqs = [1,4];
% stim_nrs = [150,150];
% stim_durs = [100,20];
stim_dur = 20;
if length(stim_times) ~= sum(stim_nrs) || length(stim_nrs) ~= length(stim_freqs)
error('num of stim and stim nrs are not the same')
end

for istim = 1:length(stim_freqs)
    if istim == 1
        stim_idx_start = 1;
    else
        stim_idx_start = stim_idx_end+1;
    end
    stim_idx_end = stim_idx_start+stim_nrs(istim)-1;

    stimStruct(istim).freq = stim_freqs(istim);
    stimStruct(istim).idx_stim = stim_idx_start:stim_idx_end;
    stimStruct(istim).stim_times = stim_times(stimStruct(istim).idx_stim);
    stimStruct(istim).stim_dur = stim_dur;
%     stimStruct(istim).stim_dur = stim_durs(istim);
end

data(i).stimStruct = stimStruct;
%%
start_sleep = 0;
idx_start = start_sleep*fs;
stop_sleep = 745;
idx_stop = stop_sleep*fs;

if idx_start == 0
    idx_start = 1;
end

idx_sleep = idx_start:idx_stop;
data(i).idx_sleep = idx_sleep;

%%
start_wake = 470;
idx_start = start_wake*fs;
stop_wake = 510;
idx_stop = stop_wake*fs;

if idx_start == 0
    idx_start = 1;
end

idx_wake = idx_start:idx_stop;
data(i).idx_wake = idx_wake;


%% plot power spectrum per frequency of stim and without stimulation
clearvars -except data
close all
tic
flim = [0 30];
stepsize = 0.1;
counter =0;
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Projects\Sleep\Figures\Stim_data_own_data\Powerspectrum_per_stim';

for i=2:length(data)
    disp(num2str(i))
    if isempty(data(i).stimStruct)
        continue
    end
    m1 = data(i).m1;
    fs = data(i).fs;
    tv = createtimevector(m1,fs);
    input_signal = m1;
    [cwt_data, f_cwt, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(input_signal,fs,flim,stepsize);
    snippets = {};
    idx_all = 1:length(m1);
    idx_all_stim=[];
    figure
    set(gcf, 'Position', get(0, 'ScreenSize'));
    subplot(3,3,1)
    imagesc(cwt_data,xData = tv,yData = f_cwt)
    hold on
    clim([0 .5e-4])
    spindle_freq_idx = find(f_cwt>=9);
    spindle_freq_idx (f_cwt(spindle_freq_idx)> 16)  = [];

    for istim = 1:length(data(i).stimStruct)
        ones_for_scatter = ones(1,length(data(i).stimStruct(istim).stim_times));
        subplot(3,3,1)
        scatter(data(i).stimStruct(istim).stim_times,ones_for_scatter,'xr')

        idx_start = data(i).stimStruct(istim).stim_times(1)*fs;
        idx_end = round(data(i).stimStruct(istim).stim_times(end)*fs+fs);
        idx_stimulation = idx_start:idx_end;

        idx_all_stim = [idx_all_stim,idx_stimulation];
        snippets{istim} = cwt_data(2:end,idx_stimulation);

        idx_pre_start = idx_start-length(idx_stimulation);
        idx_pre_end = idx_start-1;
        idx_pre = idx_pre_start:idx_pre_end;
        idx_pre(idx_pre<1) = [];
        snippets_pre{istim} = cwt_data(2:end,idx_pre);

        idx_post_start = idx_end+1;
        idx_post_end = idx_post_start+length(idx_stimulation);
        idx_post = idx_post_start:idx_post_end;
        idx_post(idx_post>length(m1)) = [];
        snippets_post{istim} = cwt_data(2:end,round(idx_post));

        subplot(3,3,istim+1)
        plotmeanandstd(snippets{istim}',f_cwt(2:end),1,'r','stim');
        plotmeanandstd(snippets_pre{istim}',f_cwt(2:end),1,'b','pre stim');
        plotmeanandstd(snippets_post{istim}',f_cwt(2:end),1,'g','post stim');
        
        title(num2str(data(i).stimStruct(istim).freq))

        counter = counter +1;
        spindle_power(counter,1) = mean(mean(cwt_data(spindle_freq_idx,idx_pre)));
        spindle_power(counter,2) = mean(mean(cwt_data(spindle_freq_idx,idx_stimulation)));
        spindle_power(counter,3) = mean(mean(cwt_data(spindle_freq_idx,idx_post)));
        stim_freq(counter) = data(i).stimStruct(istim).freq;
        mouse_nr(counter) = data(i).mouseNumber;
    end

    idx_no_stim = idx_all;
    idx_no_stim(idx_all_stim) = [];
    snippets_no_stim = cwt_data(2:end,idx_no_stim);
    subplot(3,3,istim+2)
    plotmeanandstd(snippets_no_stim',f_cwt(2:end));
    sgtitle(['Mouse name: ', data(i).mouseName,' - Block: ' data(i).blocknumber])

    strFigName = ['Mouse_',data(i).mouseName,'_i_',num2str(i),'_block_nr_',data(i).blocknumber,'_spectogram_and_power_spectrum_per_stimulation'];
    figPath = fullfile(folderPath,strFigName);
%     MakeSuitableForIllustratorAndSaveFigure(figPath)
    MakeSuitableForPptAndSaveFigure(figPath)
    toc
end

%% Look at the average LFP signal around the stimulation
close all
counter = 0;
for i=1:length(data)
    m1 = data(i).m1;
    s1 = data(i).s1;
    fs = data(i).fs;
    tv = createtimevector(m1,fs);

    figure(i)
    for istim=1:length(data(i).stimStruct)
        counter = counter +1;
        stimTimes = data(i).stimStruct(istim).stim_times;
        snippet = ExtractSnippetAroundEvent(stimTimes,m1,tv,2*fs);
        subplot(3,3,istim)
        plotmeanandstd(snippet);
        title(num2str(data(i).stimStruct(istim).freq))
        mean_m1_snippet(counter,:) = mean(snippet);
        freqs_of_snippets(counter) = data(i).stimStruct(istim).freq;
        mouseNumber(counter) = data(i).mouseNumber;
    end
    
    figure(100+i)
    for istim=1:length(data(i).stimStruct)
        stimTimes = data(i).stimStruct(istim).stim_times;
        snippet = ExtractSnippetAroundEvent(stimTimes,s1,tv,2*fs);
        subplot(3,3,istim)
        plotmeanandstd(snippet);
        title(num2str(data(i).stimStruct(istim).freq))
    end
    
end
close all

xvector = -1:1/fs:1;
[sorted_freqs, idx_sorted] = sort(freqs_of_snippets);
sorted_mouseNumber = mouseNumber(idx_sorted);
max_of_snippets = max(mean_m1_snippet(:,1000:1200),[],2);

folderPath = 'C:\Users\staf\iCloudDrive\PhD\Projects\Sleep\Figures\Stim_data_own_data';
figure
imagesc(mean_m1_snippet(idx_sorted,:),XData=xvector)
hold on
plot(sorted_freqs/20,1:length(sorted_freqs),'r')
xline(0)
scatter(0,find(sorted_mouseNumber==1),'rx');
clim([-.5e-4 .5e-4])
figPath = fullfile(folderPath,'Imagesc_with_all_mean_of_snippets_around_stimulation');
MakeSuitableForPptAndSaveFigure(figPath)

figure
idx_mouse_1 =find(mouseNumber==1);
idx_mouse_2 =find(mouseNumber==2);
scatter(freqs_of_snippets(idx_mouse_1),max_of_snippets(idx_mouse_1),'r')
hold on
scatter(freqs_of_snippets(idx_mouse_2),max_of_snippets(idx_mouse_2),'b')
figPath = fullfile(folderPath,'Scatter_plot_with_max_of_mean_snippet_versus_freq_of_stimulation');
MakeSuitableForPptAndSaveFigure(figPath)

%% Look at the spindle power during stimulation 
% close all
spindle_range = [9 16];
flim = [0 30];
stepsize = 0.1;
counter =0;
c=0;
colorcodes(1,:) = [0 0 1];
colorcodes(2,:) = [1 0 0];
colorcodes(3,:) = [0 1 0];
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Projects\Sleep\Figures\Stim_data_own_data\Spindle_band_power_pre_during_post_stim';

for i=1:length(data)
    disp(num2str(i))
    if isempty(data(i).stimStruct)
        continue
    end
    m1 = data(i).m1;
    fs = data(i).fs;
    tv = createtimevector(m1,fs);
    input_signal = m1;
    [cwt_data, f_cwt, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(input_signal,fs,spindle_range,stepsize);
    
    m1 = makeSleepSignalClean(m1,data(i).sleep_score);
    SpindleOutput = ExtractSpindleEvents(m1,fs);
    idx_spindle = SpindleOutput.idx_start;
    
    idx_all_stim = [];
    idx_all_pre_stim = [];
    idx_all_post_stim = [];
    idx_no_stim = 1:length(tv);

    figure
    for istim =1:length(data(i).stimStruct)
        try
        idx_stim = round(data(i).stimStruct(istim).stim_times(1)*fs):round(data(i).stimStruct(istim).stim_times(end)*fs);
        idx_pre_stim = round(data(i).stimStruct(istim).stim_times(1)*fs)-length(idx_stim):round(data(i).stimStruct(istim).stim_times(1)*fs);
        idx_pre_stim(idx_pre_stim<1) = [];
        idx_post_stim = round(data(i).stimStruct(istim).stim_times(end)*fs):round(data(i).stimStruct(istim).stim_times(end)*fs)+length(idx_stim);
        idx_post_stim(idx_post_stim>length(tv)) = [];
        
        clear spindle_power_stim
        spindle_power_stim(1,:) = mean(cwt_data(:,idx_pre_stim),2);
        spindle_power_stim(2,:) = mean(cwt_data(:,idx_stim),2);
        spindle_power_stim(3,:) = mean(cwt_data(:,idx_post_stim),2);
        
        subplot(3,3,istim) 
        boxplot_unpaired_sb(spindle_power_stim,colorcodes)
        title(num2str(data(i).stimStruct(istim).freq))
        
        idx_all_pre_stim = [idx_all_pre_stim,idx_pre_stim];
        idx_all_stim = [idx_all_stim,idx_stim];
        idx_all_post_stim = [idx_all_post_stim,idx_post_stim];
        
        c=c+1;
        mean_spindle_power(c,:) = mean(spindle_power_stim,2,'omitnan');
        freq_of_mean_spindle_power(c) = data(i).stimStruct(istim).freq;
        mouse_nr(c) = data(i).mouseNumber;
        catch me
            error(me.message)
        end
    end

    figPath = fullfile(folderPath,['Power_of_spindle_freq_mand_for_',data(i).mouseName,'_block_',data(i).blocknumber]);
%     MakeSuitableForPptAndSaveFigure(figPath)
    idx_no_stim(idx_all_stim) = [];
    
    spindle_freq(i,1) = getEventsPerMinute(idx_spindle,idx_no_stim,fs);
    spindle_freq(i,2) = getEventsPerMinute(idx_spindle,idx_all_pre_stim,fs);
    spindle_freq(i,3) = getEventsPerMinute(idx_spindle,idx_all_stim,fs);
    spindle_freq(i,4) = getEventsPerMinute(idx_spindle,idx_all_post_stim,fs);
end
colorcodes2(1,:) = [0.5 0.5 1];
colorcodes2(2,:) = [0 0 1];
colorcodes2(3,:) = [1 0 0];
colorcodes2(4,:) = [0 1 0];

figure, boxplot_unpaired_sb(spindle_freq',colorcodes2)
figPath = 'C:\Users\staf\iCloudDrive\PhD\Projects\Sleep\Figures\Stim_data_own_data\Spindle_frequency_with_vs_without';
MakeSuitableForPptAndSaveFigure(figPath)
%% functions


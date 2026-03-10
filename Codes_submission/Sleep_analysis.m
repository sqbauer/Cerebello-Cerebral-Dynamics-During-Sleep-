%% Sleep First analysis on data of Cathrin

clear all 
close all 
clc

% [d, si, h] = Catabfload('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data1095W.abf');
[d, si, h] = Catabfload('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data1096W.abf');
% [d, si, h] = Catabfload('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data0779.abf');

%% 1096W - sleep phases
clear all; clc
[d, si, h] = Catabfload('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data1096W.abf');
load('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data1096W_scoresCC.mat')
% subtract reference signal
for i=1:size(d,2)
    d(:,i) = d(:,i)-d(:,6);
end

fs = length(d(:,1))/h.recTime(2);
time_vector = createtimevector(d(:,1),fs);
fs_new = 1000;
xnew = h.recTime(1):1/fs_new:h.recTime(2);
for i=1:9
    dd(:,i) = resample(d(:,i),1,50);
end

for i=1:9
    dd(:,i) = filter_staf(dd(:,i),1000,0.8,30);
end
new_time_vector = createtimevector(dd(:,1),fs_new);

chan_names{1} = 'EEG motor cortex 1';
chan_names{2} = 'EEG motor cortex 2';
chan_names{3} = 'EEG cerebellum';
chan_names{4} = 'LFP pontine';
chan_names{5} = 'LFP hippocampus CA1';
chan_names{6} = 'EEG frontal (reference)';
chan_names{7} = '-';
chan_names{8} = 'EMG eye muscle';
chan_names{9} = '-';

eeg_m1          = dd(:,1);
eeg_m2          = dd(:,2);
eeg_cb          = dd(:,3);
lfp_pontine     = dd(:,4);
lfp_hipca1      = dd(:,5);
eeg_frontal     = dd(:,6);

clc
idx_rem = [];
idx_nrem1 = [];
idx_nrem2 = [];
idx_nrem3 = [];
events_rem = [];
events_nrem1 = [];
events_nrem2 = [];
events_nrem3 = [];
rem_counter = 1;
nrem1_counter = 1;
nrem2_counter = 1;
nrem3_counter = 1;


for i=2:(height(Data1096WscoresCC)-5)
new_idx = table2array(Data1096WscoresCC(i,"start"))*fs_new:table2array(Data1096WscoresCC(i,"end1"))*fs_new;
new_idx(new_idx == 0) = nan;
new_idx(new_idx>766400) = nan;
starttime = table2array(Data1096WscoresCC(i,"start"));
    if table2array(Data1096WscoresCC(i,"stage")) == 'REM'
    idx_rem = [idx_rem, new_idx];
    events_rem = [events_rem,starttime];
    idx_rem_matrix(rem_counter,:) = new_idx;
    rem_counter = rem_counter + 1;
    elseif     table2array(Data1096WscoresCC(i,"stage")) == 'NREM1'
    idx_nrem1 = [idx_nrem1, new_idx];
    events_nrem1 = [events_nrem1,starttime];
    idx_nrem1_matrix(nrem1_counter,:) = new_idx;
    nrem1_counter = nrem1_counter + 1;
    elseif     table2array(Data1096WscoresCC(i,"stage")) == 'NREM2'
    idx_nrem2 = [idx_nrem2, new_idx];
    events_nrem2 = [events_nrem2,starttime];
    idx_nrem2_matrix(nrem2_counter,:) = new_idx;
    nrem2_counter = nrem2_counter + 1;
    elseif     table2array(Data1096WscoresCC(i,"stage")) == 'NREM3'
    idx_nrem3 = [idx_nrem3, new_idx];
    events_nrem3 = [events_nrem3,starttime];
    idx_nrem3_matrix(nrem3_counter,:) = new_idx;
    nrem3_counter = nrem3_counter + 1;
    end
end

idx_sleep{1} = idx_rem;
idx_sleep{2} = idx_nrem1;
idx_sleep{3} = idx_nrem2;
idx_sleep{4} = idx_nrem3;

stage_sleep{1} = 'REM';
stage_sleep{2} = 'NREM1';
stage_sleep{3} = 'NREM2';
stage_sleep{4} = 'NREM3';

events{1} = events_rem;
events{2} = events_nrem1;
events{3} = events_nrem2;
events{4} = events_nrem3;
%%
clc
figure
for i=1:size(d,2)
    ax(i) = subplot(size(d,2),1,i);
    plot(new_time_vector,dd(:,i))
    signal = dd(:,i);
    title(chan_names{i})
    hold on
    for ii=1:length(idx_sleep)
        scatter(new_time_vector(idx_sleep{ii}),signal(idx_sleep{ii}),'.','DisplayName',stage_sleep{ii})
    end
end

linkaxes(ax,'x')

%% Directed coherence
clc
NFFT = 512;
bsize = 20*NFFT;
downsamplefactor = 5;
fs_temp = fs_new/downsamplefactor;
V1 = resample(lfp_hipca1,1,downsamplefactor);
V2 = resample(eeg_m1,1,downsamplefactor);

[I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(V1, V2, bsize, NFFT,fs_temp);   

figure
plot(freqvec,smooth(I12),'DisplayName','LFP Hippocampus (CA1) --> EEG Cerebellum')
hold on
plot(freqvec,smooth(I21),'DisplayName','EEG Cerebellum --> LFP Hippocampus (CA1)')

figure
wcoherence(V1,V2,fs_temp,"FrequencyLimits",[1 100])

%% EMG motor cortex 2 matrices of sleep stages
fs = 1000;
FLIMS = [0 30];
signal = eeg_m2;
matrix = idx_nrem3_matrix;
clear matrix_signal ps
for i=1:size(matrix,1)
    idx = matrix(i,:);
    matrix_signal(i,:) = signal(idx);
    [P,F] = pspectrum(signal(idx),fs,'FrequencyLimits',FLIMS);
    ps(i,:) = P;
end
figure;
subplot(2,1,1)
imagesc(matrix_signal)
subplot(2,1,2)
plotmeanandstd(ps,F);

%% Show signal and spectrogram
close all
signal = eeg_cb;
fs = 1000;
FLIMS = [0 30];
[cwt_data,f] = cwt(signal,fs,'amor','FrequencyLimit',FLIMS,'VoicesPerOctave',48);
cwt_data = abs(cwt_data);
[P,F,T] = pspectrum(signal,fs,"spectrogram",'FrequencyLimit',FLIMS);
figure
ax(1) = subplot(3,1,1);
plot(new_time_vector,signal,'HandleVisibility','off')
hold on
for ii=1:length(idx_sleep)
    scatter(new_time_vector(idx_sleep{ii}),signal(idx_sleep{ii}),'o','DisplayName',stage_sleep{ii})
end
legend
ax(2) = subplot(3,1,2);
imagesc(cwt_data,"XData",new_time_vector)
clim([0 50])

ax(3) = subplot(3,1,3);
imagesc(P,"XData",T,"YData",F)
clim([0 1000])

linkaxes(ax,'x')

%% Create spectrogram

FF = [0 30];

[cwt_data, f] = cwt(lfp_pontine,[],1000,'FrequencyLimit',FF);
figure
imagesc(abs(cwt_data),'XData',new_time_vector)

%
for eventtype = 1:length(events)
    clear snippet
    events_to_loop = events{eventtype};
    for i=1:length(events_to_loop)-1
        if events_to_loop(i) == 0
        snippet(i,:,:) = abs(cwt_data(:,1:events_to_loop(i)*fs_new+4001));
        else
        snippet(i,:,:) = abs(cwt_data(:,events_to_loop(i)*fs_new:events_to_loop(i)*fs_new+4000));
        end
    end
    figure(100)
    subplot(4,1,eventtype)
    imagesc(squeeze(mean(snippet)))
    title(stage_sleep{eventtype})

    figure(200)
    subplot(4,1,eventtype)
    plot(f,mean(squeeze(mean(snippet)),2))
    title(stage_sleep{eventtype})
    
    disp(num2str(i))
end


%% Show plots around event
close all
xvector = -500:500;
for i=1:size(dd,2)
    figure
    signal = d(:,i);
    for j=1:length(events)
        snippets = ExtractSnippetAroundEvent(events{j},signal,time_vector,1000);
        subplot(4,1,j)
        plotmeanandsem(snippets,xvector);
        title(stage_sleep{j})
    end
    sgtitle(replace(h.recChNames{i},'_',''))
end

%%
eeg_cb(isnan(eeg_cb)) = 0;
eeg_m1(isnan(eeg_m1)) = 0;

[wcoh, wcs]  = wcoherence(eeg_cb,eeg_m1,fs_new);

%% 
%%
%%
%%

clear all
close all
clc
% Load data
[d, si, h] = Catabfload('C:\Users\staf\OneDrive - Erasmus MC\Documents\Data_Sleep_Cathrin\Data0779.abf');

for i=2:5
    d(:,i) = d(:,i)-d(:,6);
end
%%
% Set up constants
downsample_factor = 50;
f_lower = 0.8;
f_upper = 30;

% Build up variables
fs = length(d(:,1))/h.recTime(2);
time_vector = createtimevector(d(:,1),fs);
fs_new = fs/downsample_factor;
xnew = h.recTime(1):1/fs_new:h.recTime(2);
for i=1:size(d,2)
    % downsample the data to new sampling frequency
    dd(:,i) = resample(d(:,i),1,downsample_factor);
%     dd(:,i) = filter_staf(dd(:,i),fs_new,f_lower,f_upper);
end

% for i=2:5
%     dd(:,i) = filter_staf(dd(:,i),fs_new,f_lower,f_upper);
% end

% Get spike times
[peaks,spike_times] = findpeaks(d(1:26375700,1),"MinPeakHeight",8e+5);
spike_times = spike_times./fs;

% Assign different time-series
ex_cb = dd(:,1);
eeg_m1 = dd(:,7);
eeg_m2 = dd(:,8);
emg_1 = dd(:,10);
emg_2 = dd(:,11);
time_vector = createtimevector(ex_cb,fs_new);

% Create envelope
env_emg_1 = envelope(emg_1,100,'rms');
env_emg_1 = smooth(env_emg_1,100);
env_emg_2 = envelope_staf(emg_2,100,'peak');
mean_env_emg_1 = mean(env_emg_1);
std_env_emg_1 = std(env_emg_1);
mean_env_emg_2 = mean(env_emg_2);
std_env_emg_2 = std(env_emg_2);
n_std = 3;
threshold_1 = mean_env_emg_1 + n_std*std_env_emg_1; 
min_threshold_1 = mean_env_emg_1 - n_std*std_env_emg_1;
threshold_2 = mean_env_emg_2 + n_std*std_env_emg_2; 
min_threshold_2 = mean_env_emg_2 - n_std*std_env_emg_2; 

figure(1)
ax(1) = subplot(2,1,1);
hold off
plot(time_vector,eeg_m1,'DisplayName','eeg m1')
hold on
plot(time_vector,eeg_m2,'DisplayName','eeg m2')
xline(spike_times(15000:15050),'HandleVisibility','Off')
legend

ax(2) = subplot(2,1,2);
hold off
plot(time_vector,emg_1,'DisplayName','emg 1')
hold on
% plot(time_vector,emg_2,'DisplayName','emg 2')
plot(time_vector,env_emg_1,'DisplayName','env emg 1')
% plot(time_vector,env_emg_2,'DisplayName','env emg 2')
yline(threshold_1)
xline(spike_times(15000:15050),'HandleVisibility','Off')
legend


linkaxes(ax,'x')
xlim([24 28.5])

%%  get idx from twitches
t_counter = 1;
idx_to_remember = [];
all_idx = [];
idx_start_twitch = [];
spikes_during_twitches =[];
time_of_pks_during_twitches =[];
height_of_pks = [];
time_of_trghs_during_twitches =[];
height_of_trghs = [];

for ii=1:length(time_vector)
    if env_emg_1(ii)>threshold_1
        idx_to_remember = [idx_to_remember, ii];
        all_idx = [all_idx, ii];
    elseif length(idx_to_remember)>1 && env_emg_1(ii) < threshold_1 && env_emg_1(ii-1) > threshold_1 
        twitch{t_counter} = emg_1(idx_to_remember);
        twitch_index{t_counter} = idx_to_remember;
        idx_start_twitch = [idx_start_twitch, idx_to_remember(1)];
        try
        % peaks
        [pks_twitch, loc_pks_twitch] = findpeaks(emg_1(idx_to_remember));
        time_of_pks_during_twitches = [time_of_pks_during_twitches, time_vector(idx_to_remember(loc_pks_twitch))];
        height_of_pks = [height_of_pks; pks_twitch];
        spikes_temp = spike_times;
        spikes_temp(spikes_temp<time_vector(idx_to_remember(1))) = [];
        spikes_temp(spikes_temp>time_vector(idx_to_remember(end))) = [];
        spikes_during_twitches_2{t_counter} = spikes_temp;
        spikes_during_twitches = [spikes_during_twitches, spikes_temp'];
        % troughs
        [trghs_twitch, loc_trghs_twitch] = findpeaks(-emg_1(idx_to_remember));
        time_of_trghs_during_twitches = [time_of_trghs_during_twitches, time_vector(idx_to_remember(loc_trghs_twitch))];
        height_of_trghs = [height_of_trghs; trghs_twitch];
        catch me
            disp(me.message)
        end
        idx_to_remember = [];
        t_counter = t_counter +1;
    end
end
%% Create a psth with spike times around the peak of an EMG envelope
MPD = 50;
[pks1, locs1, w1, p1] = findpeaks(env_emg_1,"MinPeakHeight",threshold_1,'MinPeakDistance',MPD);
[pks2, locs2, w2, p2] = findpeaks(env_emg_2,"MinPeakHeight",threshold_1,'MinPeakDistance',MPD);

[sorted_event, index_sorted] = sort(pks1);

events1 = time_vector(locs1(index_sorted));
events2 = time_vector(locs2);
% events1 = time_vector(idx_start_twitch);

[psth_1,xvector]= PSTH_plot(events1',spike_times,1);
psth_2 = PSTH_plot(events2',spike_times);
psth_1_first_half = PSTH_plot(events1(1:length(events1)/2)',spike_times,1,0);
psth_1_second_half = PSTH_plot(events1(length(events1)/2+1:end)',spike_times,1,0);

figure
plot(xvector,psth_1,DisplayName='all')
hold on
plot(xvector,psth_1_first_half,DisplayName='first half')
plot(xvector,psth_1_second_half,DisplayName='second half')
title('PSTH - Spikes from ex cb around peak of twitch')
legend

numRandomTrials = 100;
for i=1:numRandomTrials 
    disp(num2str(100*(i/numRandomTrials)))
events_to_randomize = time_vector(locs1);
diff_events_to_randomize = diff(events_to_randomize);
random_events = cumsum(diff_events_to_randomize(randperm(length(diff_events_to_randomize))));
[psth_line(i,:),xvector] = PSTH_plot(random_events',spike_times);
end

figure
plotmeanandstd(psth_line,xvector,2,[.5 .5 .5]);
hold on
plot(xvector,psth_1,DisplayName='all')
plot(xvector,psth_1_first_half,DisplayName='first half')
plot(xvector,psth_1_second_half,DisplayName='second half')
title('PSTH - Spikes from ex cb around peak of twitch')
legend


% matrix_psth = SingleEventPSTH(events1',spike_times,0,0);
% figure
% imagesc(matrix_psth)

%% Look at the emg signal around spikes
numOfSpikes = 1943;
idx_random = randperm(length(spikes_during_twitches),numOfSpikes);
xvector = -5000:5000;
% snippets = ExtractSnippetAroundEvent(spikes_during_twitches(idx_random),emg_1,time_vector,length(xvector)-1);
% 
% figure
% subplot(5,1,[1 2 3 4])
% imagesc(snippets,'XData',xvector)
% clim([-100 100])
% 
% subplot(5,1,5)
% plotmeanandstd(snippets,xvector);

time_vector_d = createtimevector(d(:,1),50000);

idx_random = randperm(length(spike_times),numOfSpikes);
% snippets = ExtractSnippetAroundEvent(spike_times(idx_random),d(:,10),time_vector_d,length(xvector)-1);
% 
% figure
% subplot(5,1,[1 2 3 4])
% imagesc(snippets,'XData',xvector)
% clim([-100 100])
% 
% subplot(5,1,5)
% plotmeanandstd(snippets,xvector);

%% peaks
numOfSpikes = 1000;
tic
[pks_all, locs_all_pks] = findpeaks(emg_1);
locs_all_pks(pks_all<threshold_1) = [];
pks_all(pks_all<threshold_1) = [];

[sorted_peaks, idx_sorted] = sort(pks_all,'descend');
locs_all_pks = locs_all_pks(idx_sorted);
time_of_all_pks = time_vector(locs_all_pks);
idx_overlapping_pks = ismember(time_of_all_pks,time_of_pks_during_twitches);
time_of_all_pks(idx_overlapping_pks) = [];
idx_random = randperm(length(time_of_all_pks),numOfSpikes);
idx_random = 1:length(time_of_pks_during_twitches);
if length(time_of_pks_during_twitches) < length(time_of_all_pks)
    time_of_all_pks = time_of_all_pks(idx_random);
end

[psth_line_1,xvector] = PSTH_plot(time_of_pks_during_twitches',spike_times,1,0);
psth_line_2 = PSTH_plot(time_of_all_pks',spike_times,1,0);
psth_line_3 = PSTH_plot([time_of_all_pks';time_of_pks_during_twitches'],spike_times,1,0);
figure
plot(xvector,psth_line_1)
hold on
plot(xvector,psth_line_2)
plot(xvector,psth_line_3)
sgtitle('spikes around event')
legend('events = peaks in EMG during twitches','events = peaks in emg not during twitches','events = all peaks')
xlabel('time (s) event is at t=0')
ylabel('Frequency (Hz)')
toc

% troughs
tic
[trghs_all, locs_all_trghs] = findpeaks(-emg_1);
trghs_all = -trghs_all;
locs_all_trghs(trghs_all>min_threshold_1) = [];
trghs_all(trghs_all>min_threshold_1) = [];

[sorted_trghs, idx_sorted] = sort(trghs_all,'ascend');
locs_all_trghs = locs_all_trghs(idx_sorted);
time_of_all_trghs = time_vector(locs_all_trghs);
idx_overlapping_trghs = ismember(time_of_all_trghs,time_of_trghs_during_twitches);
time_of_all_trghs(idx_overlapping_trghs) = [];
idx_random = randperm(length(time_of_all_trghs),numOfSpikes);
idx_random = 1:length(time_of_trghs_during_twitches);
if length(time_of_trghs_during_twitches) < length(time_of_all_trghs)
    time_of_all_trghs = time_of_all_trghs(idx_random);
end

[psth_line_1_trghs,xvector] = PSTH_plot(time_of_trghs_during_twitches',spike_times,1,0);
psth_line_2_trghs = PSTH_plot(time_of_all_trghs',spike_times,1,0);
psth_line_3_trghs = PSTH_plot([time_of_all_trghs';time_of_trghs_during_twitches'],spike_times,1,0);
figure
plot(xvector,psth_line_1_trghs)
hold on
plot(xvector,psth_line_2_trghs)
plot(xvector,psth_line_3_trghs)
sgtitle('spikes around event')
legend('events = troughs in EMG during twitches','events = troughs in emg not during twitches','events = all troughs')
xlabel('time (s) event is at t=0')
ylabel('Frequency (Hz)')
toc

figure
plot(xvector,psth_line_1_trghs,'DisplayName','Troughs twitches')
hold on
plot(xvector,psth_line_1,'DisplayName','Peaks twitches')
plot(xvector,psth_line_2_trghs,'DisplayName','Troughs non twitch')
plot(xvector,psth_line_2,'DisplayName','Peaks non twitch')
plot(xvector,psth_line_3_trghs,'DisplayName','Troughs')
plot(xvector,psth_line_3,'DisplayName','Peaks')

xlabel('time (s) event is at t=0')
ylabel('Frequency (Hz)')
legend

% 
figure
plot(time_vector,emg_1)
hold on
scatter(time_vector(locs_all_trghs),trghs_all,'b')
scatter(time_vector(locs_all_pks),pks_all,'r')



%%
[psth_line_1,xvector] = PSTH_plot(time_of_pks_during_twitches',[time_of_all_pks';time_of_pks_during_twitches'],1,0);
psth_line_2 = PSTH_plot(time_of_all_pks(idx_random)',time_of_all_pks',1,0);
figure
plot(xvector,psth_line_1)
hold on
plot(xvector,psth_line_2)
%% magnitude scalogram
figure
cwt(emg_1,fs_new,'FrequencyLimits',[f_lower,f_upper],'WaveletParameters',[3, 60],'Voicesperoctave',48)
clim([0 15])

%%
indices_spike_times = round(fs_new.*spike_times);
phase_transform_eeg_m1 = angle(hilbert(eeg_m1));
phase_transform_eeg_m2 = angle(hilbert(eeg_m2));
phase_transform_emg_1 = angle(hilbert(emg_1));
phase_transform_emg_2 = angle(hilbert(emg_2));

phases_of_spikes{1} = phase_transform_eeg_m1(indices_spike_times);
phases_of_spikes{2} = phase_transform_eeg_m2(indices_spike_times);
phases_of_spikes{3} = phase_transform_emg_1(indices_spike_times);
phases_of_spikes{4} = phase_transform_emg_2(indices_spike_times);

edges = -pi:.025:pi;
for i=1:4
    subplot(4,1,i)
    histogram(phases_of_spikes{i},edges)
end

%%
snippets = ExtractSnippetAroundEvent(spike_times(randperm(length(spike_times),1500)),eeg_m1,time_vector,200);

figure
plotmeanandsem(snippets);


%%
[C,lags] = xcorr(eeg_m1,emg_1,500);
figure
plot(lags,C)
% [wcoh, wcs]  = wcoherence(ex_cb,eeg_m1,fs_new);
%%
wcoh_snippet = ExtractSnippetAroundEvent(events,wcoh,time_vector,2000);
mean_wcoh_snippet = GetMeanFromSnippetCell(wcoh_snippet);
    


%% Slide: Reduced ISI during twitches
clc
isi_spikes = diff(spike_times);
figure(1)
boxplot(isi_spikes)
ylim([0 0.16])

isi_spikes_twitches = [];
for ii=1:t_counter-1
    isi_spikes_twitches_temp = diff(spikes_during_twitches_2{ii});
    isi_spikes_twitches = [isi_spikes_twitches; isi_spikes_twitches_temp];
end
figure(2)
boxplot(isi_spikes_twitches)
ylim([0 0.16])

idx_overlap = ismember(isi_spikes,isi_spikes_twitches);
isi_spikes(idx_overlap) = [];
figure(3)
ax(1) = subplot(1,2,1);
boxplot(isi_spikes)
title('ISI non twitch spikes')

ax(2) = subplot(1,2,2);
boxplot(isi_spikes_twitches)
title('1/ ISI twitch spikes')

linkaxes(ax,'y')

figure(4)
axx(1) = subplot(1,2,1);
boxplot(1./isi_spikes)
title('1/ISI non twitch spikes')

axx(2) = subplot(1,2,2);
boxplot(1./isi_spikes_twitches)
title('1/ ISI twitch spikes')

linkaxes(axx,'y')
ylim([0 500])

























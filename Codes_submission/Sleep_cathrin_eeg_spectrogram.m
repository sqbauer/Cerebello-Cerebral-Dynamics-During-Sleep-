%% make CWT Spectrogram from the EEG signals and make average power spectrum per sleep stage
clearvars -except data
clc
FLIM = [1 50];
colorcode1 = [0.109803921568627,0.458823529411765,0.737254901960784];
colorcode2 = [0.400000000000000,0.733333333333333,0.564705882352941];
n_std = 1;
close all

downsampleFactor = 10;
for i=5%:length(data)
    clearvars -except data i FLIM colorcode* n_std downsampleFactor
    eeg1 = resample(data(i).Ch_27,1,downsampleFactor);
    eeg2 = resample(data(i).Ch_28,1,downsampleFactor);
    fs = data(i).fs/downsampleFactor;
    eeg1 = filter_staf(eeg1,fs,0.5,30,5);
    eeg2 = filter_staf(eeg2,fs,0.5,30,5);
    
    tv = createtimevector(eeg1,fs);

    [cwt_data1, f_cwt1] = cwt(eeg1,fs,'FrequencyLimits',FLIM);
    cwt_data1 = abs(cwt_data1);
    [cwt_data2, f_cwt2] = cwt(eeg2,fs,'FrequencyLimits',FLIM);
    cwt_data2 = abs(cwt_data2);
    ones_to_plot = ones(1,length(tv));
    sleep_stages = unique(data(i).sleep_scores);

    if length(sleep_stages) > 0
    %
    disp(num2str(i))
    for isleepstage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_sleep_stage(idx_sleep_stage>length(tv)) = [];
        mean_cwt_data_per_sleep_stage1(isleepstage,:) = mean(cwt_data1(:,idx_sleep_stage),2);
        mean_cwt_data_per_sleep_stage2(isleepstage,:) = mean(cwt_data2(:,idx_sleep_stage),2);
    end
    
    figure(i)
    hold off
    ax(1) = subplot(2,3,[1 2]);
    imagesc(cwt_data1,"XData",tv)
    clim([0 20])

    ax(2) = subplot(2,3,[4 5]);
    hold off
    imagesc(cwt_data2,"XData",tv)
    clim([0 20])

    subplot(2,3,3)
    hold off
    for isleepstage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_sleep_stage(idx_sleep_stage>length(tv)) = [];
        if length(idx_sleep_stage) < 10
            break
        end
        mean_matrix = cwt_data1(:,idx_sleep_stage)';
        plotmeanandstd(mean_matrix,f_cwt1,n_std,rand(1,3),char(sleep_stages(isleepstage)));
    end
    legend

    subplot(2,3,6)
    hold off
    for isleepstage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_sleep_stage(idx_sleep_stage>length(tv)) = [];
        mean_matrix = cwt_data2(:,idx_sleep_stage)';
        subplot(2,3,6)
        plotmeanandstd(mean_matrix,f_cwt2,n_std,rand(1,3),char(sleep_stages(isleepstage)));
        subplot(2,3,[4 5])
        hold on
        plot(tv(idx_sleep_stage),ones_to_plot(idx_sleep_stage),DisplayName=char(sleep_stages(isleepstage)),LineWidth=3)
    end
    legend
    subplot(2,3,6)
    legend
    end
end

%% make wavelet coherence from the EEG signals and make average power spectrum per sleep stage
clearvars -except data
clc
FLIM = [1 50];
colorcode1 = [0.109803921568627,0.458823529411765,0.737254901960784];
colorcode2 = [0.400000000000000,0.733333333333333,0.564705882352941];
n_std = 1;
% close all

downsampleFactor = 10;
for i=[1,5,17,25,32]%:length(data)
    clearvars -except data i FLIM colorcode* n_std downsampleFactor
    eeg1 = resample(data(i).Ch_27,1,downsampleFactor);
    eeg2 = resample(data(i).Ch_28,1,downsampleFactor);
    fs = data(i).fs/downsampleFactor;
    eeg1 = filter_staf(eeg1,fs,0.5,30,5);
    eeg2 = filter_staf(eeg2,fs,0.5,30,5);
    
    tv = createtimevector(eeg1,fs);
    [wcoh_data, wcs_data, f_wcoh] = wcoherence(eeg1,eeg2,fs,'FrequencyLimits',FLIM);
    wcoh_data = abs(wcoh_data);
    ones_to_plot = ones(1,length(tv));
    sleep_stages = unique(data(i).sleep_scores);


    if length(sleep_stages) > 0
    %
    disp(num2str(i))
    for isleepstage = 1:length(sleep_stages)
        idx_sleep_stage = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_sleep_stage(idx_sleep_stage>length(tv)) = [];
        mean_cwt_data_per_sleep_stage1(isleepstage,:) = mean(wcoh_data(:,idx_sleep_stage),2);
    end
    
    figure(i)
    hold off
    ax(1) = subplot(1,3,[1 2]);
    imagesc(wcoh_data,"XData",tv)
    clim([0 1])
    legend

    subplot(1,3,3)
    hold off
    for isleepstage = 1:length(sleep_stages)
        subplot(1,3,3)
        idx_sleep_stage = find(data(i).sleep_scores == sleep_stages(isleepstage));
        idx_sleep_stage(idx_sleep_stage>length(tv)) = [];
        if length(idx_sleep_stage) < 10
            break
        end
        mean_matrix = wcoh_data(:,idx_sleep_stage)';
        plotmeanandstd(mean_matrix,f_wcoh,n_std,rand(1,3),char(sleep_stages(isleepstage)));
        subplot(1,3,[1 2]);
        hold on
        plot(tv(idx_sleep_stage),ones_to_plot(idx_sleep_stage),DisplayName=char(sleep_stages(isleepstage)),LineWidth=3)
    end
    subplot(1,3,3)
    legend
    end
end
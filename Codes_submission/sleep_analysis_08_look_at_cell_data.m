clearvars -except data*
close all
matrix = nan(length(data),1001);
edgesForPhase = -pi:(2*pi)/16:pi;
matrix_z_scores_cs = nan(length(data),length(edgesForPhase));
matrix_z_scores_ss = matrix_z_scores_cs;
matrix_ss = matrix_z_scores_ss;
matrix_cs = matrix_ss;

numRandom = 200;
for i= 1:length(data)
    try
%     data(i).emg = data(i).Ch_46;
    ref = data(i).Ch_36;
    emg = data(i).emg;
    emg = filter_staf(emg,data(i).fs,100,0,5);
    tv = createtimevector(emg,data(i).fs);
    m1 = data(i).(['Ch_',num2str(data(i).m1)]);
%     if length(data(i).ref) > 1
%         chan_ref = ['Ch_',data(i).ref];
%         m1 = m1-data(i).(chan_ref);
%     end

%     m1 = makeSleepSignalClean(m1,data(i).sleep_scores);

    SpindleOutput = ExtractSpindleEvents(m1,data(i).fs);
    spindle_times = tv(SpindleOutput.idxPeakOfEvents);
    
    TwitchOutput = ExtractTwitchesFromEMG(emg,data(i).fs,0.1,5);
    twitch_times = tv(TwitchOutput.idx_start);

    spikes = data(i).ss;
    [peth_line,xvector] = PETH_plot(spindle_times',spikes,.5,1,0);
    
%     spikes = data(i).cs;
%     [peth_line,xvector] = PETH_plot(spindle_times',spikes,5,1,0);
    
    matrix(i,:) = peth_line;
    idx_spindle = find(SpindleOutput.logical_vector_spindle==1);

    idx_ss = round(data(i).ss*data(i).fs);
    idx_ss_in_spinle = ismember(idx_ss,idx_spindle);

    idx_cs = round(data(i).cs*data(i).fs);
    idx_cs_in_spinle = ismember(idx_cs,idx_spindle);

    phase_m1 = angle(hilbert(m1));
    phase_ss = phase_m1(idx_ss(idx_ss_in_spinle));
    phase_cs = phase_m1(idx_cs(idx_cs_in_spinle));
    
    [aass, nn] = hist(phase_ss,edgesForPhase);
    [aacs, nn] = hist(phase_cs,edgesForPhase);

    for ir = 1:numRandom
        random_idx_ss = shuffle_events_sb(idx_ss);
        random_idx_ss_in_spinle = ismember(random_idx_ss,idx_spindle);
        random_phase_ss = phase_m1(random_idx_ss(random_idx_ss_in_spinle));
        [aassr(ir,:), nn] = hist(random_phase_ss,edgesForPhase);


        random_idx_cs = shuffle_events_sb(idx_cs);
        random_idx_cs_in_spinle = ismember(random_idx_cs,idx_spindle);
        random_phase_cs = phase_m1(random_idx_cs(random_idx_cs_in_spinle));
        [aacsr(ir,:), nn] = hist(random_phase_cs,edgesForPhase);
        
    end
    mean_aassr = mean(aassr);
    std_aassr = std(aassr);
    z_score_aass = (aass - mean_aassr)./std_aassr;

    mean_aacsr = mean(aacsr);
    std_aacsr = std(aacsr);
    z_score_aacs = (aacs - mean_aacsr)./std_aacsr;

    figure(100+i)
    subplot(2,1,1)
    plot(nn,z_score_aass)

    subplot(2,1,2)
    plot(nn,z_score_aacs)

    figure(400+i)
    subplot(2,1,1)
    histogram(phase_ss,edgesForPhase)

    subplot(2,1,2)
    histogram(phase_cs,edgesForPhase)
    
    matrix_z_scores_cs(i,:) = z_score_aacs;
    matrix_z_scores_ss(i,:) = z_score_aass;
    matrix_ss(i,:) = aass;
    matrix_cs(i,:) = aacs;

%     % Compute phase using Hilbert transform (replace with your own phase computation method)
%     hilbert_transform = angle(hilbert(time_series));
%     spike_times = round(data(i).ss(idx_ss_in_spinle)*data(i).fs);
% 
%     % Plot the spike-phase relationship
%     figure(300+i)
%     subplot(5,1,1:4)
%     scatter(hilbert_transform(spike_times), spike_times,'.');
%     title('Spike-Phase Plot');
%     xlabel('Phase');
%     ylabel('Spike Time');
% 
%     subplot(5,1,5)
%     histogram(hilbert_transform(spike_times))

    figure(200+i)
    ax(1) = subplot(2,1,1);
    hold off
    plot(tv,emg)
    hold on
    xline(twitch_times)

    ax(2) = subplot(2,1,2);
    hold off
    plot(tv,m1)
    hold on
    xline(spindle_times)

    
    catch me
        disp(me.message)
    end
    
end
figure
imagesc(matrix)
figure
plotmeanandstd(matrix)

%%

figure
[sorted_m, idx_sorted] = sort((matrix_z_scores_ss(:,8)'));
imagesc(matrix_z_scores_ss)

figure
imagesc(matrix_z_scores_cs)

figure
imagesc(matrix_ss)

figure
imagesc(matrix_cs)

max(matrix_z_scores_ss)

figure
imagesc(matrix_z_scores_ss)
figure, plotmeanandsem(abs(matrix_z_scores_ss))
%%


filePath = 'F:\Analysis files\08-08-2017\Data0916W.abf';
data = abfload_staf(filePath,1000,data);

filePath = 'F:\Analysis files\08-08-2017\Data0915W.abf';
data = abfload_staf(filePath,1000,data);







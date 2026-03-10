clearvars -except data
in_norm = 0;
in_plot = 0;
n_sec = 5;

for i=1:length(data)
    disp(num2str(i))
    [emg, eeg, cb, hip, fs, ref_signal] = giveSleepSignalsCathrinPaper(data,i);

    % Make signal clean by removing movement parts and
    eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
    emgClean = makeSleepSignalClean(emg,data(i).sleep_scores);
    cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
    hipClean = makeSleepSignalClean(hip,data(i).sleep_scores);
    refClean = makeSleepSignalClean(ref_signal,data(i).sleep_scores);
    
    % create time vector
    tv = createtimevector(eeg,fs);
    
    % Extract Spindle data
    SpindleOutput = ExtractSpindleEvents(eegClean,fs);
    SpindleOutputNoRef = ExtractSpindleEvents(data(i).M1,fs);
    Spindle_start_times = tv(SpindleOutput.idx_start);
    Spindle_start_times_no_ref = tv(SpindleOutputNoRef.idx_start);

    % Extract Ripple data
    RippleOutput = ExtractRippleEvents(eegClean,fs,emgClean);
    RippleOutputNoRef = ExtractRippleEvents(data(i).M1,fs,emgClean);
    Ripple_start_times = tv(RippleOutput.idx_start);
    Ripple_start_times_no_ref = tv(RippleOutputNoRef.idx_start);
    

    [psth_line_spindle_with_withour_ref(i,:),xvector] = PETH_plot(Spindle_start_times_no_ref,Spindle_start_times,n_sec,in_plot,in_norm);
    [psth_line_spindle_with_ripple_no_ref(i,:),xvector] = PETH_plot(Spindle_start_times,Ripple_start_times_no_ref,n_sec,in_plot,in_norm);
    [psth_line_spindle_with_ripple_ref(i,:),xvector] = PETH_plot(Spindle_start_times,Ripple_start_times,n_sec,in_plot,in_norm);
    [psth_line_ripple_with_withour_ref(i,:),xvector] = PETH_plot(Ripple_start_times_no_ref,Ripple_start_times,n_sec,in_plot,in_norm);

   
end

%% plot individual eeg with/without ref
figure

hold on
plot(data(i).M1)
plot(eegClean)
%%
figure, plotmeanandstd(psth_line_spindle_with_withour_ref)
title('spindle with vs withour ref')

figure, plotmeanandstd(psth_line_spindle_with_ripple_ref)
title('spindle with ripple with ref')

figure, plotmeanandstd(psth_line_spindle_with_ripple_no_ref)
title('spindle with ripple without ref')

figure, plotmeanandstd(psth_line_ripple_with_withour_ref)
title('ripple with vs withour ref')


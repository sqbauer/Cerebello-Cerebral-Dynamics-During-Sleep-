%% extract sleep spindles from eeg/lfp data
function output = ExtractSpindleEvents(input_signal,fs)
% method based on Andrillon et al. 2011 and Xu et al. 2021
% code written by Staf Bauer

%%
% set fixed variables
lower_boundary = 9;
upper_boundary = 16;
minDuration = round(0.5 *fs); %0.5 sec 
maxDuration = round(2*fs); % 2 sec
maxMergeDistance = round(.5*fs); % .5 sec
idx_nan =[];
z_score_threshold = 10;

% create filtered signals
if sum(isnan(input_signal)) > 0
    idx_nan = isnan(input_signal);
    input_signal = fillmissing(input_signal,"linear");
end
spindleband_filtered = filter_staf(input_signal,fs,lower_boundary,upper_boundary,5);
% spindleband_filtered = filter_eeg_staf(input_signal,fs,lower_boundary,upper_boundary,4);

% spindleband_filtered = filter_staf_cwt(input_signal,fs,lower_boundary,upper_boundary)';

% get threshold values per filtered signal
input_signal(idx_nan) = nan;
[amplitude_signal, threshold_detection, threshold_start_end ] =  getThresholdValuesSpindleDetection(spindleband_filtered,3);
output_spindle_signal = GetStartOfEventAndPeak(amplitude_signal,threshold_detection, threshold_start_end,maxMergeDistance,[],minDuration);
output_spindle_signal = filterSpindleOutput(output_spindle_signal);
output_spindle_signal.threshold_detection = threshold_detection;
output_spindle_signal.threshold_start_end = threshold_start_end;
output_spindle_signal.amplitude_signal_for_threshold = amplitude_signal;

% mean_input_signal = mean(input_signal,'omitnan');
% std_input_signal = std(input_signal,'omitnan');
% z_score_input_signal = (input_signal-mean_input_signal)./std_input_signal;
% output_spindle_signal = filterArtifacts(output_spindle_signal,z_score_input_signal);

% % add analysis for beta2 and slow gamma 
% spindleband_filtered_beta2 = filter_staf(input_signal,fs,20,30,5);
% [amplitude_signal_beta2, threshold_detection_beta2, threshold_start_end_beta2 ] =  getThresholdValuesSpindleDetection(spindleband_filtered_beta2,3);
% output_spindle_signal_beta2 = GetStartOfEventAndPeak(amplitude_signal_beta2,threshold_detection_beta2, threshold_start_end_beta2,maxMergeDistance,[],minDuration);
% output_spindle_signal_beta2 = filterSpindleOutput(output_spindle_signal_beta2);
% output_spindle_signal.beta2Spindles = output_spindle_signal_beta2;
% 
% spindleband_filtered_slowgamma = filter_staf(input_signal,fs,30,50,5);
% [amplitude_signal_slowgamma, threshold_detection_slowgamma, threshold_start_end_slowgamma] =  getThresholdValuesSpindleDetection(spindleband_filtered_slowgamma,3);
% output_spindle_signal_slowgamma = GetStartOfEventAndPeak(amplitude_signal_slowgamma,threshold_detection_slowgamma, threshold_start_end_slowgamma,maxMergeDistance,[],minDuration);
% output_spindle_signal_slowgamma = filterSpindleOutput(output_spindle_signal_slowgamma);
% output_spindle_signal.slowgammeSpindles = output_spindle_signal_slowgamma;

%% filter out spindles where the peak in amplitude is not in spindleband frequency
% if sum(isnan(input_signal)) > 0
%     idx_nan = isnan(input_signal);
%     input_signal = fillmissing(input_signal,"linear");
% end
% 
% below_spindleband_filtered = filter_staf_cwt(input_signal,fs,1,8)';
% [amplitude_signal_below] =  getThresholdValuesSpindleDetection(below_spindleband_filtered,3);
% 
% above_spindleband_filtered = filter_staf_cwt(input_signal,fs,17,50)';
% [amplitude_signal_above] =  getThresholdValuesSpindleDetection(above_spindleband_filtered,3);
% 
% spindle_to_keep = [];
% for ii=1:length(output_spindle_signal.idx_event)
%     idx_spindle = output_spindle_signal.idx_event{ii};
%     if mean(amplitude_signal(idx_spindle)) > mean(amplitude_signal_below(idx_spindle)) ...
%             && mean(amplitude_signal(idx_spindle)) > mean(amplitude_signal_above(idx_spindle))
%         spindle_to_keep = [spindle_to_keep,ii]; 
%     end
% end
% 
% fn = fieldnames(output_spindle_signal);
% for ifn =1:length(fn)
%     if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold')
%         output_spindle_signal.(fn{ifn}) = output_spindle_signal.(fn{ifn})(spindle_to_keep);
%     end
% end

% include the filtered spindle, number of cycles, cyclefrequency and the
% strongest frequency from the fast fourier spectrum
logical_vector_spindle = zeros(1,length(input_signal));
for ispindle = 1:length(output_spindle_signal.idx_event)
output_spindle_signal.filtered_spindle{ispindle} = spindleband_filtered(output_spindle_signal.idx_event{ispindle});
pks = findpeaks(spindleband_filtered(output_spindle_signal.idx_event{ispindle}),"MinPeakHeight",output_spindle_signal.threshold_start_end);
output_spindle_signal.numCycles(ispindle) = length(pks);
output_spindle_signal.cycleFreq(ispindle) = fs*length(pks)/length(output_spindle_signal.idx_event{ispindle});
output_spindle_signal.fftStrongestFreq(ispindle) = getStrongestFrequency(spindleband_filtered(output_spindle_signal.idx_event{ispindle}),fs);
logical_vector_spindle(output_spindle_signal.idx_event{ispindle}) = 1;
end
output_spindle_signal.logical_vector_spindle = logical_vector_spindle;
%%
output = output_spindle_signal;

try
tv = createtimevector(input_signal,fs);
dur_trace = tv(end);
num_events = length(output.idx_start);
output.dur_trace = dur_trace;
output.event_freq = (num_events./dur_trace)*60;
output.event_freq_unit = 'num of events per minute';
catch me
output.dur_trace = [];
output.event_freq = [];
output.event_freq_unit = me.message;
end

% %
% figure(2)
% ax(1) = subplot(2,1,1);
% hold off
% plot(input_signal)
% 
% 
% ax(2) = subplot(2,1,2);
% hold off
% plot(spindleband_filtered)
% hold on
% plot(testband_filtered)
% plot(amplitude_signal)
% yline(threshold_start_end)
% yline(threshold_detection)
% yline(threshold_detectiontest)
% yline(threshold_start_endtest)
% xline(output_spindle_signal.idx_start)
% xline(output_spindle_signal.idx_end)
% % xline(output_spindle_signal.idxPeakOfEvents)
% % plot(output_test_signal.logical_vector_above_detection_threshold)
% 
% linkaxes(ax,'x')
% xlim([output_spindle_signal.idx_start(1)-3*fs output_spindle_signal.idx_start(1)+4*fs])

    function spindleOutput = filterArtifacts(spindleOutput,z_score_input_signal)
        idx_to_keep = [];
        for is = 1:length(spindleOutput.idx_start)
            idx = spindleOutput.idx_event{is};
            z_score_spindle = z_score_input_signal(idx);
            if max(abs(z_score_spindle)) < z_score_threshold
                idx_to_keep = [idx_to_keep,is];
            end
        end

        fn = fieldnames(spindleOutput);
        for ifn =1:length(fn)
            if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold') 
                spindleOutput.(fn{ifn}) = spindleOutput.(fn{ifn})(idx_to_keep);
            end
        end


    end

    function spindleOutput = filterSpindleOutput(spindleOutput)
        % filter based on duration
        duration_events = spindleOutput.duration_event;
        idx_too_long_events = find(duration_events>maxDuration);
        idx_too_short_events = find(duration_events<minDuration);
        idx_to_delete = [idx_too_short_events,idx_too_long_events];
        idx_to_delete = unique(idx_to_delete);
        idx_to_keep = 1:length(duration_events);
        idx_to_keep(idx_to_delete) = [];

        fn = fieldnames(spindleOutput);
        for ifn =1:length(fn)
            if ~contains(fn{ifn},'logical')
                spindleOutput.(fn{ifn}) = spindleOutput.(fn{ifn})(idx_to_keep);
            end
        end
    end

end


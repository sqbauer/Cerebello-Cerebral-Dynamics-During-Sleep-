%% extract sleep spindles from eeg/lfp data
function output = ExtractRippleEvents(input_signal,fs,emg)

% set fixed variables
lower_boundary = 110; % 60
upper_boundary = 180; % 250
minDuration = round(0.02 *fs); % 2 ms 
maxDuration = round(.2*fs); % 200 ms
maxMergeDistance = round(.005*fs); % 5 ms
idx_nan =[];
z_score_threshold = 15;

% create filtered signals
if sum(isnan(input_signal)) > 0
    idx_nan = isnan(input_signal);
    input_signal = fillmissing(input_signal,"linear");
end
ripple_filtered = filter_staf(input_signal,fs,lower_boundary,upper_boundary,5);

% get threshold values per filtered signal
input_signal(idx_nan) = nan;
% ripple_filtered(idx_nan) = nan;
[amplitude_signal, threshold_detection, threshold_start_end ] =  getThresholdValuesRippleDetection(ripple_filtered,5,2,fs,idx_nan);
output_ripple_signal = GetStartOfEventAndPeak(amplitude_signal,threshold_detection, threshold_start_end,maxMergeDistance,[],minDuration);
output_ripple_signal = filterSpindleOutput(output_ripple_signal);
output_ripple_signal.threshold_detection = threshold_detection;
output_ripple_signal.threshold_start_end = threshold_start_end;
output_ripple_signal.amplitude_signal_for_threshold = amplitude_signal;

if nargin ==3
% Remove unwanted ripples from emg
% create filtered signals for EMG
if sum(isnan(emg)) > 0
    idx_nan = isnan(emg);
    emg = fillmissing(emg,"linear");
end
ripple_filtered_emg = filter_staf(emg,fs,lower_boundary,upper_boundary,5);

% get threshold values per filtered signal
emg(idx_nan) = nan;
% ripple_filtered(idx_nan) = nan;
[amplitude_signal_emg, threshold_detection_emg, threshold_start_end_emg] =  getThresholdValuesRippleDetection(ripple_filtered_emg,5,2,fs,idx_nan);
output_ripple_signal_emg = GetStartOfEventAndPeak(amplitude_signal_emg,threshold_detection_emg, threshold_start_end_emg,maxMergeDistance,[],minDuration);
output_ripple_signal_emg = filterSpindleOutput(output_ripple_signal_emg);
output_ripple_signal_emg.threshold_detection = threshold_detection_emg;
output_ripple_signal_emg.threshold_start_end = threshold_start_end_emg;
output_ripple_signal_emg.amplitude_signal_for_threshold = amplitude_signal_emg;


output_ripple_signal = RemoveEMGRipples(output_ripple_signal,output_ripple_signal_emg);
end



ampl_input_signal = amplitude_signal;
mean_ampl_signal = mean(ampl_input_signal,'omitnan');
std_ampl_signal = std(ampl_input_signal,'omitnan');
z_score_input_signal = (ampl_input_signal-mean_ampl_signal)./std_ampl_signal;

% include the filtered spindle, number of cycles, cyclefrequency and the
% strongest frequency from the fast fourier spectrum
logical_vector_spindle = zeros(1,length(input_signal));
for ispindle = 1:length(output_ripple_signal.idx_event)
output_ripple_signal.filtered_spindle{ispindle} = ripple_filtered(output_ripple_signal.idx_event{ispindle});
pks = findpeaks(ripple_filtered(output_ripple_signal.idx_event{ispindle}),"MinPeakHeight",output_ripple_signal.threshold_start_end);
output_ripple_signal.numCycles(ispindle) = length(pks);
output_ripple_signal.cycleFreq(ispindle) = fs*length(pks)/length(output_ripple_signal.idx_event{ispindle});
output_ripple_signal.fftStrongestFreq(ispindle) = getStrongestFrequency(ripple_filtered(output_ripple_signal.idx_event{ispindle}),fs);
logical_vector_spindle(output_ripple_signal.idx_event{ispindle}) = 1;
end
output_ripple_signal.logical_vector_spindle = logical_vector_spindle;


output = output_ripple_signal;
output = filterArtifacts(output,z_score_input_signal);
if ispindle>0
output = filterRippleOutput(output);
end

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

%% FUNCTIONS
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

    function rippleOutput = filterRippleOutput(rippleOutput)
        % filter based on duration
        num_cycles_events = rippleOutput.numCycles;
        idx_to_del = find(num_cycles_events<3);
        idx_to_keep = 1:length(num_cycles_events);
        idx_to_keep(idx_to_del) = [];

        fn = fieldnames(rippleOutput);
        for ifn =1:length(fn)
            if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold') && ~contains(fn{ifn},'vector')
                rippleOutput.(fn{ifn}) = rippleOutput.(fn{ifn})(idx_to_keep);
            end
        end
    end

    function rippleOutput = RemoveEMGRipples(rippleOutput,emgOutput)
        ripples = rippleOutput.idx_start;
        emg_ripples = emgOutput.idx_start;
        timeWindow = 0.01*fs; % 10 ms

        [ripples_to_remove, ~] = CheckForCloseEvents(ripples,emg_ripples,timeWindow);
        idx_to_remove = ismember(ripples_to_remove,ripples);
        idx_to_keep = 1:length(ripples);
        idx_to_keep(idx_to_remove) = [];

        fn = fieldnames(rippleOutput);
        for ifn = 1:length(fn)
            if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold') 
                rippleOutput.(fn{ifn}) = rippleOutput.(fn{ifn})(idx_to_keep);
            end
        end
    end

    function rippleOutput = filterArtifacts(rippleOutput,z_score_input_signal)
        idx_to_keep = [];
        for is = 1:length(rippleOutput.idx_start)
            idx = rippleOutput.idx_event{is};
            z_score_spindle = z_score_input_signal(idx);
            if max(abs(z_score_spindle)) < z_score_threshold
                idx_to_keep = [idx_to_keep,is];
            end
        end

        fn = fieldnames(rippleOutput);
        for ifn =1:length(fn)
            if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold') 
                rippleOutput.(fn{ifn}) = rippleOutput.(fn{ifn})(idx_to_keep);
            end
        end


    end

end


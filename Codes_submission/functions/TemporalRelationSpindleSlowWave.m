function [snippets, mean_snippet, SpindleOutput, events, phase_events, SlowWaveSignal] = TemporalRelationSpindleSlowWave(input_signal,fs,time_vector)
if nargin == 2
    time_vector = createtimevector(input_signal,fs);
end
SpindleOutput = ExtractSpindleEvents(input_signal,fs);
if sum(isnan(input_signal)) > 0
    idx_nan = isnan(input_signal);
    input_signal = fillmissing(input_signal,"linear");
end
SlowWaveSignal = filter_staf(input_signal,fs,0.5,4,5);
input_signal(idx_nan) = nan;

events = time_vector(SpindleOutput.idx_start);
snippetSize = 2*fs;
if length(events) >2
snippets = ExtractSnippetAroundEvent(events,SlowWaveSignal,time_vector,snippetSize);
mean_snippet = mean(snippets,'omitnan');
else
    snippets = nan(2,snippetSize);
    mean_snippet = nan(1,snippetSize+1);
end
% include the phase of the slow wave at onset of spindle to the output
phaseSlowWave = angle(hilbert(SlowWaveSignal));
idx_events = SpindleOutput.idx_start;
phase_events = phaseSlowWave(idx_events);
end

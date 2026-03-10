function output = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,n_std,emg_raw)
% emg = raw emg signal
% fs = sampling frequency (Hz)
% MinPeakDistance is the minimum distance between two twitches
% n_std determines the detection threshold of how much the peak of the
% rectified signal should be off from the mean

if nargin == 2
    MinPeakDistance = .1;
    n_std = 5;
elseif nargin == 3
    n_std = 5;
end
%%
idx_nan =[];
maxDuration = round(2*fs);
minDuration = round(0.02*fs);
% minDuration = round(0.2*fs);

% n_std = 8;
emg_rectified = rectify(emg,fs);
if sum(isnan(emg_rectified)) > 0
    idx_nan = isnan(emg_rectified);
    emg_rectified = fillmissing(emg_rectified,"linear");
end
emg_rectified = smooth(emg_rectified,fs/100);
emg_rectified(idx_nan) = nan;
[threshold_detection, threshold_start_end] =  getThresholdValues(emg_rectified,n_std);
if sum(isnan(emg_rectified)) > 0
    emg_rectified = fillmissing(emg_rectified,"linear");
end
output = GetStartOfEventAndPeakTwitch(emg_rectified, threshold_detection, threshold_start_end,MinPeakDistance*fs,MinPeakDistance);

% filter based on max duration
duration_events = output.duration_event;
idx_too_long_events = find(duration_events>maxDuration);
idx_to_delete = idx_too_long_events;
idx_to_delete = unique(idx_to_delete);
idx_to_keep = 1:length(duration_events);
idx_to_keep(idx_to_delete) = [];

fn = fieldnames(output);
for ifn =1:length(fn)
    if ~contains(fn{ifn},'logical')
        output.(fn{ifn}) = output.(fn{ifn})(idx_to_keep);
    end
end

% filter based on min duration
duration_events = output.duration_event;
idx_too_short_events = find(duration_events<minDuration);
idx_to_delete = idx_too_short_events;
idx_to_delete = unique(idx_to_delete);
idx_to_keep = 1:length(duration_events);
idx_to_keep(idx_to_delete) = [];

fn = fieldnames(output);
for ifn =1:length(fn)
    if ~contains(fn{ifn},'logical')
        output.(fn{ifn}) = output.(fn{ifn})(idx_to_keep);
    end
end


% Get out duplicates
idx_start = output.idx_start;
[~, IA] = unique(idx_start);

fn = fieldnames(output);
for ifn =1:length(fn)
    if ~contains(fn{ifn},'logical')
        output.(fn{ifn}) = output.(fn{ifn})(IA);
    end
end

idx_start = output.idx_start;

% Only keep twitches that have no background tone
windowQuiet = fs;
idx_start = output.idx_start;
idx_to_keep = [];
for i=1:length(idx_start)
    idx_temp = idx_start(i)-windowQuiet:idx_start(i);
    idx_temp(idx_temp<1) = [];
    idx_temp = round(idx_temp);
    if length(idx_temp)>2 && sum(emg_rectified(idx_temp)>mean([threshold_detection])) <= sum(output.logical_vector_twitch(idx_temp))
        idx_to_keep = [idx_to_keep,i];
    end
end

fn = fieldnames(output);
for ifn =1:length(fn)
    if ~contains(fn{ifn},'logical')
        output.(fn{ifn}) = output.(fn{ifn})(idx_to_keep);
    end
end
% disp([num2str(length(idx_start)),' - ', num2str(length(idx_to_keep))])

output.threshold_detection = threshold_detection;
output.threshold_start_end = threshold_start_end;

if nargin == 5
for itwitch = 1:length(output.idx_event)
output.fftStrongestFreq(itwitch) = getStrongestFrequency(emg_raw(output.idx_event{itwitch}),fs);
[frequencies, powerSpectrum] = calculatePowerSpectrum(emg_raw(output.idx_event{itwitch}), fs);
output.powerSpectrum(itwitch,:) = powerSpectrum;
output.powerSpectrumFreq(itwitch,:) = frequencies;
end
end

try
tv = createtimevector(emg,fs);
dur_trace = tv(end);
num_twitches = length(output.idx_start);
output.dur_trace = dur_trace;
output.twitch_freq = (num_twitches./dur_trace)*60;
output.twitch_freq_unit = 'num of twitch per minute';
catch me
output.dur_trace = [];
output.twitch_freq = [];
output.twitch_freq_unit = me.message;
end
% figure(1)
% ax(1) = subplot(2,1,1);
% hold off
% plot(emg)
% 
% ax(2) = subplot(2,1,2);
% hold off
% plot(emg_rectified)
% hold on
% yline(threshold_detection)
% yline(threshold_start_end)
% xline(output.idx_start)
% xline(output.idx_end)
% 
% linkaxes(ax,'x')
% xlim([output.idx_start(1)-3*fs output.idx_start(1)+4*fs])
end
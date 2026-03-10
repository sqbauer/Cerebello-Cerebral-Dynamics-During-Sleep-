function filtered_signal = stop_band(unfiltered,fs,lower_cutoff, higher_cutoff)

% Example signal and sampling frequency
signal = unfiltered;  % Replace with your actual signal
Fs = fs;  % Replace with your actual sampling frequency

% Design a bandstop filter to remove 50-60 Hz
d = designfilt('bandstopiir', ...
               'FilterOrder', 2, ...
               'HalfPowerFrequency1', lower_cutoff, ...
               'HalfPowerFrequency2', higher_cutoff, ...
               'DesignMethod', 'butter', ...
               'SampleRate', Fs);

% Apply the filter to the signal
filtered_signal = filtfilt(d, signal);

end
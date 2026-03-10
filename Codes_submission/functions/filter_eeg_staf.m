% Load your raw EEG data into a variable, assuming it's called 'rawEEGData'
function filteredEEGData = filter_eeg_staf(rawEEGData,fs,lowCutoff,highCutoff,order)
% Define filter parameters
% fs = 1000; % Sampling frequency (adjust as needed)
% lowCutoff = 10; % Low-pass cutoff frequency (10 Hz)
% highCutoff = 15; % High-pass cutoff frequency (15 Hz)
% order = 4; % Filter order (adjust as needed)
% based on Uygun et al. 2019 "Validation of an automated sleep spindle
% detection method for mouse electroencephalography" 

% Create a Butterworth band-pass filter
filterSpecs = designfilt('bandpassiir', 'FilterOrder', order, ...
    'HalfPowerFrequency1', lowCutoff, 'HalfPowerFrequency2', highCutoff, ...
    'SampleRate', fs);

% % Define filter parameters
% % fs = 1000; % Sampling frequency (adjust as needed)
% % lowCutoff = 10; % Low-pass cutoff frequency (10 Hz)
% % highCutoff = 15; % High-pass cutoff frequency (15 Hz)
% stopband1 = 3; % First stopband frequency (3 Hz)
% stopband2 = 22; % Second stopband frequency (22 Hz)
% % order = 4; % Filter order (adjust as needed)
% 
% % Create a Butterworth band-pass filter
% filterSpecs = designfilt('bandpassiir', 'FilterOrder', order, ...
%     'HalfPowerFrequency1', lowCutoff, 'HalfPowerFrequency2', highCutoff, ...
%     'SampleRate', fs, 'StopbandAttenuation1', stopband1, 'StopbandAttenuation2', stopband2);

% Apply the filter to the EEG data
filteredEEGData = filtfilt(filterSpecs, rawEEGData);

% % Compute the root-mean-square (RMS) using a 750 ms window
% windowSize = 750; % Window size in milliseconds
% windowSizeSamples = windowSize * (fs / 1000); % Convert to samples
% RMS = sqrt(conv(filteredEEGData.^2, ones(1, windowSizeSamples), 'same'));

% % Plot the RMS signal
% time = (1:length(RMS)) / fs; % Time axis in seconds

% % Plot the filtered EEG data and RMS
% figure(4);
% subplot(2, 1, 1);
% plot(time, filteredEEGData);
% xlabel('Time (s)');
% ylabel('Filtered EEG Data');
% title('Filtered EEG Data (10-15 Hz)');
% 
% subplot(2, 1, 2);
% hold off
% plot(time, RMS);
% hold on
% plot(time,ampl_filt_eeg*10)
% xlabel('Time (s)');
% ylabel('RMS');
% title('Root-Mean-Square (RMS)');

% Additional analysis can be performed on RMS data as described in the paper
end
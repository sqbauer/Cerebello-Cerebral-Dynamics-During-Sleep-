function strongest_frequency_hz = getStrongestFrequency(time_series,sampling_rate)

% Assuming you have your time series data stored in the variable 'time_series'
% Define your sampling rate and the number of data points
if nargin == 1
sampling_rate = 1000;  % Hz
end
N = length(time_series);

% Step 2: Apply the FFT
fft_result = fft(time_series);

% Step 3: Calculate the frequency bins
frequency_bins = (0:N-1) * (sampling_rate / N);

% Step 4: Identify the Strongest Frequency Component
[~, strongest_frequency_index] = max(abs(fft_result(1:round(N/2))));  % Consider only the positive frequencies
strongest_frequency = frequency_bins(strongest_frequency_index);

% Step 5: Convert to Hz
strongest_frequency_hz = strongest_frequency;

% Display the result
% disp(['The strongest frequency component is approximately ', num2str(strongest_frequency_hz), ' Hz']);


end
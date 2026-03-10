function [amplitude_signal, threshold_detection, threshold_start_end ] =  getThresholdValuesRippleDetection(signal,nt,ns,fs,idx_nan)
amplitude_signal = abs(hilbert(fillmissing(signal,'linear')));
% amplitude_signal = calculate_rms(signal,floor(20*fs/1000));
% idx_nan = isnan(signal);
%         amplitude_signal = abs(hilbert(signal));
amplitude_signal(idx_nan) = nan;
mean_ampl = mean(amplitude_signal,'omitnan');
std_ampl = std(amplitude_signal,'omitnan');

threshold_detection = mean_ampl+(nt*std_ampl);
threshold_start_end = mean_ampl + (ns*std_ampl);


%     function rms_values = calculate_rms(signal, window_length)
%         num_windows = floor(length(signal) / window_length);
%         rms_values = zeros(1, num_windows);
% 
%         for i = 1:num_windows
%             start_idx = (i - 1) * window_length + 1;
%             end_idx = start_idx + window_length - 1;
%             window = signal(start_idx:end_idx);
%             rms_values(i) = sqrt(mean(window.^2));
%         end
%     end
end
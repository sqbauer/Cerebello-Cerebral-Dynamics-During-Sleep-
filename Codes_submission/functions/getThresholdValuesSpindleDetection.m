function [amplitude_signal, threshold_detection, threshold_start_end ] =  getThresholdValuesSpindleDetection(signal,n)
        amplitude_signal = abs(hilbert(signal));
        mean_ampl = mean(amplitude_signal,'omitnan');
        std_ampl = std(amplitude_signal,'omitnan');

        threshold_detection = mean_ampl+(n*std_ampl);
        threshold_start_end = mean_ampl + std_ampl;
end
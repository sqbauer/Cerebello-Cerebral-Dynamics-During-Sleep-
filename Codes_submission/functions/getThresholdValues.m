function [threshold_detection, threshold_start_end] =  getThresholdValues(signal,n)
        mean_ampl = median(signal,'omitnan');
        std_ampl = std(signal,'omitnan');

        threshold_detection = mean_ampl+n*std_ampl;
        threshold_start_end = mean_ampl + std_ampl;
end
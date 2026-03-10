function [baseline_value,peak_modulation,loc_peak] = getPeakValue(matrix,idx_baseline,idx_peak)
    
    for i=1:size(matrix,1)
        if sum(matrix(i,:)) == 0 || sum(isnan(matrix(i,:))) > 0
            baseline_value(i) = nan;
            peak_modulation(i) = nan;
            loc_peak(i) = nan;
        else
        baseline_value(i) = mean(matrix(i,idx_baseline));
        std_baseline = std(matrix(i,idx_baseline));
        peak_modulation(i) = (max(matrix(i,idx_peak))-baseline_value(i))/std_baseline;
%         [peak_modulation(i),loc_peak(i)] = max(matrix(i,idx_peak));
        [peak_modulation(i)] = mean(matrix(i,idx_peak));

        end
    end

end
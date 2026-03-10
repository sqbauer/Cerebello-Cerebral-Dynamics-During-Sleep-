function [latencies, peakValues, latenciesTime]= extractLatencies(matrix,xvector,timeOfStim,n_std,timeToCheck)
length_signal = length(matrix(1,:));
[~,idx_stim] = min(abs(xvector-timeOfStim));
idx_baseline = round(idx_stim/4):round((3*idx_stim)/4);
timeToCheck1 = timeToCheck(1);
[~, idxToCheck1] = min(abs(xvector-timeToCheck1));
timeToCheck2 = timeToCheck(2);
[~, idxToCheck2] = min(abs(xvector-timeToCheck2));
idxToCheck = idxToCheck1:idxToCheck2;

for i=1:size(matrix,1)
    temp_signal = matrix(i,:);
    if sum(isnan(temp_signal)) == length(temp_signal)
        latencies(i) = nan;
        peakValues(i) = nan;
        continue
    end
    mean_baseline = mean(temp_signal(idx_baseline));
    std_baseline = std(temp_signal(idx_baseline));
    diff_baseline_signal = abs(temp_signal-mean_baseline/std_baseline);
    [Ypk, Xpk] = findpeaks(abs(diff_baseline_signal(idxToCheck)),"NPeaks",1,"SortStr","descend","MinPeakHeight",n_std);    
    
    if isempty(Xpk)
        latencies(i) = nan;
        peakValues(i) = nan;
    else
%         idx_above_threshold = find(diff_baseline_signal>n_std);
%         latencies(i) = idx_above_threshold(1);
        latenciesTime(i) = xvector(idxToCheck(Xpk));
        latencies(i) = idxToCheck(Xpk);
%         peakValues(i) = Ypk;
        peakValues(i) = temp_signal(idxToCheck(Xpk));
    end
end
end
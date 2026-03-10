function [mean_rising_time, mean_peak_time] = get_statistics_psth_sleep_paper_miniscope(matrix_resp,xvector,idx_to_use)
%% Extract value for change
% matrix = mean_snippet_rem;

mean_matrix = mean(matrix_resp,'omitnan');
idx_peak = idx_to_use;
timewindowbaselineend = -500;
idx_baseline = find(xvector<timewindowbaselineend);

for i=1:size(matrix_resp,1)
    matrix_line = matrix_resp(i,:);

[~,LOCS] = findpeaks(matrix_line(idx_peak),"MinPeakHeight",2,"SortStr","descend","NPeaks",1);
if isempty(LOCS)
    [~,idxmax] = max(matrix_line(idx_peak));
    if idxmax == 1 || idxmax == length(idx_peak)
        peak_time(i) = xvector(idx_peak(idxmax));
    else
        % error('s')
    end
else
    peak_time(i) = xvector(idx_peak(LOCS(1)));
end

mean_matrix_line = mean(matrix_line(idx_baseline));
std_matrix_line = std(matrix_line(idx_baseline));
y = matrix_line;
threshold = mean_matrix_line-std_matrix_line;
idx = find((y(1:end-1) - threshold) .* (y(2:end) - threshold) < 0);
crossings = arrayfun(@(k) ...
    interp1([y(k), y(k+1)], [xvector(k), xvector(k+1)], threshold), idx);
crossings_before_zero = crossings(crossings < 0);
if isempty(crossings_before_zero)
rising_time(i) = nan;
else
rising_time(i) = crossings_before_zero(end);
end

end

if i > 1
mean_rising_time = mean(rising_time,'omitnan');
mean_peak_time = mean(peak_time,'omitnan');
else
mean_rising_time = nan;
mean_peak_time = nan;
end    




% figure(1)
% hold off
% plot(xvector,mean_matrix)
% hold on
% yline(mean_matrix_baseline-std_matrix_baseline)
% xline(crossing_needed)
% xlim([-0.05 0.05])
end


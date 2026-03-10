function [crossing_needed, trough_time_mean] = get_statistics_snippet_sleep_paper(matrix,xvector,idx_to_use)
%% Extract value for change
% matrix = mean_snippet_rem;
if nargin == 3
    matrix = matrix(idx_to_use,:);
    if length(idx_to_use) == 1
        matrix(2,:) = nan(1,size(matrix,2));
        matrix(3,:) = nan(1,size(matrix,2));
    end
end
timewindowToCheck = 0.1; % in seconds
mean_matrix = mean(matrix,'omitnan');
idx_trough_period = find(xvector>0&xvector<timewindowToCheck);
idx_baseline = find(xvector>-.5&xvector<0);

[~,LOCS] = findpeaks(-mean_matrix(idx_trough_period),"NPeaks",1,"SortStr","descend");
if isempty(LOCS)
    trough_time_mean = nan;
else
    trough_time_mean = xvector(idx_trough_period(LOCS));
end
mean_matrix_baseline = mean(mean_matrix(idx_baseline));
std_matrix_baseline = std(mean_matrix(idx_baseline));

y = mean_matrix;
threshold = mean_matrix_baseline-std_matrix_baseline;
idx = find((y(1:end-1) - threshold) .* (y(2:end) - threshold) < 0);
crossings = arrayfun(@(k) ...
    interp1([y(k), y(k+1)], [xvector(k), xvector(k+1)], threshold), idx);
crossings_before_zero = crossings(crossings < 0);
if isempty(crossings_before_zero)
crossing_needed = nan;
else
crossing_needed = crossings_before_zero(end);
end

% figure(1)
% hold off
% plot(xvector,mean_matrix)
% hold on
% yline(mean_matrix_baseline-std_matrix_baseline)
% xline(crossing_needed)
% xlim([-0.05 0.05])
end

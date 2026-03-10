function [significant_points, p] = findSigDatapoints(matrix1,matrix2)
% Let's assume matrix1 and matrix2 are your two matrices with values over time

% Compute the mean and standard deviation of each matrix
mean1 = mean(matrix1);
mean2 = mean(matrix2);
std1 = std(matrix1);
std2 = std(matrix2);

% Perform paired t-test
[h, p] = ttest(matrix1, matrix2); % This will perform the test at each time point

% Adjust the significance level for multiple comparisons using Bonferroni correction
alpha = 0.05; % Chosen significance level
n_time_points = size(matrix1, 2); % Number of time points
n_comparisons = n_time_points; % Number of comparisons equals number of time points
alpha_corrected = min(alpha / n_comparisons, 1); % Ensure corrected alpha doesn't exceed 1

% Determine significant differences after correction
% significant_points = find(p < alpha_corrected);
significant_points = (p < alpha_corrected);
% significant_points = (p < alpha);

end
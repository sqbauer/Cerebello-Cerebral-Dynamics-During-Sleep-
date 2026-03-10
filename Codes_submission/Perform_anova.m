% Example data: replace this with your actual data
% data_to_check = [location1_data, location2_data, location3_data];
data_to_check = avg_twitch_during_spindle;
% Perform one-way ANOVA
[p_anova, tbl, stats] = anova1(data_to_check);

% Check if there are significant differences
if p_anova < 0.05
    fprintf('ANOVA indicates significant differences between brain locations.\n');
    
    % Perform Tukey's Honestly Significant Difference (HSD) post-hoc test
    [c, m, h, gnames] = multcompare(stats);
    
    % Display the results of post-hoc test
    fprintf('Tukey''s HSD post-hoc test results:\n');
    disp(table(gnames(c(:,1)), gnames(c(:,2)), c(:,end), ...
        'VariableNames', {'Location_1', 'Location_2', 'p_value'}));
else
    fprintf('ANOVA does not indicate significant differences between brain locations.\n');
end
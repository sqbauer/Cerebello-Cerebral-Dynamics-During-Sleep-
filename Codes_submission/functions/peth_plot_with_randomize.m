%% PETH plot with randomization and transformation into Z score
% function [z_score,peth_line,x] = peth_plot_with_randomize(events,spikes,n_sec,in_plot, in_norm,colorcode,num_rand)
% 
% [peth_line,x] = PETH_plot(events,spikes,n_sec,in_plot, in_norm,colorcode);
% peth_line_rand = zeros(num_rand,length(peth_line));
% for i=1:num_rand
%     rand_events = shuffle_events_sb(events);
%     peth_line_rand(i,:) = PETH_plot(rand_events,spikes,n_sec,0, in_norm,colorcode);
% end
% 
% mean_peth_line_rand = mean(peth_line_rand,'omitnan');
% std_peth_line_rand = std(peth_line_rand,'omitnan');
% z_score = (peth_line-mean_peth_line_rand)./std_peth_line_rand;
% end

function [z_score, peth_line, x] = peth_plot_with_randomize(events, spikes, n_sec, in_plot, in_norm, colorcode, num_rand)
    % Calculate the PETH for the actual events
    [peth_line, x] = PETH_plot(events, spikes, n_sec, in_plot, in_norm, colorcode);

    % Preallocate matrix for randomized PETH lines
    num_bins = length(peth_line);
    peth_line_rand = zeros(num_rand, num_bins);

    % Generate randomized PETH lines
    parfor i = 1:num_rand
        rand_events = shuffle_events_sb(events);
        rand_spikes = shuffle_events_sb(spikes);
        % peth_line_rand(i, :) = PETH_plot(rand_events, spikes, n_sec, 0, in_norm, colorcode);
        peth_line_rand(i, :) = PETH_plot(events, rand_spikes, n_sec, 0, in_norm, colorcode);
    end

    % Compute the mean and standard deviation of randomized PETH lines
    mean_peth_line_rand = mean(peth_line_rand, 1, 'omitnan');
    std_peth_line_rand = std(peth_line_rand, 0, 1, 'omitnan');

    % Compute the Z-score
    z_score = (peth_line - mean_peth_line_rand) ./ std_peth_line_rand;
end
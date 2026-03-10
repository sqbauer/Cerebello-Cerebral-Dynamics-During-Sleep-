% function [PSTH_conv, x] = PETH_plot(events,spikes,n_sec,in_plot, in_norm,colorcode)
% 
% %PSTH_plot
% %   PSTH - PeriStimulus Time Histogram
% %   Shows a bar histogram with spike rate in the moment around an event
% %   (such as simple spike rate before and after a complex spike)
% %   Events: In the example above are the complex spikes the events, which
% %   are set to timepoint t=0
% %   Spikes: In the example above are the simple spikes the spikes
% %   plot, if you want to show the plot: plot = 1
% %   if you don't want to plot the psth, use plot = 0
% 
% if nargin == 2
% in_plot = 0;
% in_norm = 0;
% colorcode = rand(1,3);
% end
% 
% if nargin == 3
% in_norm = 0;
% colorcode = rand(1,3);
% end
% 
% if nargin == 4
% colorcode = rand(1,3);
% end
% 
% 
% % settings used for the MDJ figure
% % t_win = [-2 2];		% time window around puff in ms
% % binsize = 0.01;	% binsize of PSTH in s
% % binsize_conv = 0.001;
% % hist_binwins_templ = t_win(1):binsize:t_win(2);	% is template for histogram
% % conv_timesteps = t_win(1):binsize_conv:t_win(2);
% % WOI = [t_win(1):0.001:t_win(2)];
% % 
% % width_var = 0.005% is in s, this is to change the width of the kernel convolution 
% % kern_size = 0.001;
% % x = WOI;
% 
% t_win = [-n_sec n_sec];
% % t_win = [-.5 .5];
% % t_win = [-2 2];
% % binsize = 0.1;
% num_bins = 60;
% binsize = (t_win(2)-t_win(1))/num_bins;
% % binsize = 0.0005;
% binsize_conv = binsize/5;
% hist_binwins_templ = t_win(1):binsize:t_win(2);
% conv_timesteps = t_win(1):binsize_conv:t_win(2);
% % width_var = 0.005; % is in s, this is to change the width of the kernel convolution 
% width_var = binsize/2;
% WOI = t_win(1):0.001:t_win(2);
% x = t_win(1):binsize/5:t_win(2); 
% kern_size = 0.01;
% 
% if ~isempty(events) && ~isempty(spikes)
% clear all_hists
% idx = 1;
% for iii=1:numel(events); 
%     hist_timebins = [hist_binwins_templ+events(iii)];
%     all_hists(idx,:) = histc(spikes, hist_timebins);
%     idx = idx + 1 ;
% end
% 
% PSTH = sum(all_hists);
% 
% spikerate_hz = 1;                                   % if you want to see count set 0, if you want to see spike rate set 1;
% if spikerate_hz == 1;
%     PSTH = PSTH / (numel(events)*binsize);
% end
% 
% % width_var = 0.1; % is in s, this is to change the width of the kernel convolution 
% 
% 
% % now we compute the density distribution
% CSs_lats_puff_trig = cell2mat(arrayfun(@(X) spikes-X, events, 'UniformOutput', 0));
% [PSTH_CSs_kernconv, time_lags] = ksdensity(CSs_lats_puff_trig, [conv_timesteps], 'kernel', 'normal', 'width', width_var);
% multipl_fc = 1;
% % multipl_fc = sum(histc(CSs_lats_puff_trig, hist_binwins_templ))/ (sum(PSTH_CSs_kernconv)/(width_var/binsize));
% multipl_fc = sum(PSTH)/sum(PSTH_CSs_kernconv)*binsize/binsize_conv;
% to_export_kernconv = PSTH_CSs_kernconv * multipl_fc;
% to_export_timesteps = time_lags;
% 
% PSTH_conv = PSTH_CSs_kernconv*multipl_fc;
% 
% if in_plot == 1
% figure
% ax(1) = subplot(2,1,2);
% bar(hist_binwins_templ+binsize*0.5, PSTH,'FaceColor',[1 0.6 0],'EdgeColor', 'none');
% hold on
% plot([conv_timesteps], PSTH_conv,'color', 'g','linewidth',2);
% title('PSTHs');
% xlabel('time to event (sec)');
% ylabel(['Frequency (Hz) Binsize: ', num2str(binsize)]);
% 
% hold off
% end
% 
% 
% clear shaggy
% 
% for ii = 1:numel(events)
%     shaggy(ii,:) = zeros(1,numel(WOI));
%     shaggy(ii,[histc(spikes-events(ii),[WOI])>0]) = 1;
% end
% shaggy = shaggy(any(shaggy,2),:);
% try
%     colorcode;
% catch
% colorcode =[38 169 225]./255;
% end
% 
% if in_plot == 1
%     ax(2) = subplot(2,1,1); 
% %     imagesc(WOI,[1:size(shaggy,1)],shaggy),colormap(bone)
%     for iii=1:size(shaggy,1)
%         scatter(WOI(find(shaggy(iii,:)==1)),iii,'.','MarkerEdgeColor',colorcode)
%         hold on
%     end
%     linkaxes(ax,'x')
% end
% if in_norm == 1
% PSTH_conv = PSTH_conv./max(PSTH_conv);
% % PSTH_conv = PSTH_conv / mean(PSTH_conv(1:(length(PSTH_conv)/10)));
% end
% else
%     PSTH_conv = nan(1,length(conv_timesteps));
%     warning('Empty event array. Return NaN values')
% end
% 
% end
function [PSTH_conv, x] = PETH_plot(events, spikes, n_sec, in_plot, in_norm, colorcode)
    % PETH_plot
    %   PeriStimulus Time Histogram
    %   Generates a PSTH for spikes relative to events and optionally plots the results.

    % Handle default input arguments
    if nargin < 4, in_plot = 0; end
    if nargin < 5, in_norm = 0; end
    if nargin < 6, colorcode = rand(1, 3); end

    % Time and binning settings
    t_win = [-n_sec, n_sec];
    num_bins = 60; 
%     num_bins = 100; 
    binsize = diff(t_win) / num_bins;
    binsize_conv = binsize / 5;
    hist_binwins = t_win(1):binsize:t_win(2);
    conv_timesteps = t_win(1):binsize_conv:t_win(2);
    width_var = binsize / 2;
    x = conv_timesteps; % Output time points

    % Initialize output
    PSTH_conv = nan(1, length(conv_timesteps));
    
    if isempty(events) || isempty(spikes)
        warning('Empty events or spikes array. Returning NaN values.');
        return;
    end

    % Histogram computation
    all_hists = zeros(numel(events), numel(hist_binwins) - 1); % Preallocate
    for i = 1:numel(events)
        all_hists(i, :) = histcounts(spikes, hist_binwins + events(i));
    end
    PSTH = sum(all_hists, 1) / (numel(events) * binsize); % Spike rate in Hz

    % Kernel density estimation
    latencies = arrayfun(@(e) spikes - e, events, 'UniformOutput', false);
    latencies = cell2mat(latencies);
    [PSTH_kern, time_lags] = ksdensity(latencies, conv_timesteps, ...
                                       'Kernel', 'normal', 'Width', width_var);

    % Scaling kernel density to match histogram
    scale_factor = sum(PSTH) / (sum(PSTH_kern) * (binsize_conv / binsize));
    PSTH_conv = PSTH_kern * scale_factor;

    % Normalize if requested
    if in_norm
        PSTH_conv = PSTH_conv / max(PSTH_conv);
    end

    % Plotting
    if in_plot
        figure;

        % Raster plot
        subplot(2, 1, 1);
        hold on;
        parfor i = 1:numel(events)
            event_spikes = spikes(spikes > events(i) + t_win(1) & spikes < events(i) + t_win(2)) - events(i);
            scatter(event_spikes, i * ones(size(event_spikes)), '.', 'MarkerEdgeColor', colorcode);
        end
        title('Raster Plot');
        xlabel('Time to Event (s)');
        ylabel('Trial');
        hold off;

        % PSTH plot
        subplot(2, 1, 2);
        bar(hist_binwins(1:end-1) + binsize / 2, PSTH, 'FaceColor', [1, 0.6, 0], 'EdgeColor', 'none');
        hold on;
        plot(conv_timesteps, PSTH_conv, 'g', 'LineWidth', 2);
        title('PSTH');
        xlabel('Time to Event (s)');
        ylabel(['Spike Rate (Hz), Bin size: ', num2str(binsize)]);
        hold off;

        linkaxes(findall(gcf, 'Type', 'axes'), 'x'); % Sync axes for zooming
    end
end

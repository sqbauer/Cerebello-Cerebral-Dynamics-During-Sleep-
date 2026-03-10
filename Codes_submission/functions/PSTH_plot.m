function [PSTH_conv, x] = PSTH_plot(events,spikes,in_plot, in_norm)

%PSTH_plot
%   PSTH - PeriStimulus Time Histogram
%   Shows a bar histogram with spike rate in the moment around an event
%   (such as simple spike rate before and after a complex spike)
%   Events: In the example above are the complex spikes the events, which
%   are set to timepoint t=0
%   Spikes: In the example above are the simple spikes the spikes
%   plot, if you want to show the plot: plot = 1
%   if you don't want to plot the psth, use plot = 0
%   Input: events, spikes, in_plot, in_norm
%   Events to look around
%   Spikes that are counted and transformed into frequnecy around the
%   event, note that this is an average 
%   in_plot plot a scatterplot with the histogram beneath it
%   in_norm normalize the plot so the max value is set to 1

if nargin == 2
in_plot = 0;
in_norm = 0;
end

if nargin == 3
in_norm = 0;
end

t_win = [-1 1];
% t_win = [-.5 .5];
% t_win = [-2 2];
% binsize = 0.1;
num_bins = 200;
binsize = (t_win(2)-t_win(1))/num_bins;
% binsize = 0.0005;
binsize_conv = binsize/10;
hist_binwins_templ = t_win(1):binsize:t_win(2);
conv_timesteps = t_win(1):binsize_conv:t_win(2);
% width_var = 0.005; % is in s, this is to change the width of the kernel convolution 
width_var = binsize;

WOI = t_win(1):binsize_conv:t_win(2);
clear all_hists
idx = 1;
for iii=1:numel(events); 
    hist_timebins = [hist_binwins_templ+events(iii)];
    all_hists(idx,:) = histc(spikes, hist_timebins);
    idx = idx + 1 ;
end

PSTH = sum(all_hists);

spikerate_hz = 1;                                   % if you want to see count set 0, if you want to see spike rate set 1;
if spikerate_hz == 1;
    PSTH = PSTH / (numel(events)*binsize);
end

% width_var = 0.1; % is in s, this is to change the width of the kernel convolution 
kern_size = 0.01;

% now we compute the density distribution
CSs_lats_puff_trig = cell2mat(arrayfun(@(X) spikes-X, events, 'UniformOutput', 0));
[PSTH_CSs_kernconv, time_lags] = ksdensity(CSs_lats_puff_trig, [conv_timesteps], 'kernel', 'normal', 'width', width_var);
multipl_fc = 1;
% multipl_fc = sum(histc(CSs_lats_puff_trig, hist_binwins_templ))/ (sum(PSTH_CSs_kernconv)/(width_var/binsize));
multipl_fc = sum(PSTH)/sum(PSTH_CSs_kernconv)*binsize/binsize_conv;
to_export_kernconv = PSTH_CSs_kernconv * multipl_fc;
to_export_timesteps = time_lags;

PSTH_conv = PSTH_CSs_kernconv*multipl_fc;

if in_plot == 1
figure
ax(1) = subplot(2,1,2);
plot([conv_timesteps], PSTH_conv,'color', 'g','linewidth',2);
hold on
bar(hist_binwins_templ+binsize*0.5, PSTH,'FaceColor',[1 0.6 0],'EdgeColor', 'none');
title('PSTHs');
xlabel('time to event (sec)');
ylabel(['Frequency (Hz) Binsize: ', num2str(binsize)]);

hold off
end

x = WOI; 
clear shaggy

for ii = 1:numel(events)
    shaggy(ii,:) = zeros(1,numel(WOI));
    shaggy(ii,[histc(spikes-events(ii),[WOI])>0]) = 1;
end
shaggy = shaggy(any(shaggy,2),:);
if in_plot == 1
    ax(2) = subplot(2,1,1); 
    imagesc(WOI,[1:size(shaggy,1)],shaggy),colormap(bone)
    linkaxes(ax,'x')
end
if in_norm == 1
% PSTH_conv = normalize(PSTH_conv);
PSTH_conv = PSTH_conv / mean(PSTH_conv(1:(length(PSTH_conv)/10)));
end
end
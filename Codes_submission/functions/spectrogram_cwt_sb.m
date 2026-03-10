% function [cwt_data, f_cwt, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(input_signal,fs,flim,stepsize)
% if nargin == 2
%     flim = [0 100];
%     stepsize = 0.1;
% end
% if nargin == 3
%     stepsize = 0.1;
% end
% %%
% [cwt_data_raw, f_cwt_raw] = cwt(input_signal,fs,'FrequencyLimits',flim);
% cwt_data_raw = abs(cwt_data_raw);
% %%
% f_cwt = flim(1):stepsize:flim(2);
% cwt_data = zeros(length(f_cwt),size(cwt_data_raw,2));
% for ii=1:size(cwt_data,2)
%     cwt_data(:,ii) = interp1(f_cwt_raw,cwt_data_raw(:,ii),f_cwt);
% end
% end

function [cwt_data, f_cwt, cwt_data_raw, f_cwt_raw] = spectrogram_cwt_sb(input_signal, fs, flim, stepsize)
if nargin < 3
    flim = [0 100];
end
if nargin < 4
    stepsize = 0.1;
end
%% Normalize input signal
input_signal = normalize(input_signal);

%% Compute CWT
[cwt_data_raw, f_cwt_raw] = cwt(input_signal, fs, 'FrequencyLimits', flim);
cwt_data_raw = abs(cwt_data_raw);

%% Define new frequency axis and initialize output matrix
f_cwt = flim(1):stepsize:flim(2);
num_freqs = numel(f_cwt);
num_timepoints = size(cwt_data_raw, 2);
cwt_data = zeros(num_freqs, num_timepoints);

%% Parallelize interpolation using parfor
parfor ii = 1:num_timepoints
    cwt_data(:, ii) = interp1(f_cwt_raw, cwt_data_raw(:, ii), f_cwt, 'linear', 'extrap');
end
end

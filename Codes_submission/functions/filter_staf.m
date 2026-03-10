function filtered = filter_staf(unfiltered, fs, lower_boundary, upper_boundary,n_order)
% Butterworth bandpass filter
% Input:
%           Unfiltered      signal you want to filter
%           fs              sampling frequency (Hz)
%           lower boundary  cutoff frequency to use as high pass filter
%           higher boundary cutoff frequency to use as low pass filter
%           n_order is the order of the filter. Default is 1

if nargin ==4
    n_order = 1;
end


% fs = sampling frequency
if lower_boundary > 0
    [b,a] = butter(n_order,lower_boundary/(fs/2),'high');
    y = filtfilt(b,a,unfiltered);
else
    y = unfiltered;
end

if upper_boundary > 0
    [d,c] = butter(n_order,upper_boundary/(fs/2),'low');
    filtered = filtfilt(d,c,y);
else
    filtered = y;
end
end
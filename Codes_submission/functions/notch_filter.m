function output = notch_filter(input,fs,freq)
notch_freq = freq/(fs/2);                             % center freq
notch_bandw = notch_freq/10;                        % bandwith 
[bn, an] = iirnotch(notch_freq, notch_bandw);       % Notch filter with variables
output = filtfilt(bn,an,input);                        % apply notch filter
end
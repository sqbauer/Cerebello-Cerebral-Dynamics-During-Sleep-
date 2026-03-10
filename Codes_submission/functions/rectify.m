function rectified_signal_to_use = rectify(emg_signal,fs)
signal_to_use = emg_signal;
upper_limit = 600;
if sum(isnan(signal_to_use)) > 1
    idx_nan = isnan(signal_to_use);
    signal_to_use = fillmissing(signal_to_use,"linear");
else 
    idx_nan = [];
end
if upper_limit*2+1 > fs
    upper_limit = (fs/2)-1;
%     disp(['Upper limit is fs/2 +1 = ',num2str(upper_limit)])
end

if upper_limit < 150
%     filtered_signal_to_use = filter_staf(signal_to_use,fs,upper_limit,0);
%     disp(['High pass filtered > ',num2str(upper_limit),' Hz'])
filtered_signal_to_use = signal_to_use;
else
filtered_signal_to_use = filter_staf(signal_to_use,fs,150,upper_limit,5);
end

% rectified_signal_to_use = envelope(abs(filtered_signal_to_use),1000,'peak');
rectified_signal_to_use = abs(filtered_signal_to_use);

if ~isempty(idx_nan)
    rectified_signal_to_use(idx_nan) = nan;
end

end

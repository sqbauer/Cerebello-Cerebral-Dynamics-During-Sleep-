function [emg, eeg, cb, hip, fs, ref_signal, emg_raw] = giveSleepSignalsCathrinPaper(data,i)

fs = data(i).fs;
% Original method of getting the reference
if ~isempty(data(i).ref)
    ref_signal = data(i).(data(i).ref);
end

if ~isempty(data(i).ref_cb)
    ref_signal_cb = data(i).(data(i).ref_cb);
end

% Use this to play around/use other methods of getting the reference
% % % % if ~isempty(data(i).ref)
% % % %     ref_signal = data(i).(data(i).ref);
% % % % %     ref_signal = stop_band(ref_signal,fs,9,16);
% % % % %     ref_signal = zeros(size(ref_signal));
% % % % %     all_signals = [data(i).Front, data(i).M1, data(i).cb1, data(i).emg, data(i).Eye,data(i).Parietal, data(i).Hip];
% % % % %     all_signals = [data(i).Front, data(i).M1, data(i).cb1, data(i).emg, data(i).Eye,data(i).Parietal];
% % % % %     ref_signal = mean(all_signals,2);
% % % % %     output = EMG_LFP_ICA(all_signals',fs,[],size(all_signals,2),0.1,0);
% % % % end
% % % % 
% % % % if ~isempty(data(i).ref_cb)
% % % %     ref_signal_cb = data(i).(data(i).ref_cb);
% % % % %     ref_signal_cb = stop_band(ref_signal_cb,fs,9,16);
% % % % %     ref_signal_cb = zeros(size(ref_signal_cb));
% % % % %     ref_signal_cb = ref_signal;
% % % % end
% % % % 
% % % % % if output.foundUniformIC == 1
% % % % %     ref_signal = output.ICEMG';
% % % % %     ref_signal_cb = ref_signal;
% % % % % end


% EMG
emg = data(i).emg;
if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
    emg = emg-data(i).(data(i).ref_emg);
end
emg_raw = emg;
emg = filter_staf(emg,fs,150,0,5);


% EEG
eeg = data(i).M1;
if ~isempty(data(i).ref)
    eeg = eeg-ref_signal;
    %             eeg = filter_staf(eeg,fs,0.5,30,5);
end

% CB
if ~isempty(data(i).cb1)
    if contains(data(i).ref_cb,'cb1')
        cb = data(i).cb2;
    else
        cb = data(i).cb1;
    end
else
    cb = data(i).cb2;
end

if ~isempty(data(i).ref_cb) && ~ismissing(data(i).ref_cb)
%     cb = cb-data(i).(data(i).ref_cb);
    cb = cb-ref_signal_cb;
%     cb = cb -ref_signal;
    %             cb = cb-data(i).(data(i).ref);
end

% HIP
hip = data(i).Hip;
if ~isempty(data(i).ref)
    hip = hip-ref_signal;
    %             hip = hip-data(i).Front;
end

end
function [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i)
    ref = [];
    mc = data(i).MCNew;
    emg = data(i).EMGNew;
    tv = data(i).tvNew;
    fs = data(i).fsNew;
    try
    if isnan(mc(end))
        mc(end) = 0;
    end
    if isnan(emg(end))
        emg(end) = 0;
    end
    mc = notch_filter(mc,fs,50);
    emg = stop_band(emg,fs,50,60);
    
    emg = filter_staf(emg,fs,50,0,5);
%     emg = filter_staf(emg,fs,60,0,5);
    
    miniscope = data(i).C_All_Resampled;

    if ~isempty(data(i).FrontNew)
        ref = data(i).FrontNew;
    elseif ~isempty(data(i).EyeNew)
        ref = data(i).EyeNew;
    end
    
    if ~isempty(ref) && data(i).RefSubtracted == 0
        mc = mc-ref;
        emg = emg-ref;
    end

    if sum(isnan(emg)) > 0 
        emg = fillmissing(emg,'linear');
    end

    mc = makeSleepSignalClean(mc,data(i).sleep_scores_new,0);
    emg = makeSleepSignalClean(emg,data(i).sleep_scores_new,1);
%     emg = makeEMGSignalClean(emg,data(i).sleep_scores);
%     sleep_scores = data(i).sleep_scores_new;
    sleep_scores = data(i).sleep_scores;
    if isnan(emg(end))
        emg(end) = 0;
    end
    catch
        return
    end
end
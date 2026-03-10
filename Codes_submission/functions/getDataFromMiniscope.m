function [mc, emg, C_all, fs] = getDataFromMiniscope(data,i)

    mc = data(i).MCNew;
    if ~isempty(data(i).FrontNew)
    mc = mc-data(i).FrontNew;
    end
    
    emg = data(i).EMGNew;
    if ~isempty(data(i).FrontNew) && ~isempty(emg)
    emg = emg-data(i).FrontNew;
    end
    
    C_all = data(i).C_All_Resampled;
    
    fs = data(i).fsNew;

end
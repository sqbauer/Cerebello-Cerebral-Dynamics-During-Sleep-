%% show twitches and spindles together
clearvars -except data
MinPeakDistance = .1;

for i=1:length(data)
    emg = data(i).emg;
    eeg = data(i).M1;
    tv = data(i).tv(1:end-1);
    fs = data(i).fs;

    Twitches = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,3);
    Spindles = ExtractSpindleEvents(eeg,fs);
    
    figure(i)
    subplot(2,1,1)
    hold off
    ax(1) = plot(tv,eeg,'b');
    hold on
    for is = 1:length(Spindles.idx_start)
        idx = Spindles.idx_event{is};
        plot(tv(idx),eeg(idx),'r')
    end

    ax(2) = subplot(2,1,2);
    hold off
    plot(tv,normalize(emg),'b')
    hold on
    plot(tv,rectify(emg,fs),'g')
    for is = 1:length(Twitches.idx_start)
        idx = Twitches.idx_event{is};
        plot(tv(idx),emg(idx),'r')
    end

    linkaxes(ax,'x')
end
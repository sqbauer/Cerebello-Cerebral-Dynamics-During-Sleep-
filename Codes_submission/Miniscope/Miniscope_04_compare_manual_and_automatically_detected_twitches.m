clearvars -except data
close all
clc
for i=2%:length(data)
    [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i);
    rect_emg = rectify(emg,fs);
    twitchTimesManually = data(i).timeManualTwitch;
    if isempty(twitchTimesManually)
        continue
    end
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs);
    twitchTimes = tv(TwitchOutput.idx_start);
    
    [psth_line, x] = PETH_plot(twitchTimes',twitchTimesManually,2,1,0,[1 0 0]);

    emg_snippetsManual = ExtractSnippetAroundEvent(twitchTimesManually,rect_emg,tv,2*fs);
    emg_snippets = ExtractSnippetAroundEvent(twitchTimes,rect_emg,tv,2*fs);
    
    figure
    subplot(3,1,1)
    plotmeanandstd(emg_snippetsManual)

    subplot(3,1,2)
    plotmeanandstd(emg_snippets)
    
    subplot(3,1,3)
    plot(tv,rect_emg)
    hold on
    xline(twitchTimes,'r')
    xline(twitchTimesManually,'g')

    all_peth_lines(i,:) = psth_line;
    clear psth_line
end

figure
plotmeanandstd(all_peth_lines)
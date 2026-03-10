%% Plot twitch frequency per sleep state
clearvars -except data
n_sec = 2;
MinPeakDistance = .1;
twitch_n_std = 5;
twitchFreq = zeros(length(data),5);
sleepLabel{1} = 'NREM1';
sleepLabel{2} = 'NREM2';
sleepLabel{3} = 'NREM3';
sleepLabel{4} = 'REM';
sleepLabel{5} = 'Wake';
xvector = -n_sec/2:((1/data(1).fsNew)):n_sec/2;
rand_color(1,:) = [0 0.4470 0.7410];
rand_color(2,:) = [0.9290 0.6940 0.1250];
rand_color(3,:) = [0.4940 0.1840 0.5560];
rand_color(4,:) = [0.4660 0.6740 0.1880];
rand_color(5,:) = [0.3010 0.7450 0.9330];
rand_color(6,:) = [0.1 0.4470 0.7410];
rand_color(7,:) = [0.9290 0.6940 0.1250]/2;
rand_color(8,:) = [0.4940 0.1840 0.5560]/2;
rand_color(9,:) = [0.4660 0.6740 0.1880]/2;
rand_color(10,:) = [0.3010 0.7450 0.9330]/2;
colorcode = rand_color;

for i=1:length(data)
    [mc, emg, tv, fs, miniscope, sleep_scores] = minscope_extract_sig(data,i);
    sizeOfSnippet = n_sec*fs;
    TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
    idxTwitch = TwitchOutput.idx_start;
    twitchCounter = zeros(1,5);
    rect_emg = rectify(emg,fs);
    snippets_rect_emg = ExtractSnippetAroundEvent(tv(idxTwitch),rect_emg,tv,sizeOfSnippet);

    for it = 1:length(idxTwitch)
        if  contains(string(sleep_scores(idxTwitch(it))),"NREM1")
            twitchCounter(1) = twitchCounter(1) + 1;  
            nrem1_snippets(twitchCounter(1),:) = snippets_rect_emg(it,:);
        elseif  contains(string(sleep_scores(idxTwitch(it))),"NREM2")
            twitchCounter(2) = twitchCounter(2) + 1;
            nrem2_snippets(twitchCounter(2),:) = snippets_rect_emg(it,:);
        elseif contains(string(sleep_scores(idxTwitch(it))),"NREM3")
            twitchCounter(3) = twitchCounter(3) + 1;
            nrem3_snippets(twitchCounter(3),:) = snippets_rect_emg(it,:);
        elseif contains(string(sleep_scores(idxTwitch(it))),"REM")
            twitchCounter(4) = twitchCounter(4) + 1;
            rem_snippets(twitchCounter(4),:) = snippets_rect_emg(it,:);
        elseif contains(string(sleep_scores(idxTwitch(it))),"Wake")
            twitchCounter(5) = twitchCounter(5) + 1;
            wake_snippets(twitchCounter(5),:) = snippets_rect_emg(it,:);
        end
    end

    twitchFreq(i,1) = twitchCounter(1)/length(find(sleep_scores=="NREM1"));
    twitchFreq(i,2) = twitchCounter(2)/length(find(sleep_scores=="NREM2"));
    twitchFreq(i,3) = twitchCounter(3)/length(find(sleep_scores=="NREM3"));
    twitchFreq(i,4) = twitchCounter(4)/length(find(sleep_scores=="REM"));
    twitchFreq(i,5) = twitchCounter(5)/length(find(sleep_scores=="Wake"));
    
    if twitchCounter(1) > 0; mean_snippets(1,i,:) = mean(nrem1_snippets,'omitnan'); end
    if twitchCounter(2) > 0; mean_snippets(2,i,:) = mean(nrem2_snippets,'omitnan'); end
    if twitchCounter(3) > 0; mean_snippets(3,i,:) = mean(nrem3_snippets,'omitnan'); end
    if twitchCounter(4) > 0; mean_snippets(4,i,:) = mean(rem_snippets,'omitnan'); end
    if twitchCounter(5) > 0; mean_snippets(5,i,:) = mean(wake_snippets,'omitnan'); end
    
    input_signal_y = emg;
    input_signal_x = tv;
    if i==11
        in_plot = 1;
    else
        in_plot = 0;
    end
    [fft_psValue, f] = fft_ps(input_signal_y,input_signal_x,in_plot,fs);
    fnew = 0:0.1:500;
    X = f;
    V = fft_psValue;
    Xq = fnew;
    fft_psInterp = interp1(X,V,Xq); 
    all_fft_ps(i,:) = fft_psInterp;

end

% transform frequency into events per minute
twitchFreq = twitchFreq*fs*60;
%%
close all
cc = colorcode(1:5,:);
bar_iqr_sb(twitchFreq,cc,500);
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\TwitchFreq';

%% Make average per mouse
clc
mouseNrs = [data.mouseNr];
unique_mousenrs = unique(mouseNrs);
for i =1:length(unique_mousenrs)
    idxToAverage = find(mouseNrs==unique_mousenrs(i));
    if length(idxToAverage) > 1
        twitchFreqPerMouse(i,:) = mean(twitchFreq(idxToAverage,:),'omitnan');
        mean_snippet_per_mouse(:,i,:) = mean(mean_snippets(:,idxToAverage,:),2);
    else
        twitchFreqPerMouse(i,:) = twitchFreq(idxToAverage,:);
        mean_snippet_per_mouse(:,i,:) = mean_snippets(:,idxToAverage,:);

    end

    
end
%%
close all
cc = colorcode(1:5,:);
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Miniscope\TwitchFreq';
bar_iqr_sb(twitchFreqPerMouse,cc);
figName = 'Frequency_per_sleep_state';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

numToLoop = size(mean_snippet_per_mouse,1);
for i=1:numToLoop 
    figure(10)
    subplot(numToLoop,1,i)
    plotmeanandsem(squeeze(mean_snippet_per_mouse(i,:,:)),xvector,colorcode(i,:),sleepLabel{i})

    figure(11)
    plotmeanandsem(squeeze(mean_snippet_per_mouse(i,:,:)),xvector,colorcode(i,:),sleepLabel{i})
end

figure(10)
figName = 'Rect_emg_around_twitch_subplots';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(11)
figName = 'Rect_emg_around_twitch';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)
%%
input_signal_y = emg;
input_signal_x = tv;
in_plot = 1;
[fft_psValue, f] = fft_ps(input_signal_y,input_signal_x,in_plot,fs);

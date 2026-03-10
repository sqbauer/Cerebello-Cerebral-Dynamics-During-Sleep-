%% sleep_analysis - sleep scoring

close all
clearvars -except data

timeWindowToCheckSeconds = 4;
stepSize = 4;

for i=2%:length(data)
%     if length(data(i).sleep_score) == length(data(i).m1)
%         continue
%     end
    % set empty sleep score categorical
    sleep_score = categorical(ones(1,length(data(i).m1)));

    % set signals to check and used to score
    m1 = data(i).m1;
    emg = data(i).emg;
    fs = data(i).fs;
    tv = createtimevector(m1,fs);
    stim = data(i).stim;
    emg = rectify(emg,fs);
    norm_emg = normalize(emg);
    m1_filtered = filter_staf(normalize(m1),fs,9,16,5);

    [cwt_data, f_cwt] = spectrogram_cwt_sb(m1,fs,[0 30],0.1);



    figure(1)
    ax(1) = subplot(5,5,[1:4]);
    hold off
    plot(tv,normalize(m1))
    hold on
    plot(tv,m1_filtered)

    ax(2) = subplot(5,5,[6:9]);
    hold off
    plot(tv,norm_emg)
    hold on
    plot(tv,normalize(stim))
    norm_stim = normalize(stim);

    ax(3) = subplot(5,5,[11 12 13 14 16 17 18 19 21 22 23 24]);
    hold off
    imagesc(cwt_data,XData=tv,YData=f_cwt)
    hold on

    clim([0 .5e-4])
    linkaxes(ax,'x')

    %
    answer = [];
    promptPartToAdd =[];
    % part where you can click through the file to do sleep scoring
    for idx=(timeWindowToCheckSeconds*fs)/2+1:stepSize*fs:length(m1)-((timeWindowToCheckSeconds*fs)/2)-1
        % get index to plot
        idx_to_plot = idx-(timeWindowToCheckSeconds*fs)/2:idx+(timeWindowToCheckSeconds*fs)/2;

        % plot data from index
        figure(1)
        subplot(5,5,5)
        plot(m1(idx_to_plot))

        subplot(5,5,10);
        plot(norm_emg(idx_to_plot))
        ylim([ax(2).YLim])

        subplot(5,5,[15 20 25])
        hold off
        plot(f_cwt,zeros(1,length(f_cwt)));
        matrix = cwt_data(2:end,idx_to_plot)';
        plotmeanandstd(matrix,f_cwt(2:end),1,'b');

        ax(3) = subplot(5,5,[11 12 13 14 16 17 18 19 21 22 23 24]);
        hold on
        try
            delete(aa)
        catch
        end
        aa = plot(tv(idx_to_plot),ones(1,length(idx_to_plot)),'r','LineWidth',5);
        if isempty(answer) && isempty(promptPartToAdd)
            inputPrompt = [num2str(i),' - What is the sleep stage? NREM = 1; REM = 2; Wake = 3; Movement = 4;'];
            promptPartToAdd =[];
        else
            switch answer
                case 1
                    promptPartToAdd = 'NREM';
                case 2
                    promptPartToAdd = 'REM';
                case 3
                    promptPartToAdd = 'Wake';
                case 4
                    promptPartToAdd = 'Movement';
            end
            inputPrompt = [num2str(i),' - What is the sleep stage? NREM = 1; REM = 2; Wake = 3; Movement = 4; Same as previous: ',promptPartToAdd];
        end
        
        answer = input(inputPrompt);
        if isempty(promptPartToAdd)
            switch answer
                case 1
                    promptPartToAdd = 'NREM';
                case 2
                    promptPartToAdd = 'REM';
                case 3
                    promptPartToAdd = 'Wake';
                case 4
                    promptPartToAdd = 'Movement';
            end
        end

        if ~isempty(promptPartToAdd) && isempty(answer)
            switch promptPartToAdd
                case 'NREM'
                    answer = 1;
                case 'REM'
                    answer = 2;
                case 'Wake'
                    answer = 3;
                case 'Movement'
                    answer = 4;
            end
        end
        

        sleep_score(idx_to_plot) = (promptPartToAdd);
        pause(.01)
    end
    data(i).sleep_score = sleep_score;
end

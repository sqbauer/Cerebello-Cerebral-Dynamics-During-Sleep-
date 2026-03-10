% Create figure with spectrogram of m1, cb and sleep states
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Spectrograms';

for i=3%:length(data)

        fs = data(i).fs;
        % EMG
        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        emg = filter_staf(emg,fs,150,0,5);

        % EEG
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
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
            cb = cb-data(i).(data(i).ref);
        end
        
        % HIP
        hip = data(i).Hip;
        if ~isempty(data(i).ref)
            hip = hip-data(i).(data(i).ref);
%             hip = hip-data(i).Front;
        end

        tv = createtimevector(eeg,fs);

        sleep_scores = categorical(data(i).sleep_scores,{'REM','NREM3','NREM2','NREM1','Wake'});
        
        [cwt_data_1, f_cwt_1, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(eeg,fs,[0 30],0.1);
        

        [cwt_data_2, f_cwt_2, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(cb,fs,[0 30],0.1);
        

        [cwt_data_3, f_cwt_3, cwt_data_raw, f_cwt_raw]  = spectrogram_cwt_sb(hip,fs,[0 30],0.1);
        
        figure(1), ax(1) = subplot(9,1,1); plot(tv,emg)
        figure(1), ax(2) = subplot(9,1,[2 3]); plot(tv,sleep_scores,'LineWidth',3)
        figure(1), ax(3) = subplot(9,1,[4 5]); imagesc(cwt_data_1,xData=tv,yData=f_cwt_1)
        clim([0 50])
        figure(1), ax(4) = subplot(9,1,[6 7]); imagesc(cwt_data_2,xData=tv,yData=f_cwt_2)
        clim([0 50])
        figure(1), ax(5) = subplot(9,1,[8 9]); imagesc(cwt_data_3,xData=tv,yData=f_cwt_3)
        clim([0 100])
        linkaxes(ax,'x')

        if i == 3
            xlim([1450 1850])
        end
end

%% save figures
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Spectrograms';

figure(1)
figName = [num2str(i),'_Sleep_scores'];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(2)
figName = [num2str(i),'_Spectrogram_M1',];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)

figure(3)
figName = [num2str(i),'_Spectrogram_Cb'];
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath)
%%
figName = ['Sleep_scores_and_spectrograms_',num2str(i)];
figPath = fullfile(folderPath,figName);
MakeSuitableForPptAndSaveFigure(figPath)


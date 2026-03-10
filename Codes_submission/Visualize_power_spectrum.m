%% Create power spectrum from M1/hip/cer
clearvars -except data* keep*
tic
stepSize = 1;
for i=1%:length(data)
     fs = data(i).fs;
        windowSizeToCheck = 5*fs;
        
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
        
        downSampleFactor = 2;
        eeg = resample(eeg,1,downSampleFactor);
        cb = resample(cb,1,downSampleFactor);
        hip = resample(hip,1,downSampleFactor);
        fs = fs/downSampleFactor;

        tv = createtimevector(eeg,fs);
        [cwt_data_m1, f_cwt_m1]  = spectrogram_cwt_sb(eeg,fs,[0 250],stepSize);
        [cwt_data_cb, f_cwt_cb]  = spectrogram_cwt_sb(cb,fs,[0 250],stepSize);
        [cwt_data_hip, f_cwt_hip]  = spectrogram_cwt_sb(hip,fs,[0 250],stepSize);

toc

    sleep_scores = downsample(data(i).sleep_scores,2);
    idx_rem = find(sleep_scores == 'REM');
    idx_nrem1 = find(sleep_scores == 'NREM1');
    idx_nrem2 = find(sleep_scores == 'NREM2');
    idx_nrem3 = find(sleep_scores == 'NREM3');
    idx_wake = find(sleep_scores == 'Wake');

    cwt_pspectrum_m1_rem(i,:) = mean(cwt_data_m1(:,idx_rem),2);
    cwt_pspectrum_m1_nrem1(i,:) = mean(cwt_data_m1(:,idx_nrem1),2);
    cwt_pspectrum_m1_nrem2(i,:) = mean(cwt_data_m1(:,idx_nrem2),2);
    cwt_pspectrum_m1_nrem3(i,:) = mean(cwt_data_m1(:,idx_nrem3),2);
    cwt_pspectrum_m1_wake(i,:) = mean(cwt_data_m1(:,idx_wake),2);

    cwt_pspectrum_cb_rem(i,:) = mean(cwt_data_cb(:,idx_rem),2);
    cwt_pspectrum_cb_nrem1(i,:) = mean(cwt_data_cb(:,idx_nrem1),2);
    cwt_pspectrum_cb_nrem2(i,:) = mean(cwt_data_cb(:,idx_nrem2),2);
    cwt_pspectrum_cb_nrem3(i,:) = mean(cwt_data_cb(:,idx_nrem3),2);
    cwt_pspectrum_cb_wake(i,:) = mean(cwt_data_cb(:,idx_wake),2);

    cwt_pspectrum_hip_rem(i,:) = mean(cwt_data_hip(:,idx_rem),2);
    cwt_pspectrum_hip_nrem1(i,:) = mean(cwt_data_hip(:,idx_nrem1),2);
    cwt_pspectrum_hip_nrem2(i,:) = mean(cwt_data_hip(:,idx_nrem2),2);
    cwt_pspectrum_hip_nrem3(i,:) = mean(cwt_data_hip(:,idx_nrem3),2);
    cwt_pspectrum_hip_wake(i,:) = mean(cwt_data_hip(:,idx_wake),2);

    
end



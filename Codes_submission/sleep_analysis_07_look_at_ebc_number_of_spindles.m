%% check for spindle activity through the hours
clc
clearvars -except data*

data_all = data;
MouseNrs = unique([data.Mouse]);
matrix_of_interest = nan(length(MouseNrs),max(unique([data.session])));
matrix_of_interest2 = matrix_of_interest;
matrix_of_interest3 = matrix_of_interest;
matrix_of_interest4 = matrix_of_interest;
matrix_of_interest5 = matrix_of_interest;
matrix_of_interest6 = matrix_of_interest;

minPeakDistance = 0.1;
n_std = 5;
counter = 0;
for i=MouseNrs
    idx_mouse = find([data.Mouse]==i);
    data_temp = data_all(idx_mouse);
    SessionNrs = unique([data_temp.session]);

    for ii=SessionNrs
        idx_session = find([data_temp.session]==ii);
        data_session = data_temp(idx_session);
%         hourly_progress = nan(1,(max([data_session.hour])));
        counter = counter + 1;
        for j=1:length(data_session)
            
            sleep_scores = data_session(j).sleep_scores;
            sleep_scores(sleep_scores=='NREM1') = 'NREM';
            sleep_scores(sleep_scores=='NREM2') = 'NREM';
            sleep_scores(sleep_scores=='NREM3') = 'NREM';

            amount_of_rem = sum(sleep_scores=='REM')/length(sleep_scores);
            amount_of_nrem = sum(sleep_scores=='NREM')/length(sleep_scores);
            amount_of_wake = sum(sleep_scores=='Wake')/length(sleep_scores);
            amount_of_good_recording = sum(sleep_scores=='REM')+sum(sleep_scores=='NREM')+sum(sleep_scores=='Wake');

            if amount_of_rem == 0 && amount_of_nrem == 0
                continue
            end


            if length(data_session(j).M1) == length(data_session(j).Front)
                [RR, pp] = corrcoef(data_session(j).M1,data_session(j).Front);
                RR_all = RR(1,2);
                RRMF = RR(1,2);
                PPMF = pp(1,2);

            else
                RR_all = nan;
                RRMF = nan;
                PPMF = nan;
            end
            [RR2, pp2] = corrcoef(data_session(j).M1,data_session(j).Parietal);
            RRMP = RR2(1,2);
            PPMP = pp2(1,2);

            %     [RR3, pp3] = corrcoef(data_session(j).M1,data_session(j).Skin);
            %     RRME(i) = RR3(1,2);
            %     PPME(i) = pp3(1,2);

            eeg = data_session(j).M1;
            cb = data_session(j).cb1;
            %     if ~isempty(data_session(j).ref)
            %         cb = cb-data_session(j).Skin;
            %     end

            if isempty(data_session(j).ref)

            elseif RRMF > 0.5
                eeg = eeg-data_session(j).(data_session(j).ref);
                cb = cb-data_session(j).(data_session(j).ref);

            elseif RRMP >.5
                eeg = eeg-data_session(j).Parietal;
                cb = cb-data_session(j).Parietal;
                %     elseif RRME(i) >.1
                %         eeg = eeg-data_session(j).Skin;
            else
                disp(num2str(i))
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                disp('No good reference found, skip this one')
                skip(i) = 1;
%                 continue
            end
            try
                emg = data_session(j).emg-data_session(j).(data_session(j).ref_emg);
            catch
                emg = data_session(j).emg;
            end

            emg = makeEMGSignalClean(emg,sleep_scores);
            fs = data_session(j).fs;
            TwitchOutput = ExtractTwitchesFromEMG(emg,fs,minPeakDistance,n_std);

            fs = data_session(j).fs;
            eeg = makeSleepSignalClean(eeg,sleep_scores);
            cb = makeSleepSignalClean(cb,sleep_scores);
            %     amount_of_good_recording(i) = sum(~isnan(cb));

            SpindleOutput = ExtractSpindleEvents(eeg,fs);
            SpindleCbOutput = ExtractSpindleEvents(cb,fs);

            sleep_stage_twitches = sleep_scores(TwitchOutput.idx_start);
            sleep_stage_spindles = sleep_scores(SpindleOutput.idx_start);
            sleep_stage_spindlescb = sleep_scores(SpindleCbOutput.idx_start);

            %     figure(i+100)
            %     pie(sleep_stage_spindles{i})

            tv = createtimevector(eeg,fs);
            Twitch_start_times = tv(TwitchOutput.idx_start);
            Spindle_start_times = tv(SpindleOutput.idx_start);
            SpindleCb_start_times = tv(SpindleCbOutput.idx_start);

            % only keep events during sleep
            idx_to_del = [find(sleep_stage_twitches=='Wake'),find(sleep_stage_twitches=='No score'),find(sleep_stage_twitches=='Unknown'),find(sleep_stage_twitches=='Undefined'),find(sleep_stage_twitches=='Movement')];
            %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
%             idx_to_del = find(sleep_stage_twitches{i} == 'Wake')
            disp(num2str(length(idx_to_del)))
            Twitch_start_times(idx_to_del) = [];

            %     idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
            %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
            idx_to_del = find(sleep_stage_spindles == 'Wake');
            disp(num2str(length(idx_to_del)))
            Spindle_start_times(idx_to_del) = [];

            %     idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
            idx_to_del = find(sleep_stage_spindlescb == 'Wake');
            disp(num2str(length(idx_to_del)))
            SpindleCb_start_times(idx_to_del) = [];

            %     amount_of_spindles(i) = (length(SpindleOutput.idx_start)*fs*60)/length(eeg);
            %     amount_of_cbspindles(i) = (length(SpindleCbOutput.idx_start)*fs*60)/length(eeg);
            %     amount_of_twitches(i) = (length(TwitchOutput.idx_start)*fs*60)/length(eeg);

            amount_of_spindles = (length(Spindle_start_times));
            amount_of_cbspindles = (length(SpindleCb_start_times));
            amount_of_twitches = (length(Twitch_start_times));

            try
                duration_of_spindles = sum(SpindleOutput.logical_vector_spindle)/length(SpindleOutput.idx_start);
                duration_of_cbspindles = sum(SpindleCbOutput.logical_vector_spindle)/length(SpindleCbOutput.idx_start);

                mean_spindle_freq = mean(SpindleOutput.fftStrongestFreq);
                mean_cbspindle_freq = mean(SpindleCbOutput.fftStrongestFreq);

                fraction_low_freq_spindle = length(find(SpindleOutput.fftStrongestFreq<12))/length(SpindleOutput.idx_start);
                fraction_low_freq_cbspindle = length(find(SpindleCbOutput.fftStrongestFreq<12))/length(SpindleCbOutput.idx_start);
            catch
            end


            data_session(j).amount_of_nrem_spindles = amount_of_spindles;
            data_session(j).amount_of_cbspindles = amount_of_cbspindles;
            data_session(j).amount_of_twitches = amount_of_twitches;

            [SpindleOutput,SpindleCbOutput] = CompareTwoOutputs(SpindleOutput,'ctxM_spindle',SpindleCbOutput,'cb_spindle',4*fs);
            try
                amount_of_spindles_with_cb_spindle = (length(SpindleOutput.OutputWithcb_spindle.idx_start)*fs*60);
            catch
                amount_of_spindles_with_cb_spindle = 0;
            end

            [SpindleOutput,TwitchOutput] = CompareTwoOutputs(SpindleOutput,'ctxM_spindle',TwitchOutput,'twitch',4*fs);
            try
                amount_of_spindles_with_twitches = (length(SpindleOutput.OutputWithtwitch.idx_start)*fs*60);
            catch
                amount_of_spindles_with_twitches = 0;
            end

            % 
            % 
            %
            spindle_power = sum(filter_eeg_staf(fillmissing(eeg,'linear'),fs,9,16,4));
%             amount_spindles_in_session(j) = amount_of_spindles;
            amount_spindles_in_session(j) = spindle_power;
            length_of_recording(j) = (amount_of_wake+amount_of_rem+amount_of_nrem) * length(sleep_scores);
            hourly_progress_spindles(counter,data_session(j).hour) = amount_of_spindles/length(sleep_scores);

            
            cbspindle_power = sum(filter_eeg_staf(fillmissing(cb,'linear'),fs,9,16,4));
%             amount_cbspindles_in_session(j) = amount_of_cbspindles;
            amount_cbspindles_in_session(j) = cbspindle_power;
            hourly_progress_cbspindles(counter,data_session(j).hour) = amount_of_cbspindles/length(sleep_scores);
            %
            %
            %

            
        end
        
        matrix_of_interest(i,ii) = (sum(amount_spindles_in_session)*data_session(j).fs*60)/sum(length_of_recording);
        matrix_of_interest2(i,ii) = (sum(amount_cbspindles_in_session)*data_session(j).fs*60)/sum(length_of_recording);
        matrix_of_interest3(i,ii) = data_session(j).CR_perc;
        matrix_of_interest4(i,ii) = data_session(j).CR_perc_inc;
        matrix_of_interest5(i,ii) = data_session(j).CR_ampl;
        matrix_of_interest6(i,ii) = data_session(j).CR_ampl_inc;
        
        
        clear amount_spindles_in_session length_of_recording

        figure(100)
        subplot(2,3,ii)
        plot(hourly_progress_spindles(counter,:))
        hold on
        
        session_for_progress(counter) = ii;
    end

end
hourly_progress_spindles(hourly_progress_spindles==0) = nan;
hourly_progress_cbspindles(hourly_progress_cbspindles==0) = nan;

figure,boxplot_sb(matrix_of_interest')
figure,boxplot_sb(matrix_of_interest2')
figure,boxplot_sb(matrix_of_interest3')
figure,boxplot_sb(matrix_of_interest4')
figure,boxplot_sb(matrix_of_interest5')
figure,boxplot_sb(matrix_of_interest6')

hourly_progress_spindles = hourly_progress_spindles(:,1:5);
hourly_progress_cbspindles = hourly_progress_cbspindles(:,1:5);

figure, boxplot_sb(hourly_progress_spindles')
figure, boxplot_sb(hourly_progress_cbspindles')

for ii = SessionNrs
    idx_to_use = find(session_for_progress==ii);
    figure(100)
    subplot(1,5,ii)
    plotmeanandsem(hourly_progress_spindles(idx_to_use,:))

    figure(101)
    subplot(1,5,ii)
    plotmeanandsem(hourly_progress_cbspindles(idx_to_use,:))
end

data = data_all;
clear data_all
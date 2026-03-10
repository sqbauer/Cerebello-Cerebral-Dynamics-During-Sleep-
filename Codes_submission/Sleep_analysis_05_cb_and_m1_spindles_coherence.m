clearvars -except data*
tic

try
    data_all;
catch
    data_all = data;
end

% set up fixed varables
clc
close all
MinPeakDistance = .1;
twitch_n_std = 5;
n_sec = 20;
xvector = -n_sec:(2*n_sec)/2000:n_sec;
sleep_stages{1} = "NREM1";
sleep_stages{2} = "NREM2";
sleep_stages{3} = "NREM3";
sleep_stages{4} = "REM";
sleep_stages{5} = "Wake";
Mouse_nrs = unique([data_all.Mouse]);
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
psth_size = 501;
mouse_counter = 0;
twitch_color = [0.224040030824219,0.667832727013717,0.844392156527205];
spindle_color = [0.120611613297162,0.589507484695059,0.226187679752676];
maxLagValue = 500;
NFFT = 32;

for imouse = Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct maxLagValue lags NFFT all_mean_dircoh_M1_cb all_mean_dircoh_cb_M1

    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1%:length(data)
        mouse_counter = mouse_counter +1;
        fs = data(i).fs;
        windowSizeToCheck = 5*fs;
    
        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        emg = filter_staf(emg,fs,150,0,5);

        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
%             eeg = filter_staf(eeg,fs,0.5,30,5);
        end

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
            cb = cb-data(i).(data(i).ref_cb);
        end

        hip = data(i).Hip;
        if ~isempty(data(i).ref)
            hip = hip-data(i).(data(i).ref);
        end
        
%         [wcoh_data,f_cwt,coi,wtx,wty,wcoh_data_raw,wcs] = wcoherence_staf(eeg,cb,fs,[0.5 50],0.1);
%         idx_spindle_freq = 1:length(f_cwt);
%         idx_spindle_freq(f_cwt>16)=[];
%         idx_spindle_freq(f_cwt<9)=[];
%         mean_spindle_coherence = mean(wcoh_data(idx_spindle_freq,:));
        
        eegClean = makeSleepSignalClean(eeg,data(i).sleep_scores);
        emgClean = makeEMGSignalClean(emg,data(i).sleep_scores);
        cbClean = makeSleepSignalClean(cb,data(i).sleep_scores);
        emgClean(1:10*fs) = nan;
        eegClean(1:10*fs) = nan;
        cbClean(1:10*fs) = nan;
        fsClean = fs;

        % time vector
        tv = createtimevector(eeg,fs);

        % extract spindles and twitches
        SpindleOutput = ExtractSpindleEvents(eegClean,fs);
           
        SpindleCbOutput = ExtractSpindleEvents(cbClean,fs);
        %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emgClean,fs,MinPeakDistance,twitch_n_std);
        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;

        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        SpindleCb_start_times = tv(SpindleCbOutput.idx_start)';
        
        counter = 0;
        counter2 = 0;
        for ii=1:length(Spindle_start_times)
            Spindle_start_times_temp = Spindle_start_times(ii);
            Twitches_temp = Twitch_start_times;
            Twitches_temp(Twitches_temp<Spindle_start_times_temp-2) = [];
            Twitches_temp(Twitches_temp>Spindle_start_times_temp+2) = [];

            SpindlesCb_temp = SpindleCb_start_times;
            SpindlesCb_temp(SpindlesCb_temp<Spindle_start_times_temp-3) = [];
            SpindlesCb_temp(SpindlesCb_temp>Spindle_start_times_temp+3) = [];

            if length(Twitches_temp) > 1 %&& length(SpindlesCb_temp) > 1
                counter = counter +1;
                Twitch_related_spindle_start_times(counter) = Spindle_start_times_temp; 
            else
                counter2 = counter2 +1;
                Non_twitch_related_spindle_start_times(counter2) = Spindle_start_times_temp;
            end
        end

        % resample to 200 Hz for the directed coherence
        downSampleFactor = 5;
        eeg = resample(eeg,1,downSampleFactor);
        emg = resample(emg,1,downSampleFactor);
        cb = resample(cb,1,downSampleFactor);
        fs = fs/downSampleFactor;
        % time vector
        tv = createtimevector(eeg,fs);

        [wcoh_data,f_cwt,~,~,~,~,~] = wcoherence_staf(eeg,cb,fs,[0.5 50],0.1);
        idx_spindle_freq = 1:length(f_cwt);
        idx_spindle_freq(f_cwt>16)=[];
        idx_spindle_freq(f_cwt<9)=[];
        mean_spindle_coherence = mean(wcoh_data(idx_spindle_freq,:));

        snippet_mean_spindle_coherence = ExtractSnippetAroundEvent(Spindle_start_times,mean_spindle_coherence,tv,2*fs);
        mean_block_snippet_mean_spindle_coherence(i,:) = mean(snippet_mean_spindle_coherence,'omitnan');

        snippet_mean_twitch_related_spindle_coherence = ExtractSnippetAroundEvent(Twitch_related_spindle_start_times,mean_spindle_coherence,tv,2*fs);
        if counter > 1
        mean_block_snippet_mean_twitch_related_spindle_coherence(i,:) = mean(snippet_mean_twitch_related_spindle_coherence,'omitnan');
        end

        snippet_mean_non_twitch_related_spindle_coherence = ExtractSnippetAroundEvent(Non_twitch_related_spindle_start_times,mean_spindle_coherence,tv,2*fs);
        mean_block_snippet_mean_non_twitch_related_spindle_coherence(i,:) = mean(snippet_mean_non_twitch_related_spindle_coherence,'omitnan');


        %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Twitch_start_times = tv(SpindleOutput2.idx_start)';
        %     data(i).Twitch_start_times = Twitch_start_times;
        %     data(i).Spindle_start_times = Spindle_start_times;

        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);
        sleep_stage_spindlescb{i} = data(i).sleep_scores(SpindleCbOutput.idx_start);
        idx_spindle{i} = SpindleOutput.idx_event;
        idx_spindlecb{i} = SpindleCbOutput.idx_event;

        % save emg snippet of twitch per sleep stage
        snippets_nrem = [];
        snippets_nrem1 = [];
        snippets_nrem2 = [];
        snippets_nrem3 = [];
        duration_twitch_nrem = [];
        duration_twitch_nrem1 = [];
        duration_twitch_nrem2 = [];
        duration_twitch_nrem3 = [];
        rect_emg = rectify(emg,fs);

        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        %         idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];
        idx_spindle{i}(idx_to_del) = [];

        idx_to_del = [find(sleep_stage_spindlescb{i}=='Wake'),find(sleep_stage_spindlescb{i}=='No score'),find(sleep_stage_spindlescb{i}=='Unknown'),find(sleep_stage_spindlescb{i}=='Undefined'),find(sleep_stage_spindlescb{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        SpindleCb_start_times(idx_to_del) = [];
    	idx_spindlecb{i}(idx_to_del) = [];
        
        % store amount of twitches
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);

        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);
        if length(SpindleCb_start_times) > 10 && length(Spindle_start_times) > 10 && length(Twitch_start_times) > 10 
%             [psth_line_spindle_m1_cb(i,:), xvector] = PETH_plot(Twitch_start_times,SpindleCb_start_times,n_sec,0,1);
%             [psth_line_spindle_m1_cb(i,:), xvector] = PETH_plot(Spindle_start_times,SpindleCb_start_times,n_sec,0,1);
            [psth_line_spindle_m1_cb(i,:), xvector] = PETH_plot(Twitch_start_times,Spindle_start_times,n_sec,0,1);
            numSeconds = 10;

                   snippet_M1_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,eeg,tv,numSeconds*fs);
                   snippet_cb_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,cb,tv,numSeconds*fs);
%             snippet_M1_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,filter_staf(eeg,fs,9,16,5),tv,numSeconds*fs);
%             snippet_cb_around_cb_spindle = ExtractSnippetAroundEvent(SpindleCb_start_times,filter_staf(cb,fs,9,16,5),tv,numSeconds*fs);

            clear cc lagMaxC
%             for ii=1:length(SpindleCb_start_times)
% %                 M1_temp = snippet_M1_around_cb_spindle(ii,:);
% %                 cb_temp = snippet_cb_around_cb_spindle(ii,:);
%         	    idx = round(idx_spindlecb{i}{ii}/downSampleFactor);
%                 M1_temp = eeg(idx);
%                 cb_temp = cb(idx);
% %                 [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, NFFT,fs);
% %                 dircoh_M1_cb_cb_spindle(ii,:) = I12;
% %                 dircoh_cb_M1_cb_spindle(ii,:) = I21;
% 
%                 [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
%                 [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
% %                 figure(1000)
% %                 plot(lags,cc(ii,:))
% %                 hold on
%             end
%             plotmeanandstd(cc,lags,1)
%             mean_cc_block_cb_spindle(i,:) = mean(abs(cc),'omitnan');
%             mean_block_lagMaxC_cb_spindle(i) = mean(lagMaxC);
% 
% %                    snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(eeg,fs,9,16,5),tv,numSeconds*fs);
% %                    snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(cb,fs,9,16,5),tv,numSeconds*fs);
%             snippet_M1_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(eeg,fs,9,16,5),tv,numSeconds*fs);
%             snippet_cb_around_M1_spindle = ExtractSnippetAroundEvent(Spindle_start_times,filter_staf(cb,fs,9,16,5),tv,numSeconds*fs);
%             
            clear cc lagMaxC
%             for ii=1:length(Spindle_start_times)
% %                 M1_temp = snippet_M1_around_M1_spindle(ii,:);
% %                 cb_temp = snippet_cb_around_M1_spindle(ii,:);
%         	    idx = round(idx_spindle{i}{ii}/downSampleFactor);
%                 M1_temp = eeg(idx);
%                 cb_temp = cb(idx);
%                 
% %                 [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(M1_temp, cb_temp, NFFT,fs);
% %                 dircoh_M1_cb_M1_spindle(ii,:) = I12;
% %                 dircoh_cb_M1_M1_spindle(ii,:) = I21;
% 
% %                 [matrix_M1_cb,matrix_cb_M1, freqvec, tv_new] = sliding_dircoh(M1_temp,cb_temp,NFFT,fs,fs,fs/10,tv);
% %                 all_matrix_M1_cb{ii} = matrix_M1_cb;
% %                 all_matrix_cb_M1{ii} = matrix_cb_M1;
%                 
%                 [cc(ii,:), lags] = xcorr(M1_temp,cb_temp,maxLagValue,'normalized');
%                 [maxC,lagMaxC(ii)] = max(abs(cc(ii,:)));
% %                 figure(1001)
% %                 plot(lags,cc(ii,:))   
% %                 hold on
%             end
%             plotmeanandstd(cc,lags,1)
%             mean_cc_block_M1_spindle(i,:) = mean(abs(cc),'omitnan');
%             mean_block_lagMaxC_M1_spindle(i) = mean(lagMaxC,'omitnan');
%             mean_dircoh_M1_cb_M1_spindle(i,:) = mean(dircoh_M1_cb_M1_spindle,'omitnan');
%             mean_dircoh_cb_M1_M1_spindle(i,:) = mean(dircoh_cb_M1_M1_spindle,'omitnan');
%             mean_dircoh_M1_cb_cb_spindle(i,:) = mean(dircoh_M1_cb_cb_spindle,'omitnan');
%             mean_dircoh_cb_M1_cb_spindle(i,:) = mean(dircoh_cb_M1_cb_spindle,'omitnan');
%             mean_block_matrix_cb_M1{i} = GetMeanFromSnippetCell(all_matrix_cb_M1);
%             mean_block_matrix_M1_cb{i} = GetMeanFromSnippetCell(all_matrix_M1_cb);
%             cbClean = fillmissing(cbClean,'constant',0);
%             eegClean = fillmissing(eegClean,'constant',0);
%             resampleFactorClean = 5;
%             cbClean = resample(cbClean,1,resampleFactorClean);
%             eegClean = resample(eegClean,1,resampleFactorClean);
%             fsClean = fsClean/resampleFactorClean;
            
%             [I12,I21,coh,ph12,ph21,phcoh,freqvec2] = dircoh(eegClean, cbClean, 256,fsClean);
%             dircoh_M1_cb(i,:) = I12;
%             dircoh_cb_M1(i,:) = I21;

%             figure(100+imouse)
%             subplot(2,1,1)
%             plot(mean(snippet_M1_around_cb_spindle,'omitnan'))
% 
%             subplot(2,1,2)
%             plot(mean(snippet_cb_around_M1_spindle,'omitnan'))
% 
%             figure(imouse)
%             plot(xvector,psth_line_spindle_m1_cb(i,:),"k")
%             hold on

        else
            psth_line_spindle_m1_cb(i,:) = nan(1,1001);
            mean_cc_block_cb_spindle(i,:) = nan(1,1001);
            mean_block_lagMaxC_cb_spindle(i) = nan;
            mean_cc_block_M1_spindle(i,:) = nan(1,1001);
            mean_block_lagMaxC_M1_spindle(i) = nan;

%             mean_dircoh_M1_cb_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
%             mean_dircoh_cb_M1_M1_spindle(i,:) = nan(1,(NFFT/2)+1);
%             mean_dircoh_M1_cb_cb_spindle(i,:) = nan(1,(NFFT/2)+1);
%             mean_dircoh_cb_M1_cb_spindle(i,:) = nan(1,(NFFT/2)+1);
            dircoh_M1_cb(i,:) = nan(1,129);
            dircoh_cb_M1(i,:) = nan(1,129);
            
            
%             mean_block_matrix_cb_M1{i} = nan((NFFT/2+1),96);
%             mean_block_matrix_M1_cb{i} = nan((NFFT/2+1),96);
        end

    end
%     mean_psth_line_spindle_m1_cb(imouse,:) = mean(psth_line_spindle_m1_cb,'omitnan');
%     mean_cc_mouse_M1_spindle(imouse,:) = mean(mean_cc_block_M1_spindle,'omitnan');
%     mean_cc_mouse_cb_spindle(imouse,:) = mean(mean_cc_block_cb_spindle,'omitnan');
%     mean_mouse_lagMaxC_M1_spindle(imouse) = mean(mean_block_lagMaxC_M1_spindle,'omitnan');
%     mean_mouse_lagMaxC_cb_spindle(imouse) = mean(mean_block_lagMaxC_cb_spindle,'omitnan');
% %     mean_mouse_mean_dircoh_M1_cb_M1_spindle(imouse,:) = mean(mean_dircoh_M1_cb_M1_spindle,'omitnan');
% %     mean_mouse_mean_dircoh_cb_M1_M1_spindle(imouse,:) = mean(mean_dircoh_cb_M1_M1_spindle,'omitnan');
% %     mean_mouse_mean_dircoh_M1_cb_cb_spindle(imouse,:) = mean(mean_dircoh_M1_cb_cb_spindle,'omitnan');
% %     mean_mouse_mean_dircoh_cb_M1_cb_spindle(imouse,:) = mean(mean_dircoh_cb_M1_cb_spindle,'omitnan');
% %     mean_mouse_matrix_cb_M1{imouse} = GetMeanFromSnippetCell(mean_block_matrix_cb_M1);
% %     mean_mouse_matrix_M1_cb{imouse} = GetMeanFromSnippetCell(mean_block_matrix_M1_cb);
%     all_mean_dircoh_M1_cb(imouse,:) = mean(dircoh_M1_cb,"omitnan");
%     all_mean_dircoh_cb_M1(imouse,:) = mean(dircoh_cb_M1,"omitnan");
    mean_mouse_snippet_mean_spindle_coherence(imouse,:) = mean(mean_block_snippet_mean_spindle_coherence,'omitnan');
%     mean_mouse_snippet_mean_twitch_related_spindle_coherence(imouse,:) = mean(mean_block_snippet_mean_twitch_related_spindle_coherence,'omitnan');
%     mean_mouse_snippet_mean_non_twitch_related_spindle_coherence(imouse,:) = mean(mean_block_snippet_mean_non_twitch_related_spindle_coherence,'omitnan');
%     xvector_all(imouse,:) = xvector;
%     figure(imouse)
%     plotmeanandstd(psth_line_spindle_m1_cb,xvector,1);
% 
%     figure(max(Mouse_nrs)+1)
%     plot(xvector,mean_psth_line_spindle_m1_cb(imouse,:),'Color',[.5 .5 .5])
%     hold on
% 
%     figure(max(Mouse_nrs)+2)
%     subplot(2,1,1)
%     plotmeanandstd(mean_cc_block_M1_spindle,lags,1,[.5 .5 .5]);
% 
%     subplot(2,1,2)
%     plotmeanandstd(mean_cc_block_cb_spindle,lags,1,[.5 .5 .5]);
% 
%     if amount_of_spindles(i) >0 && amount_of_twitches(i) > 0
%         figure(100)
%         scatter(amount_of_twitches,amount_of_spindles)
%         hold on
%     end

%     figure(12123)
%     subplot(4,4,imouse)
%     plotmeanandstd(dircoh_M1_cb,freqvec2,1,'b','M1 --> Cb');
%     plotmeanandstd(dircoh_cb_M1,freqvec2,1,'r','Cb --> M1');    
% %     plotmeanandstd(mean_dircoh_M1_cb_M1_spindle,freqvec,1,'b','M1 --> Cb');
% %     plotmeanandstd(mean_dircoh_cb_M1_M1_spindle,freqvec,1,'r','Cb --> M1');

    clear mean_block_lagMaxC_M1_spindle mean_block_lagMaxC_cb_spindle ...
        mean_cc_block_cb_spindle mean_cc_block_M1_spindle mean_dircoh_* ...
        dircoh_M1_cb mean_block_snippet_mean_spindle_coherence ...
        mean_block_snippet_mean_twitch_related_spindle_coherence ...
        mean_block_snippet_mean_non_twitch_related_spindle_coherence
end
data = data_all;
clear data_all;

%
% figure(imouse+1)
% plotmeanandsem(mean_psth_line_spindle_m1_cb,xvector,rand_color(2,:));
% 
% figure(imouse+2)
% subplot(2,1,1)
% plotmedianandsem(mean_cc_mouse_M1_spindle,lags);
% 
% subplot(2,1,2)
% plotmedianandsem(mean_cc_mouse_cb_spindle,lags);

% figure(imouse+3)
% plotmeanandsem(mean_mouse_mean_dircoh_M1_cb_M1_spindle,freqvec,'b','M1 --> Cb');
% plotmeanandsem(mean_mouse_mean_dircoh_cb_M1_M1_spindle,freqvec,'r','Cb --> M1');
% 
% figure(imouse+4)
% hold off
% plotmeanandsem(all_mean_dircoh_M1_cb,freqvec2,'b','M1 --> Cb');
% plotmeanandsem(all_mean_dircoh_cb_M1,freqvec2,'r','Cb --> M1');
% xlim([0 50])
% plot(freqvec2,all_mean_dircoh_cb_M1,'Color',[.3 .3 .3])
% plot(freqvec2,all_mean_dircoh_M1_cb,'Color',[.7 .7 .7])
toc
%%
xvector = -1:1/fs:1;
figure
% plotmeanandsem(mean_mouse_snippet_mean_spindle_coherence,xvector,rand_color(1,:))

% figure
plotmeanandsem(mean_mouse_snippet_mean_twitch_related_spindle_coherence,xvector,rand_color(5,:))

% figure
plotmeanandsem(mean_mouse_snippet_mean_non_twitch_related_spindle_coherence,xvector,rand_color(7,:))
filePath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Coherence_cb_m1\Mean_and_sem_of_all_coherence_around_spindle';
% MakeSuitableForIllustratorAndSaveFigure(filePath);
%%
figure(22)
imagesc(wcoh_data,XData=tv,YData=f_cwt)
ii=1;
%%
ii = ii+1;
halfWindowSize = 1;
xlim_min = Spindle_start_times(ii)-halfWindowSize;
xlim_max = Spindle_start_times(ii)+halfWindowSize;
figure(22)
xlim([xlim_min xlim_max])
idx_start = round((Spindle_start_times(ii)-halfWindowSize)*fs);
idx_end = round((Spindle_start_times(ii)+halfWindowSize)*fs);
idx = idx_start:idx_end;


% xline(Spindle_start_times(ii))

figure(23)
hold off
ax(3) = subplot(3,1,1);
plot(tv(idx),mean(wcoh_data(idx_spindle_freq,idx)))
            
ax(1) = subplot(3,1,2);
plot(tv(idx),eeg(idx))

ax(2) = subplot(3,1,3);
hold off
plot(tv(idx),cb(idx))
linkaxes(ax,'x')

xlim([xlim_min xlim_max])

%%
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\Coherence_cb_m1';
figure(22)
filePath = fullfile(folderPath,'Imagesc_with_spectrogram');
MakeSuitableForIllustratorAndSaveFigure(filePath);

figure(23)
filePath = fullfile(folderPath,'Raw_eeg_and_cb_trace');
MakeSuitableForIllustratorAndSaveFigure(filePath);


%% plot psth for single mouse
figure
plotmeanandstd(psth_line_spindle_m1_cb,xvector,1,rand_color(2,:));

for i=1:size(psth_line_spindle_m1_cb,1)
    plot(xvector,psth_line_spindle_m1_cb(i,:),'k')
end
ylim([0 1])
%% Save figures
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_m1_spindles_around_twitches';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_cb_spindles_around_m1_spindles';
% folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures\PSTH_cb_spindles_around_twitches';

% for i=Mouse_nrs
%     figure(i)
%     figPath = fullfile(folderPath,['Mouse_nr_',num2str(i)]);
%     MakeSuitableForIllustratorAndSaveFigure(figPath) 
% end

figure(i+1)
figPath = fullfile(folderPath,'PSTH_plot_mean_of_all_with_sem');
MakeSuitableForIllustratorAndSaveFigure(figPath) 

%% general figures
folderPath = '\\Freenasc\WhiskerStore\Users\staf\Posters\Gordon 2023\Figures';

figure(i+2)
figPath = fullfile(folderPath,'Mean_cross_correlation_around_M1_and_cb_spindle');
MakeSuitableForIllustratorAndSaveFigure(figPath) 

figure(i+3)
figPath = fullfile(folderPath,'Directed_coherence_between_M1_and_cb_over_signal_around_spindles');
MakeSuitableForIllustratorAndSaveFigure(figPath) 

figure(i+4)
legend off
figPath = fullfile(folderPath,'Directed_coherence_between_M1_and_cb_over_complete_signal');
MakeSuitableForIllustratorAndSaveFigure(figPath) 



%% Test directionality xcorr

n = 0:15;
x = 0.84.^n;
y = circshift(x,5);
[c,lags] = xcorr(x,y);
figure
subplot(2,1,1)
plot(x,'DisplayName','x')
hold on
plot(y,'DisplayName','y')

subplot(2,1,2)
stem(lags,c)

%% FUNCTIONS

function makebarplot(matrix,sleep_stages,color_matrix)
% matrix(matrix == 0)= nan;
hold off
NEG = median(matrix,'omitnan')-prctile(matrix,25);
POS = prctile(matrix,75)-median(matrix,'omitnan');
for ib = 1:length(sleep_stages)
    h = bar(sleep_stages(ib),median(matrix(:,ib),'omitnan'));
    set(h,"FaceColor",color_matrix(ib,:))
    hold on
    errorbar(ib,median(matrix(:,ib),'omitnan'),NEG(ib),POS(ib),'k.');
end
end




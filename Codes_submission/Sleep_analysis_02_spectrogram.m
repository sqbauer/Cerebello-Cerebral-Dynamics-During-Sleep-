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
flimstepsize = 0.1;
FLIM = [1 50];
for imouse = 1%Mouse_nrs%Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct FLIM flimstepsize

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
            emg = filter_staf(emg,fs,150,0,5);
        end
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
            eeg = filter_staf(eeg,fs,0.5,30,5);
        end

        if length(data(i).cb2) < 10
            cb = data(i).cb1;
        else
            cb = data(i).cb2;
        end

        if ~ismissing(data(i).ref_cb) && ~isempty(data(i).ref_cb)
            cb = cb-data(i).(data(i).ref_cb);
        end

%         eeg = makeSignalClean(eeg,data(i).sleep_scores);
%         emg = makeSignalClean(eeg,data(i).sleep_scores);
%         cb = makeSignalClean(cb,data(i).sleep_scores);

%         emg(1:10*fs) = nan;
%         eeg(1:10*fs) = nan;
%         cb(1:10*fs) = nan;

        %     tv = data(i).tv;
        tv = createtimevector(eeg,fs);

        SpindleOutput = ExtractSpindleEvents(eeg,fs);
        %     SpindleOutput2 = ExtractSpindleEvents(eeg2,fs);
        TwitchOutput = ExtractTwitchesFromEMG(emg,fs,MinPeakDistance,twitch_n_std);
        %     SpindleOutput = data(i).CheckedSpindles;
        %     TwitchOutput = data(i).CheckedTwitches;

        % get starting times
        Twitch_start_times = tv(TwitchOutput.idx_start)';
        Spindle_start_times = tv(SpindleOutput.idx_start)';
        %     Spindle_start_times = tv(SpindleOutput.idxPeakOfEvents)';
        %     Twitch_start_times = tv(SpindleOutput2.idx_start)';
        %     data(i).Twitch_start_times = Twitch_start_times;
        %     data(i).Spindle_start_times = Spindle_start_times;

        % store sleep stage of twitches and spindles
        sleep_stage_spindles{i} = data(i).sleep_scores(SpindleOutput.idx_start);
        sleep_stage_twitches{i} = data(i).sleep_scores(TwitchOutput.idx_start);


        % only keep events during sleep
        idx_to_del = [find(sleep_stage_twitches{i}=='Wake'),find(sleep_stage_twitches{i}=='No score'),find(sleep_stage_twitches{i}=='Unknown'),find(sleep_stage_twitches{i}=='Undefined'),find(sleep_stage_twitches{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];

        % store amount of twitches
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);

        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);


%         [cwt_matrix_eeg, f_cwt] = spectrogram_cwt_sb(eeg,fs,FLIM,flimstepsize);
%         [cwt_matrix_cb, f_cwt] = spectrogram_cwt_sb(cb,fs,FLIM,flimstepsize);
%         
%         figure(2)
%         ax(1) = subplot(7,1,[1 2 3]);
%         imagesc(cwt_matrix_eeg,xData=tv,YData=f_cwt)
%         title('EEG')
%         clim([0 50])
% 
%         ax(2) = subplot(7,1,[4 5 6]);
%         imagesc(cwt_matrix_cb,xData=tv,YData=f_cwt)
%         title('CB')
%         clim([0 25])
%         hold on
%         xline(Twitch_start_times,'k')
%         xline(Spindle_start_times,'g')
% 
%         ax(3) = subplot(7,1,7);
%         hold off
%         plot(tv,data(i).sleep_scores)
%         yvalues = ones(1,length(data(i).sleep_scores));
%         all_sleep_states = unique(data(i).sleep_scores);
%         for iss=1:length(all_sleep_states)
%             idx_to_plot = find(data(i).sleep_scores==all_sleep_states(iss));
%             hold on
% %             plot(tv(idx_to_plot),yvalues(idx_to_plot),'LineWidth',4,'DisplayName',string(all_sleep_states(iss)))
%             plot(tv(idx_to_plot),data(i).sleep_scores(idx_to_plot),'o')
%         end
%         linkaxes(ax,'x')

        [wcoh_data,f_wcoh] = wcoherence_staf(eeg,cb,fs,FLIM,flimstepsize);
        wcoh_data(isnan(wcoh_data)) = 0;
        figure(3)
        ax(1) = subplot(7,1,1:6);
        imagesc(wcoh_data,xData=tv,YData=f_wcoh)
        title('EEG x CB')
        clim([0 1])

        ax(3) = subplot(7,1,7);
        hold off
        plot(tv,data(i).sleep_scores)
        yvalues = ones(1,length(data(i).sleep_scores));
        all_sleep_states = unique(data(i).sleep_scores);
        for iss=1:length(all_sleep_states)
            idx_to_plot = find(data(i).sleep_scores==all_sleep_states(iss));
            hold on
%             plot(tv(idx_to_plot),yvalues(idx_to_plot),'LineWidth',4,'DisplayName',string(all_sleep_states(iss)))
            plot(tv(idx_to_plot),data(i).sleep_scores(idx_to_plot),'o')
        end
        linkaxes(ax,'x')
    end
end
data = data_all;
clear data_all;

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

function cleanSignal = makeSignalClean(signal,sleep_scores)
signal((sleep_scores=="Movement")) = nan;
signal((sleep_scores=="Unknown")) = nan;
signal((sleep_scores=="Undefined")) = nan;
signal((sleep_scores=="Wake")) = nan;
cleanSignal = signal;
end



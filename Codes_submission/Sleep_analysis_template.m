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

for imouse = Mouse_nrs%Mouse_nrs
    disp(num2str(imouse))
    idx = find([data_all.Mouse]==imouse);
    data = data_all(idx);
    clearvars -except data* i* RR twitch_snippets* idx mouse_counter psth_size sleep_stages...
        spindle_color twitch_color Mouse_nrs xvector n_sec twitch_n_std MinPeakDistance mean* ...
        sum* total* median* NEG* POS* rand_color duration_twitch_* ...
        all_transitions twitch_transitions_struct

    duration_spindles = zeros(length(data),length(sleep_stages));
    height_spindles = zeros(length(data),length(sleep_stages));
    duration_twitches = zeros(length(data),length(sleep_stages));
    height_twitches = zeros(length(data),length(sleep_stages));

    for i=1:length(data)
        mouse_counter = mouse_counter +1;
        fs = data(i).fs;
        windowSizeToCheck = 5*fs;
        emg = data(i).emg;
        if ~isempty(data(i).ref_emg) && ~ismissing(data(i).ref_emg)
            emg = emg-data(i).(data(i).ref_emg);
        end
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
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

%         eeg = makeSignalClean(eeg,data(i).sleep_scores);
%         emg = makeSignalClean(emg,data(i).sleep_scores);
%         cb = makeSignalClean(cb,data(i).sleep_scores);
% 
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
        %     idx_to_del = find(sleep_stage_twitches{i} ~= 'NREM2');
        Twitch_start_times(idx_to_del) = [];
        idx_to_del = [find(sleep_stage_spindles{i}=='Wake'),find(sleep_stage_spindles{i}=='No score'),find(sleep_stage_spindles{i}=='Unknown'),find(sleep_stage_spindles{i}=='Undefined'),find(sleep_stage_spindles{i}=='Movement')];
        %     idx_to_del = find(sleep_stage_spindles{i} ~= 'NREM2');
        Spindle_start_times(idx_to_del) = [];

        % store amount of twitches
        amount_of_twitches(i) = length(Twitch_start_times);
        amount_of_spindles(i) = length(Spindle_start_times);

        disp([num2str(i),' Twitches <',num2str(amount_of_twitches(i)),'> Spindles <',num2str(amount_of_spindles(i)),'> amount of movement <',num2str(length(find(data(i).sleep_scores=="Movement"))),'>']);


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



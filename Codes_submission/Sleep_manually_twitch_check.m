%% check twitches
clearvars -except data*
minPeakDistanceTwitch = 0.1;
n_std = 3;
clc
itocheck = randperm(length(data),1);
fn = fieldnames(data);

% for ifn=1:length(fn)
%     if contains(fn{ifn},'El_') && ~contains(fn{ifn},'El_48')
        for i=34%:length(data)
            fs = data(i).fs;            
            emg = data(i).emg;
            if ~ismissing(data(i).ref_emg) && ~isempty(data(i).ref_emg)
                emg = emg-data(i).(data(i).ref_emg);
            end
            emg = filter_staf(emg,fs,100,0,5);
            rect_emg = rectify(emg,fs);
            tv = createtimevector(emg,fs);
            idx_to_keep =[];
            emg((data(i).sleep_scores(1:length(emg))=="Movement")) = nan;
            emg((data(i).sleep_scores(1:length(emg))=="Unknown")) = nan;
            emg((data(i).sleep_scores(1:length(emg))=="Undefined")) = nan;
            emg((data(i).sleep_scores(1:length(emg))=="Wake")) = nan;
            emg(1:10*fs) = nan;

            TwitchesOutput = ExtractTwitchesFromEMG(emg,fs,minPeakDistanceTwitch,n_std);
            %     TwitchesOutput = data(i).CheckedTwitches;
            idx_twitches = TwitchesOutput.idx_start;
            figure(1)
            ax(1) = subplot(2,1,1);
            hold off
            plot(tv,emg)
            ax(2) = subplot(2,1,2);
            hold off
            plot(tv,rect_emg)
            hold on
            plot(tv,smooth(rect_emg,fs/100));
            yline(TwitchesOutput.threshold_start_end,'-.b')
            yline(TwitchesOutput.threshold_detection,'-.r')

            linkaxes(ax,'x')
%             sgtitle(replace(fn{ifn},'_',' '))
disp(num2str(length(idx_twitches)))
answer = input('Check twitches? | 1 = yes');
if answer == 1
            for ii=1:length(idx_twitches(1:10))
                if ~contains(string(data(i).sleep_scores(idx_twitches(ii))),'Wake') && ...
                        ~contains(string(data(i).sleep_scores(idx_twitches(ii))),'Movement') && ...
                        ~contains(string(data(i).sleep_scores(idx_twitches(ii))),'Undefined') && ...
                        ~contains(string(data(i).sleep_scores(idx_twitches(ii))),'Unknown')
                    title(data(i).sleep_scores(idx_twitches(ii)))
                    hold on
                    xline(tv(idx_twitches(ii)))
                    xlim([tv(idx_twitches(ii))-1 tv(idx_twitches(ii))+1])
                    answer = questdlg('Twitch correct?');
                    if contains(answer,'Yes')
                        idx_to_keep = [idx_to_keep,ii];
                    elseif contains(answer,'Cancel')
                        error('User clicked cancel')
                    end
                end
            end

                fn = fieldnames(TwitchesOutput);
                for ifn =1:length(fn)
                    if ~contains(fn{ifn},'logical') && ~contains(fn{ifn},'threshold')
                        TwitchesOutput.(fn{ifn}) = TwitchesOutput.(fn{ifn})(idx_to_keep);
                    end
                end
                data(i).CheckedTwitches = TwitchesOutput;
end
        end
%     end
% end

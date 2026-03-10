%% Align data from two signals
function [signal1New, signal2New, tvNew, signal2Temp,tvSignal2, sleep_scores_new] = AlignMiniscopeDataWithEeg(signal1,fsSignal1,signal2,startIndexSignal2,endIndexSignal2,fsSignal2,fsNew,sleep_scores)
% input data
% signal1 = data(i).MC;
% fsSignal1 = data(i).fs;
% signal2 = data(i).C_All(1,:);
% startIndexSignal2 = first_crossing;
% endIndexSignal2 = last_crossing;
% fsSignal2 = 30;
% fsNew = 1000;
% blockWave = data(i).Min;
% if length(sleep_scores) < length(data(i).C_All(1,:))
%         sleep_scores(length(sleep_scores):length(data(i).C_All(1,:))) = sleep_scores(end);
%     elseif length(sleep_scores) > length(data(i).C_All(1,:))
%         sleep_scores = data(i).sleep_scores(1:length(data(i).C_All(1,:)));
% end
%%

tvSignal1 = createtimevector(signal1,fsSignal1);
tvSignal2 = createtimevector(signal2,fsSignal2);


tvSignal1ForSignal2 = tvSignal1(startIndexSignal2:endIndexSignal2);

X = tvSignal2;
V = signal2;
Xq = tvSignal1ForSignal2;
X = X + Xq(1);

Vq = interp1(X,V,Xq,'linear');

signal2OntvSignal1 = Vq;

signal2Temp = zeros(1,length(tvSignal1));
signal2Temp(startIndexSignal2:endIndexSignal2) = signal2OntvSignal1;

downSampleFactor = fsSignal1/fsNew;
fsNew = fsSignal1/downSampleFactor;
signal1New = resample(signal1,round(fsNew),round(fsSignal1));
signal2New = resample(signal2Temp,round(fsNew),round(fsSignal1));

tvNew = createtimevector(signal1New,fsNew);


if nargin == 8
categories = unique(sleep_scores);
interp_categories = interp1(X,double(sleep_scores),Xq,'nearest','extrap');
sleep_scores_new = zeros(1,length(tvSignal1));
sleep_scores_new(startIndexSignal2:endIndexSignal2) = interp_categories;
sleep_scores_new = interp1(tvSignal1,sleep_scores_new,tvNew,'nearest','extrap');
sleep_scores_new = categorical(sleep_scores_new);

for i=1:length(categories)
    sleep_scores_new(find(sleep_scores_new==categorical(i))) = categories(i);
end
sleep_scores_new(find(sleep_scores_new==categorical(0))) = {'No_Miniscope'};
end

tvSignal2 = tvSignal2 + tvSignal1(startIndexSignal2);

end
% % Create figure to show realigned and resampled data compared to original
% raw data

% figure(1)
% ax(1) = subplot(3,1,1);
% hold off
% plot(tvSignal1,signal1)
% hold on
% plot(tvNew,signal1New)
% 
% ax(3) = subplot(3,1,2);
% plot(tvSignal1,blockWave)
% xline(tvSignal1(startIndexSignal2))
% xline(tvSignal1(endIndexSignal2))
% 
% ax(2) = subplot(3,1,3);
% hold off
% plot(tvSignal1ForSignal2,signal2OntvSignal1)
% hold on
% xline(tvSignal1ForSignal2(1))
% xline(tvSignal1ForSignal2(end))
% plot(tvSignal1,signal2Temp,'.')
% plot(tvNew,signal2New)
% 
% linkaxes(ax,'x')


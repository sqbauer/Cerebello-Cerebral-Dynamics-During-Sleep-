clearvars -except data keep* mean_psth*
clc
% close all
intPlot = 0;
intResampNum = 500;
for i=1:length(data)
    try
    e = keep_all_event_times(i).Ripple_start_times;
    s = keep_all_event_times(i).RippleCb_start_times;
    [dblZetaP,sZETA,sRate,vecLatencies] = zetatest(s,e,5,intResampNum,intPlot);
    z_score(i) = sZETA.dblZETA;
    catch me
        z_score(i) = nan;
        disp(me.message)
    end
end
figure
boxplot(z_score)
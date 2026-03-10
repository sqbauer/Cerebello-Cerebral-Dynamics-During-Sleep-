%% Create sleep score with the miniscope data
clc
for ii=1:length(data)
    clearvars -except data ii
    try
    clear C_* ev 
    disp(num2str(ii))

startREM = data(ii).startREM;
endREM = data(ii).endREM;
ssREM = createCellWithSleepScore(startREM,'REM');
C_REM = data(ii).C_REM;
C_rawREM = data(ii).C_rawREM;
evCREM = data(ii).evCREM;

startNREM1 = data(ii).startNREM1;
endNREM1 = data(ii).endNREM1;
ssNREM1 = createCellWithSleepScore(startNREM1,'NREM1');
C_NREM1 = data(ii).C_NREM1;
C_rawNREM1 = data(ii).C_rawNREM1;
evCNREM1 = data(ii).evCNREM1;


startNREM2 = data(ii).startNREM2;
endNREM2 = data(ii).endNREM2;
ssNREM2 = createCellWithSleepScore(startNREM2,'NREM2');
C_NREM2 = data(ii).C_NREM2;
C_rawNREM2 = data(ii).C_rawNREM2;
evCNREM2 = data(ii).evCNREM2;


startNREM3 = data(ii).startNREM3;
endNREM3 = data(ii).endNREM3;
ssNREM3 = createCellWithSleepScore(startNREM3,'NREM3');
C_NREM3 = data(ii).C_NREM3;
C_rawNREM3 = data(ii).C_rawNREM3;
evCNREM3 = data(ii).evCNREM3;


startWake = data(ii).startWake;
endWake = data(ii).endWake;
ssWake = createCellWithSleepScore(startWake,'Wake');
C_Wake = data(ii).C_Wake;
C_rawWake = data(ii).C_rawWake;
evCWake = data(ii).evCWake;

startAll = [startREM,startNREM1,startNREM2,startNREM3,startWake];
endAll = [endREM,endNREM1,endNREM2,endNREM3,endWake];
ssAll = [ssREM,ssNREM1,ssNREM2,ssNREM3,ssWake];
cAll = [C_REM,C_NREM1,C_NREM2,C_NREM3,C_Wake];
cRawAll = [C_rawREM,C_rawNREM1,C_rawNREM2,C_rawNREM3,C_rawWake];


[sortedStart, idxSorted] = sort(startAll);
sortedEnd = endAll(idxSorted);
sortedSS = ssAll(idxSorted);
CombineMiniScopeData

clear sleep_scores
% fs=data(ii).fs;
fs = 1;
for i=1:length(sortedStart)
    idx_start = round(sortedStart(i)*fs);
    if sortedStart(i) == 1
        idx_start = 1;
    end
    idx_end = round(sortedEnd(i)*fs);
    sleep_scores(idx_start:idx_end) = categorical(sortedSS{i});
end
if length(sortedStart) > 1
data(ii).sleep_scores = categorical(sleep_scores_new2);
data(ii).recTimeMiniscope = [sortedStart(1) sortedEnd(end)];
data(ii).C_allReconstructed = C;
data(ii).C_rawAllReconstructed = C_raw;
data(ii).evReconstructed = ev;
data(ii).sleep_scoresReconstructed = categorical(sleep_scores_new2);
clear C C_Raw ev

aa(1,ii) = length(data(ii).MCNew);
bb(1,ii) = length(data(ii).evReconstructed(1,:));
end
    catch me
        warning(me.message)
    end
end

function ss = createCellWithSleepScore(start,stringValue)
ss = {};
for i=1:length(start)
ss{i} = {stringValue};
end
end
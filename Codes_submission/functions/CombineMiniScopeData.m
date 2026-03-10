%% combine miniscope data into one vector
% % Create fake test data
% startREM = [21];
% endREM = [30];
% 
% startNREM1 = [11 31];
% endNREM1 = [20 40];
% 
% startNREM2 = [];
% endNREM2 = [];
% 
% startNREM3 = [];
% endNREM3 = [];
% 
% startWake = [1 41];
% endWake = [10 50];
% 
% C_all = sin(1:50);
% 
% 
% C_REM = C_all(21:30);
% C_NREM1 = [C_all(11:20),C_all(31:40)];
% C_Wake = [C_all(1:10),C_all(41:50)];
% 
% close all
% figure, subplot(2,1,1), plot(C_all)
% subplot(2,3,4),plot(C_REM)
% subplot(2,3,5),plot(C_NREM1)
% subplot(2,3,6),plot(C_Wake)

% Start Combining data
clear C_raw C ev 
startAll = [startREM,startNREM1,startNREM2,startNREM3,startWake];
endAll = [endREM,endNREM1,endNREM2,endNREM3,endWake];

valueToLoopOver = max([size(C_REM,1),size(C_NREM1,1),size(C_NREM2,1),size(C_NREM3,1),size(C_Wake,1)]);
for iiC =1:valueToLoopOver

try
C_REM_temp = C_REM(iiC,:);
catch
end
try
C_NREM1_temp = C_NREM1(iiC,:);
catch
end
try
C_NREM2_temp = C_NREM2(iiC,:);
catch
end
try
C_NREM3_temp = C_NREM3(iiC,:);
catch
end
try
C_Wake_temp = C_Wake(iiC,:);
catch 
end

try
C_rawREM_temp = C_rawREM(iiC,:);
catch
end
try
C_rawNREM1_temp = C_rawNREM1(iiC,:);
catch
end
try
C_rawNREM2_temp = C_rawNREM2(iiC,:);
catch
end
try
C_rawNREM3_temp = C_rawNREM3(iiC,:);
catch
end
try
C_rawWake_temp = C_rawWake(iiC,:);
catch 
end

try
evCREM_temp = evCREM(iiC,:);
catch
end
try
evCNREM1_temp = evCNREM1(iiC,:);
catch
end
try
evCNREM2_temp = evCNREM2(iiC,:);
catch
end
try
evCNREM3_temp = evCNREM3(iiC,:);
catch
end
try
evCWake_temp = evCWake(iiC,:);
catch 
end

idxAll = [];
C_all_new = [];
C_raw_all_new = [];
C_all_new2 = [];
C_raw_all_new2 = [];
sleep_scores_new2 = {};
evC = [];
for is = 1:length(startAll)
    idx = startAll(is):endAll(is);
    idxAll = [idxAll,idx];
    sleep_scores_to_add(1:length(idx)) = ssAll{is};
    sleep_scores_new2 = [sleep_scores_new2,sleep_scores_to_add];
    clear sleep_scores_to_add

    if ismember(startAll(is),startREM) 
        if length(C_REM_temp) < length(idx)
            C_REM_temp(end+1:length(idx)) = nan;
        end
        if length(C_rawREM_temp) < length(idx)
            C_rawREM_temp(end+1:length(idx)) = nan;
        end
    C_all_new2 = [C_all_new2, C_REM_temp(1:length(idx))];
    C_raw_all_new2 = [C_raw_all_new2, C_rawREM_temp(1:length(idx))];
    evC = [evC, evCREM_temp(1:length(idx))];


    C_all_new(idx) = C_REM_temp(1:length(idx));
    C_REM_temp(1:length(idx)) = [];
    C_raw_all_new(idx) = C_rawREM_temp(1:length(idx));
    C_rawREM_temp(1:length(idx)) = [];

    elseif ismember(startAll(is),startNREM1) 
        if length(C_NREM1_temp) < length(idx)
            C_NREM1_temp(end+1:length(idx)) = nan;
        end
        if length(C_rawNREM1_temp) < length(idx)
            C_rawNREM1_temp(end+1:length(idx)) = nan;
        end
    C_all_new2 = [C_all_new2, C_NREM1_temp(1:length(idx))];
    C_raw_all_new2 = [C_raw_all_new2, C_rawNREM1_temp(1:length(idx))];
    evC = [evC, evCNREM1_temp(1:length(idx))];

    C_all_new(idx) = C_NREM1_temp(1:length(idx));
    C_NREM1_temp(1:length(idx)) = [];
    C_raw_all_new(idx) = C_rawNREM1_temp(1:length(idx));
    C_rawNREM1_temp(1:length(idx)) = [];

    elseif ismember(startAll(is),startNREM2) 
        if length(C_NREM2_temp) < length(idx)
            C_NREM2_temp(end+1:length(idx)) = nan;
        end
        if length(C_rawNREM2_temp) < length(idx)
            C_rawNREM2_temp(end+1:length(idx)) = nan;
        end
    C_all_new2 = [C_all_new2, C_NREM2_temp(1:length(idx))];
    C_raw_all_new2 = [C_raw_all_new2, C_rawNREM2_temp(1:length(idx))];
    evC = [evC, evCNREM2_temp(1:length(idx))];

    C_all_new(idx) = C_NREM2_temp(1:length(idx));
    C_NREM2_temp(1:length(idx)) = [];
    C_raw_all_new(idx) = C_rawNREM2_temp(1:length(idx));
    C_rawNREM2_temp(1:length(idx)) = [];

    elseif ismember(startAll(is),startNREM3)
        if length(C_NREM3_temp) < length(idx)
            C_NREM3_temp(end+1:length(idx)) = nan;
        end
        if length(C_rawNREM3_temp) < length(idx)
            C_rawNREM3_temp(end+1:length(idx)) = nan;
        end
    C_all_new2 = [C_all_new2, C_NREM3_temp(1:length(idx))];
    C_raw_all_new2 = [C_raw_all_new2, C_rawNREM3_temp(1:length(idx))];
    evC = [evC, evCNREM3_temp(1:length(idx))];

    C_all_new(idx) = C_NREM3_temp(1:length(idx));
    C_NREM3_temp(1:length(idx)) = [];
    C_raw_all_new(idx) = C_rawNREM3_temp(1:length(idx));
    C_rawNREM3_temp(1:length(idx)) = [];

    elseif ismember(startAll(is),startWake) 
        if length(C_Wake_temp) < length(idx)
            C_Wake_temp(end+1:length(idx)) = nan;
        end
        if length(C_rawWake_temp) < length(idx)
            C_rawWake_temp(end+1:length(idx)) = nan;
        end
    C_all_new2 = [C_all_new2, C_Wake_temp(1:length(idx))];
    C_raw_all_new2 = [C_raw_all_new2, C_rawWake_temp(1:length(idx))];
    evC = [evC, evCWake_temp(1:length(idx))];

    C_all_new(idx) = C_Wake_temp(1:length(idx));
    C_Wake_temp(1:length(idx)) = [];
    C_raw_all_new(idx) = C_rawWake_temp(1:length(idx));
    C_rawWake_temp(1:length(idx)) = [];
    else
        error('wtf')
    end
end
    [sortedIdxAll,idxSorted] = sort(idxAll);
    if max(diff(sortedIdxAll)) > 1
        maxIdx = max(idxAll);
        IdxShouldBe = 1:maxIdx;
        idxMissing = ~ismember(IdxShouldBe,idxAll);
%         C_all_new2(idxMissing) = nan;
        C_all_new3(idxMissing) = nan;
        C_all_new3(sortedIdxAll) = C_all_new2(idxSorted);
        C_raw_all_new3(idxMissing) = nan;
        C_raw_all_new3(sortedIdxAll) = C_raw_all_new2(idxSorted);
        evC3(idxMissing) = nan;
        evC3(sortedIdxAll) = evC(idxSorted);
        sleep_scores_new3(idxMissing) = categorical("unknown");
        sleep_scores_new3(sortedIdxAll) = sleep_scores_new2{idxSorted};
        
        
%         figure
%         subplot(2,1,1)
%         IdxShouldBe = 1:maxIdx;
%         hold on 
%         plot(IdxShouldBe,IdxShouldBe,'o')
%         plot(sortedIdxAll,sortedIdxAll,'.')
%         subplot(2,1,2)
%         hold off
%         plot(sortedIdxAll,C_all_new2(idxSorted))
%         hold on
% %         plot(IdxShouldBe,C_all_new2)
%         plot(C_all_new3)
% %         error('lets go')

    C_raw(iiC,:) = C_raw_all_new3;
    C(iiC,:) = C_all_new3;
    ev(iiC,:) = evC3;
    sleep_scores_new2 = sleep_scores_new3;

    else
    C_raw(iiC,:) = C_raw_all_new2(idxSorted);
    C(iiC,:) = C_all_new2(idxSorted);
    ev(iiC,:) = evC(idxSorted);
    sleep_scores_new2 = sleep_scores_new2(idxSorted);
    end

    clear C_REM_temp C_NREM1_temp C_NREM2_temp C_NREM3_temp C_Wake_temp ...
    C_rawREM_temp C_rawNREM1_temp C_rawNREM2_temp C_rawNREM3_temp C_rawWake_temp ...
    C_raw_all_new2 C_all_new2
end
% figure
% plot(C_all)
% hold on
% plot(C_all_new)


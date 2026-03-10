function cleanSignal = makeSleepSignalClean(signal,sleep_scores,keep_wake)
if nargin == 2
    keep_wake = 0;
end
signal((sleep_scores=="Movement")) = nan;
signal((sleep_scores=="Unknown")) = nan;
signal((sleep_scores=="Undefined")) = nan;
if keep_wake == 0
signal((sleep_scores=="Wake")) = nan;
end
signal((sleep_scores=="No score")) = nan;
cleanSignal = signal;
end
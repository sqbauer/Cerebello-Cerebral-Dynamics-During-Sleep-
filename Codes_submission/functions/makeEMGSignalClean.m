function cleanSignal = makeEMGSignalClean(signal,sleep_scores)
signal((sleep_scores=="Movement")) = nan;
signal((sleep_scores=="Unknown")) = nan;
signal((sleep_scores=="Undefined")) = nan;
signal((sleep_scores=="Wake")) = nan;
signal((sleep_scores=="No score")) = nan;
cleanSignal = signal;
end
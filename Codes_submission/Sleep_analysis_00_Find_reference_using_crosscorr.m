clearvars -except data
tic
fn = fieldnames(data);

for i=1:length(data)
counter = 0;
    for ifn=1:length(fn)
        if contains(fn{ifn},'El_') && length(data(i).(fn{ifn}))> 100
        counter = counter+1;
        timeSeries(:,counter) = data(i).(fn{ifn});
        fields{counter} = fn{ifn};
        end
    end

[referenceSignal, referenceIndex, crossCorr] = findReferenceSignal(timeSeries);
disp(["Reference Signal <"+num2str(i)+"> : "+fields{referenceIndex}]); 
data(i).StatisticallyDeterminedRef = fields{referenceIndex};
clear timeSeries fields
toc
end

function [referenceSignal,referenceIndex, crossCorr] = findReferenceSignal(timeSeries)
% timeSeries contains all the timeseries in different columns
    numSeries = size(timeSeries, 2);
    crossCorr = zeros(numSeries, numSeries);

    % Calculate cross-correlation matrix
    for i = 1:numSeries
        for j = 1:numSeries
            if i == j
                crossCorr(i, j) = nan;  % Set diagonal elements to infinity
            else
                crossCorr(i, j) = max(xcorr(timeSeries(:, i), timeSeries(:, j)));
            end
        end
    end

    % Determine reference signal index
    [~, referenceIndex] = max(max(crossCorr));

    % Return reference signal
    referenceSignal = timeSeries(:, referenceIndex);
end
function [meanPerMouseMatrix, uniquenrs] = getMeanPerMouse(mousenrs,matrix)

uniqueMouseNrs = unique(mousenrs, 'stable');
counter = 0;
for i=uniqueMouseNrs
    idxToUse = find(mousenrs == i);
    counter = counter + 1;
    if length(idxToUse) == 1
        meanPerMouseMatrix(counter,:) = matrix(idxToUse,:);
        uniquenrs(counter) = i;
    elseif length(idxToUse) > 1
        meanPerMouseMatrix(counter,:) = mean(matrix(idxToUse,:),'omitnan');
        uniquenrs(counter) = i;
    end
end
end
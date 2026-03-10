function meanLine = getMeanLineValue(matrix, idxToUse)
if length(idxToUse) > 1 
    meanLine = mean(matrix(idxToUse,:),'omitnan');
elseif length(idxToUse) == 0
    meanLine = nan(1,size(matrix,2));
else
%     disp('only 1')
    meanLine = matrix(idxToUse,:);
end
end
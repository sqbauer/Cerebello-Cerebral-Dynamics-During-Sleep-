function meanPerMouseMatrix = plotmedianandiqrpermouse(mousenrs,matrix,xvector,colorcode,dispname,addLines)

meanPerMouseMatrix = getMeanPerMouse(mousenrs,matrix);

if nargin ==2
plotmedianandiqr(meanPerMouseMatrix);
elseif nargin == 3
plotmedianandiqr(meanPerMouseMatrix,xvector);
elseif nargin == 4
plotmedianandiqr(meanPerMouseMatrix,xvector,colorcode);
elseif nargin == 5
plotmedianandiqr(meanPerMouseMatrix,xvector,colorcode,dispname);
elseif nargin == 6
plotmedianandiqr(meanPerMouseMatrix,xvector,colorcode,dispname,addLines);    
end

end
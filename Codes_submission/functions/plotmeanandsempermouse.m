function meanPerMouseMatrix = plotmeanandsempermouse(mousenrs,matrix,xvector,colorcode,dispname,addLines)

meanPerMouseMatrix = getMeanPerMouse(mousenrs,matrix);

if nargin ==2
plotmeanandsem(meanPerMouseMatrix);
elseif nargin == 3
plotmeanandsem(meanPerMouseMatrix,xvector);
elseif nargin == 4
plotmeanandsem(meanPerMouseMatrix,xvector,colorcode);
elseif nargin == 5
plotmeanandsem(meanPerMouseMatrix,xvector,colorcode,dispname);
elseif nargin == 6
plotmeanandsem(meanPerMouseMatrix,xvector,colorcode,dispname,addLines);    
end

end
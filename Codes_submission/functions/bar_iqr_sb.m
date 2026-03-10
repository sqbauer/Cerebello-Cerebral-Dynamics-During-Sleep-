function [medianValues, POS, NEG, bh] = bar_iqr_sb(matrix,colorcodes,pointSize)
%
medianValues = median(matrix,'omitnan');
if nargin == 1
  colorcodes = rand(length(medianValues),3);
  pointSize = 1000;
end

if nargin == 2
    pointSize = 1000;
end

% figure
bh = bar(medianValues,'FaceColor','flat');
bh.CData = colorcodes;
iqr25 = prctile(matrix,25);
iqr75 = prctile(matrix,75);
X = 1:length(medianValues);
Y = medianValues;
NEG = iqr25-medianValues;
POS = iqr75-medianValues;
hold on


matrix = matrix';
for i=1:size(matrix,1)
    points = matrix(i,:);
    points(isnan(points)) = [];
    xx = ones(size(points));
    xx = xx*i;
%     s = swarmchart(xx,points,2500,colorcodes(i,:)*0.5,'.');
    s = swarmchart(xx,points,pointSize,colorcodes(i,:)*0.7,'.');
    s.XJitterWidth = 0.5;
    hold on
end
errorbar(X,Y,NEG,POS,'k.')
matrix = matrix';







end
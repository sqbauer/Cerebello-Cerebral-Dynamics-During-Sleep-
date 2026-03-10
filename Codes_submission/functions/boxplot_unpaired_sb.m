function boxplot_unpaired_sb(input_matrix,colorcodes,labels,pointsize)
if nargin == 1
    colorcodes = rand(size(input_matrix,1),3);
end
if nargin <4
    pointsize = 100;
end

% figure
hold off


plot(mean(input_matrix','omitnan'),'LineWidth',3,'Color',[0 0 0])
hold on
if nargin == 3
    boxplot(input_matrix',labels,Colors=colorcodes,BoxStyle="filled",Widths=.25,Whisker=inf)
    % boxplot(input_matrix',labels,Colors=colorcodes,BoxStyle="filled",Widths=.25)
else
    boxplot(input_matrix',Colors=colorcodes,BoxStyle="filled",Widths=.25,Whisker=inf)
    % boxplot(input_matrix',Colors=colorcodes,BoxStyle="filled",Widths=.25)
end
aaa = get(get(gca,'children'),'children');   % Get the handles of all the objects
aaa = aaa{1};
t = get(aaa,'tag');   % List the names of all the objects 
idx=strcmpi(t,'box');  % Find Box objects
boxes=aaa(idx);          % Get the children you need
idx=strcmpi(t,'median');
medianline=aaa(idx);
idx=strcmpi(t,'whisker');
whiskerline=aaa(idx);
set(boxes,'linewidth',10); % Set width
set(medianline,'linewidth',2); % Set width
set(medianline,'Color','k'); % Set width
set(whiskerline,'linewidth',3); % Set width

for i=1:size(input_matrix,1)
    points = input_matrix(i,:);
    points(isnan(points)) = [];
    xx = ones(size(points));
    xx = xx*i;
    % s = swarmchart(xx,points,2500,colorcodes(i,:)*0.5,'.');
    s = swarmchart(xx,points,pointsize,colorcodes(i,:)*0.5,'.');
    s.XJitterWidth = 0.5;
    hold on
end

if size(input_matrix,1) == 2
% use as template when p value should be included in figure
[h,p]= ttest2(input_matrix(1,:),input_matrix(2,:));
xlimitvalues = xlim;
ylimitvalues = ylim;
xvalueText = mean(xlimitvalues);
yvalueText = ylimitvalues(1)+0.9*(ylimitvalues(2)-ylimitvalues(1));
text(xvalueText,yvalueText,['p = ', num2str(p)],'HorizontalAlignment','center')
end

end
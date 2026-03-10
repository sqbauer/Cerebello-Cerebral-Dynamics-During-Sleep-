function boxplot_sb(input_matrix,colorcodes,labels)
if nargin == 1
    colorcodes = rand(size(input_matrix,1),3);
end
% Ensure input_matrix is groups × observations (rows = groups)
if isvector(input_matrix)
    input_matrix = input_matrix(:)';  % force to 1×n row vector
end
% figure
hold off
if isvector(input_matrix)
    lighter_colorcode = make_color_lighter(colorcodes);
    swarmchart(ones(size(input_matrix)), input_matrix(:), 'filled', 'MarkerFaceColor', lighter_colorcode, 'MarkerEdgeColor', 'none')
else
    % for i = 1:size(input_matrix,1)
    %     swarmchart(i*ones(1,size(input_matrix,2)), input_matrix(i,:), 'filled', 'MarkerFaceColor', [.5 .5 .5], 'MarkerEdgeColor', 'none')
    % end
end
hold on
plot(mean(input_matrix','omitnan'),'LineWidth',3,'Color',[0 0 0])
if nargin == 3
    boxplot(input_matrix',labels,Colors=colorcodes,BoxStyle="filled",Widths=.25,Whisker=inf)
else
    boxplot(input_matrix',Colors=colorcodes,BoxStyle="filled",Widths=.25,Whisker=inf)
end
% boxplot(input_matrix','symbol',
% '',Colors=colorcodes,BoxStyle="filled",Widths=.25,Whisker=2) % use the
% symbol 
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

% use as template when p value should be included in figure
% [h,p]= ttest(input_matrix(1,:),input_matrix(2,:));
% text(1.5,15,['p = ', num2str(p)],'HorizontalAlignment','center')
% ylim([8 16])
if size(input_matrix,1) == 2
% % % % use as template when p value should be included in figure
% [h,p]= ttest(input_matrix(1,:),input_matrix(2,:));
[p,h] = signrank(input_matrix(1,:), input_matrix(2,:));

% [p, h, stats] = signrank(input_matrix(1,:),input_matrix(2,:), 'method', 'exact');
% [p, h, stats] = signrank(input_matrix(1,:),input_matrix(2,:));
xlimitvalues = xlim;
ylimitvalues = ylim;
xvalueText = mean(xlimitvalues);
yvalueText = ylimitvalues(1)+0.9*(ylimitvalues(2)-ylimitvalues(1));
text(xvalueText,yvalueText,['p = ', num2str(p)],'HorizontalAlignment','center')
end

end
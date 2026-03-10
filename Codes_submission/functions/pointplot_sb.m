function pointplot_sb(input_matrix,colorcodes)
if nargin == 1
    colorcodes = rand(size(input_matrix,1),3);
end

figure
hold off
plot(input_matrix,'Color',[.5 .5 .5])
hold on
plot(mean(input_matrix','omitnan'),'LineWidth',3,'Color',[0 0 0])

% use as template when p value should be included in figure
% [h,p]= ttest(input_matrix(1,:),input_matrix(2,:));
% text(1.5,15,['p = ', num2str(p)],'HorizontalAlignment','center')
% ylim([8 16])
your_desired_size = 500;
for i=1:size(input_matrix,1)
    scatter(i, input_matrix(i, :), [], colorcodes(i, :), 'filled', 'SizeData', your_desired_size)
end

if size(input_matrix,1) == 2
% use as template when p value should be included in figure
[h,p]= ttest(input_matrix(1,:),input_matrix(2,:));
xlimitvalues = xlim;
ylimitvalues = ylim;
xvalueText = mean(xlimitvalues);
yvalueText = ylimitvalues(1)+0.9*(ylimitvalues(2)-ylimitvalues(1));
text(xvalueText,yvalueText,['p = ', num2str(p)],'HorizontalAlignment','center')
end

end
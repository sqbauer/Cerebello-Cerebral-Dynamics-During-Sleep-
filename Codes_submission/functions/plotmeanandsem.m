function [hh, mean_matrix, mean_minus, mean_plus] =  plotmeanandsem(matrix,xvector,colorcode,dispname,addLines)
if nargin ==1
x(1,:) = 1:length(mean(matrix));
colorcode = rand(1,3);
dispname = ' ';
elseif nargin == 2
x(1,:) = xvector;
colorcode = rand(1,3);
dispname = ' ';
elseif nargin ==3
x(1,:) = xvector;
dispname = ' ';
else
x(1,:) = xvector;    
end
matrix(isinf(matrix)) = NaN;

a = mean(matrix,2,'omitnan');
matrix(isnan(a),:) = [];
% remove empty row
delete_rows = [];
for ii=1:size(matrix,1)
    if sum(matrix(ii,:)==0) == length(matrix(ii,:))
        delete_rows = [delete_rows,ii];
    end
end
matrix(delete_rows,:) = [];

if nargin == 5
    if addLines == 1
        % plot indivual lines
        for i=1:size(matrix,1)
        plot(xvector,matrix(i,:),'Color',colorcode./2,"HandleVisibility","off");
%         plot(xvector,matrix(i,:),'Color',[.7 .7 .7],"HandleVisibility","off");
        hold on
        end
    end
end




% hh = plot(x,mean(matrix,'omitnan'),'LineWidth',2,'Color',colorcode,'DisplayName',[dispname, ' (n=',num2str(size(matrix,1)),')']);
if size(matrix,1) == 1
    hh = plot(x,matrix,'LineWidth',2,'Color',colorcode,'DisplayName',[dispname, ' (n=',num2str(size(matrix,1)),')']);
    mean_matrix = matrix;
    mean_minus = [];
    mean_plus = [];
else
    hold on
    y2(1,:) = mean(matrix,'omitnan')- std(matrix,'omitnan')/sqrt(size(matrix,1));
    y3(1,:) = mean(matrix,'omitnan')+ std(matrix,'omitnan')/sqrt(size(matrix,1));
    patch([x fliplr(x)], [y3 fliplr(y2)],colorcode,'FaceAlpha',0.4,'EdgeColor','none',"HandleVisibility","off");

    hh = plot(x,mean(matrix,'omitnan'),'LineWidth',2,'Color',colorcode,'DisplayName',[dispname, ' (n=',num2str(size(matrix,1)),')']);
    mean_matrix = mean(matrix,'omitnan');
    mean_minus = y2(1,:);
    mean_plus = y3(1,:);
end

% if nargin == 5
%     if addLines == 1
%         % plot indivual lines
%         for i=1:size(matrix,1)
%         plot(xvector,matrix(i,:),'Color',colorcode./10,"HandleVisibility","off");
%         hold on
%         end
%     end
% end

end
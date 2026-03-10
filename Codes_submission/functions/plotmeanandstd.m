function hh =  plotmeanandstd(matrix,xvector,n_std,colorcode,dispname)
if nargin ==1
x(1,:) = 1:length(mean(matrix));
colorcode = rand(1,3);
dispname = ' ';
n_std = 1;
elseif nargin == 2
x(1,:) = xvector;
colorcode = rand(1,3);
dispname = ' ';
n_std = 1;
elseif nargin ==3
colorcode = rand(1,3);
x(1,:) = xvector;
dispname = ' ';
elseif nargin ==4
x(1,:) = xvector;
dispname = ' ';
else
x(1,:) = xvector;    
end

if size(matrix,1) > 1
xx = x;
y2(1,:) = mean(matrix,'omitnan')- n_std*std(matrix,'omitnan');
y3(1,:) = mean(matrix,'omitnan')+ n_std*std(matrix,'omitnan');
mean_matrix = mean(matrix,'omitnan');
idx_nan = isnan(mean_matrix);
y2(idx_nan) = [];
y3(idx_nan) = [];
xx(idx_nan) = [];

% hold off
% plot(x,matrix',"Color",colorcode./2)
hold on
patch([xx fliplr(xx)], [y3 fliplr(y2)],colorcode,'FaceAlpha',0.4,'EdgeColor','none',"HandleVisibility","off");
hh = plot(x,mean(matrix,'omitnan'),'LineWidth',2,'Color',colorcode,'DisplayName',[dispname, ' (n=',num2str(size(matrix,1)),')']);

else
plot(x,matrix,'LineWidth',2,'Color',colorcode,'DisplayName',[dispname, ' (n=',num2str(size(matrix,1)),')']);
end    
end
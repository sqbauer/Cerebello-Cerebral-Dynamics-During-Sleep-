function [R,p] = plotWithCorrelation(input1,input2)

    input1(input1==0) = nan;
    input2(input2==0) = nan;

if sum(isnan(input1)) >0
    idx_nan = find(isnan(input1));
    input1(idx_nan) = [];
    input2(idx_nan) = [];
end
if sum(isnan(input2)) >0
    idx_nan = find(isnan(input2));
    input2(idx_nan) = [];
    input1(idx_nan) = [];
end
    
    [input1, idx] = unique(input1);
    input2 = input2(idx);
    R = 0;
    p=0;


    scatter(input1,input2,150,'.')
% %     [RR,p] = corrcoef(input1,input2);
% %     title(['R = ',num2str(RR(1,2)), ' <> p = ',num2str(p(1,2))])
%     [R,p] = corr(input1',input2','type','Spearman');
%     title(['R = ',num2str(R), ' <> p = ',num2str(p)])
% if p < 0.05
%     disp('FOUND SIGNIFICANCE')
%     title(['R = ',num2str(R), ' <> p = ',num2str(p)],'Color',[1 0 0])
% end
% % % ,'Type','Spearman'
end
function labels = plotVennDiagramRemNremWake(IdxRem,IdxNrem,IdxWake,maxIdx,titleString)
% Define your responsive cell indices
% A = [1, 2, 3, 4, 5, 10, 12]; % Cells responding to condition 1
% B = [3, 4, 5, 6, 7, 12];     % Cells responding to condition 2
% C = [2, 5, 7, 8, 9, 10, 12]; % Cells responding to condition 3

% clear idxResp_wake_temp idxResp_rem_temp idxResp_nrem_temp
% idxResp_wake_temp(:,1) = [1, 2, 3, 4, 10];
% idxResp_rem_temp(:,1) =  [1, 3, 4, 5, 6, 7, 8, 9];
% idxResp_nrem_temp(:,1) = [1, 2, 7, 8, 9]
% plotVennDiagramRemNremWake(idxResp_rem_temp',idxResp_nrem_temp',idxResp_wake_temp','test',10);

A = IdxRem; B = IdxNrem; C = IdxWake;

onlyA  = setdiff(A, union(B, C));
onlyB  = setdiff(B, union(A, C));
onlyC  = setdiff(C, union(A, B));

ABonly = setdiff(intersect(A, B), C);
AConly = setdiff(intersect(A, C), B);
BConly = setdiff(intersect(B, C), A);

ABC    = intersect(intersect(A, B), C);

remString = ['REM ', num2str(length(IdxRem)/maxIdx)];
nremString = ['NREM ', num2str(length(IdxNrem)/maxIdx)];
wakeString = ['Wake ', num2str(length(IdxWake)/maxIdx)];

if sum(isnan(onlyA)) == length(onlyA)
    onlyA = [];
    remString = ['REM ', num2str(length(onlyA)/maxIdx)];
end
if sum(isnan(onlyB)) == length(onlyB)
    onlyB = [];
    nremString = ['NREM ', num2str(length(onlyB)/maxIdx)];
end
if sum(isnan(onlyC)) == length(onlyC)
    onlyC = [];
    wakeString = ['Wake ', num2str(length(onlyC)/maxIdx)];

end


labels = { ...
    num2str(length(onlyA)), ...
    num2str(length(onlyB)), ...
    num2str(length(onlyC)), ...
    num2str(length(ABonly)), ...
    num2str(length(AConly)), ...
    num2str(length(BConly)), ...
    num2str(length(ABC)) ...
};

if nargin > 3
% Count unique elements in each category
labels = { ...
    num2str(length(onlyA)/maxIdx), ...
    num2str(length(onlyB)/maxIdx), ...
    num2str(length(onlyC)/maxIdx), ...
    num2str(length(ABonly)/maxIdx), ...
    num2str(length(AConly)/maxIdx), ...
    num2str(length(BConly)/maxIdx), ...
    num2str(length(ABC)/maxIdx) ...
};
end




% Call the function
% venn(3, 'sets', {'REM', 'NREM', 'Wake'}, 'labels', labels);
venn(3, ...
     'sets', {remString,nremString,wakeString}, ...
     'labels', labels, ...
     'colors', [1 0 0; 0 1 0; 0 0 1], ...   % red, green, blue
     'alpha', 0.4, ...                     % semi-transparent fills
     'labelC', [0 0 0]);                   % label color (optional)
set(gcf, 'Renderer', 'painters');  


colorcode_rem = [104 70 119]./255;
colorcode_wake = [236 30 36]./255;
colorcode_nrem12 = [35 35 67]./255;
colorcode_nrem3 = [116 40 41]./255;

colorcodes(1,:) = colorcode_rem;
colorcodes(2,:) = colorcode_nrem12;
colorcodes(3,:) = colorcode_wake;
colorcodes(4,:) = colorcode_nrem3;
cc = 0;

p = findall(gcf);
for i = 1 : length(p)
    if ~contains(p(i).Type,'rectangle')
        continue
    end
    try
    cc = cc +1;
    p(i).FaceColor = colorcodes(cc,:);      % for example
    p(i).FaceAlpha = 0.4;
    p(i).EdgeColor = [0 0 0];
    catch me
        disp(me.message)
    end
end


if nargin == 5
    text(0,2.75,titleString,'HorizontalAlignment','center','FontSize',20)
end
end
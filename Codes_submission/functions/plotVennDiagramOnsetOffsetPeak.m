function labels = plotVennDiagramOnsetOffsetPeak(onsetIdx,offsetIdx,peakIdx,titleString,maxIdx)
% Define your responsive cell indices
% A = [1, 2, 3, 4, 5, 10, 12]; % Cells responding to condition 1
% B = [3, 4, 5, 6, 7, 12];     % Cells responding to condition 2
% C = [2, 5, 7, 8, 9, 10, 12]; % Cells responding to condition 3
A = onsetIdx;
B = offsetIdx;
C = peakIdx;

% Compute intersections for labels
AB = intersect(A, B);
AC = intersect(A, C);
BC = intersect(B, C);
ABC = intersect(intersect(A, B), C);

% Count unique elements in each category
labels = {num2str(length(setdiff(A, union(B, C)))), ...
    num2str(length(setdiff(B, union(A, C)))), ...
    num2str(length(setdiff(C, union(A, B)))), ...
    num2str(length(AB)), ...
    num2str(length(AC)), ...
    num2str(length(BC)), ...
    num2str(length(ABC))};

if nargin == 5
% Count unique elements in each category
labels = {num2str(length(setdiff(A, union(B, C)))/maxIdx), ...
    num2str(length(setdiff(B, union(A, C)))/maxIdx), ...
    num2str(length(setdiff(C, union(A, B)))/maxIdx), ...
    num2str(length(AB)/maxIdx), ...
    num2str(length(AC)/maxIdx), ...
    num2str(length(BC)/maxIdx), ...
    num2str(length(ABC)/maxIdx)};
end

% Call the function
venn(3, 'sets', {'Onset', 'Offset', 'Peak'}, 'labels', labels);
if nargin ==4
    text(0,2.75,titleString,'HorizontalAlignment','center','FontSize',20)
end
end
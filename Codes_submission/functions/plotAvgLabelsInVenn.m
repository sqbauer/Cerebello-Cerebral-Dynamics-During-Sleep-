function avgCell = plotAvgLabelsInVennWake_REM_NREM(data,titleString)
% Initialize an empty matrix to store valid numeric values
validData = [];

% Loop over all 21 cells
for i = 1:length(data)
    if iscell(data{i}) && isequal(size(data{i}), [1, 7])
        % Convert cell to numeric array
        numericValues = str2double(data{i});
        % Append to validData matrix
        validData = [validData; numericValues];
    end
end

% Compute the average if there are valid entries
if ~isempty(validData)
    avgValues = mean(validData, 1,'omitnan'); % Compute the column-wise mean
    avgCell = num2cell(avgValues);  % Convert back to a 1x7 cell array
    disp('Average 1x7 cell array:')
    disp(avgCell)
else
    disp('No valid 1x7 cell structures found.')
    avgCell = cell(1,7); % Return an empty 1x7 cell if no data is found
end
venn(3, 'sets', {'REM', 'NREM', 'Wake'}, 'labels', avgCell);
if nargin ==2
    text(0,2.75,titleString,'HorizontalAlignment','center','FontSize',20)
end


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

end
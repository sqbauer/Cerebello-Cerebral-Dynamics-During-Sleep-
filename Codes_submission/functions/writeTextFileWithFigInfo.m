function writeTextFileWithFigInfo(figPath)

[figFolder, figName] = fileparts(figPath);
% splitPath = split(figPath,'\');
% figName = splitPath{end};
% figFolder = replace(figPath,figName,'');
textFileName = 'FigInfo.txt';
startingLine = 'FigInfo file automatically created with info on figures in this folder.';
textFilePath = fullfile(figFolder,textFileName);
filename = textFilePath;

% Check if the file exists
if exist(filename, 'file') == 0
    % File doesn't exist, create it
    fileID = fopen(filename, 'w');

    % Add initial content if needed
    fprintf(fileID, [startingLine,'\n']);

    % Close the file
    fclose(fileID);

    disp(['File created: ' filename]);
else
    % File already exists
%     disp(['File already exists: ' filename]);
end

% get the file from which the code is invoked and read the code
activeDoc = matlab.desktop.editor.getActive;
callerScriptPath = activeDoc.Filename;
disp(callerScriptPath)
codeFromScript = fileread(callerScriptPath);
[folderPathCallerScript, name, ext] = fileparts(callerScriptPath);

callerScriptPathEdited = replace(callerScriptPath,'\','|');
textFileWithCodePath = fullfile(figFolder,[name,'.txt']);

%% write the code in a new textfile so you have the original code stored
try
fid = fopen(textFileWithCodePath, 'wt');               % 'wt' = write text mode
if fid == -1
    error('Cannot open file: %s', filePath);
end
fprintf(fid, '%s\n', codeFromScript);
fclose(fid);
catch me
    warning('Could not write code in text file. Reason: ')
    warning(me.message)
end

%% write all the functions needed in a second file
skipStep = 0;
textFileWithFunctionsAndProducts = fullfile(figFolder,['Functions_and_products.txt']);
% Check if file exists
f = dir(textFileWithFunctionsAndProducts);
if ~isempty(f)
    % Get modification time
    modDT = datetime(f.datenum, 'ConvertFrom', 'datenum');
    if datetime('now') - modDT < hours(1)
        disp(['A functions and products file was saved less than an hour ago. Skipping step.']);
        skipStep = 1;
    end
end
if skipStep == 0
    [fList, pList] = matlab.codetools.requiredFilesAndProducts(callerScriptPath); % get list with required functions

try
fid = fopen(textFileWithFunctionsAndProducts, 'wt');               % 'wt' = write text mode
if fid == -1
    error('Cannot open file: %s', textFileWithFunctionsAndProducts);
end
fclose(fid);

fid = fopen(textFileWithFunctionsAndProducts, 'a');
for ifunction = 1:length(fList)
    functionPath = fList{ifunction};
    if contains(functionPath,'MathWorks')
        continue
    end
    [functionFolder, functionName] = fileparts(functionPath);
    codeFromFunction = fileread(functionPath);
%     addLine(char(functionName),textFileWithFunctionsAndProducts);
%     addLine(char(codeFromFunction),textFileWithFunctionsAndProducts);
    fprintf(fid,functionName);
    fprintf(fid,functionPath);
    fprintf(fid,codeFromFunction);
end
fclose(fid);

catch me
    disp('Could not write functions and products in text file. Reason: ')
    disp(me.message)
end
disp(['Created file with funcitons used <', textFileWithFunctionsAndProducts,'>'])
end

%%
% Remove previous text and  add Start line
removeLinesIfAlreadyPresent(textFilePath,figName)
addLine('\n', textFilePath)
addLine(['Start ', figName],textFilePath)
addLine(['Updated on ', char(datetime("NOW"))],textFilePath)
addLine(['Called from script ', callerScriptPathEdited],textFilePath)

% Find all subplots in the current figure
allSubplots = findall(gcf, 'Type', 'axes');

if length(allSubplots) < 2 
% Get xlim and ylim
xLimits = xlim;
yLimits = ylim;

% Get xlabel and ylabel
xLabel = get(get(gca, 'XLabel'), 'String');
yLabel = get(get(gca, 'YLabel'), 'String');

% Display the results
line1 = (['Xlabel: ' xLabel]);
line2 = (['Xlim: ' num2str(xLimits(1)) ' to ' num2str(xLimits(2))]);
line3 = (['Ylabel: ' yLabel]);
if iscategorical(yLimits)
% get yTicks as categorical array
yticks = get(gca,"YTick");

% Convert categorical array to cell array of strings
strCellArray = cellstr(yticks);

% Join cell array elements into a single string with whitespaces
resultString = strjoin(strCellArray, ' ');
    line4 = ['Yticks with categorical values: ', resultString];
else
line4 = (['Ylim: ' num2str(yLimits(1)) ' to ' num2str(yLimits(2))]);
end
addLine(line1,textFilePath)
addLine(line2,textFilePath)
addLine(line3,textFilePath)
addLine(line4,textFilePath)
else



% Iterate through each subplot
for i = 1:length(allSubplots)
    % Set the current subplot
    subplot(allSubplots(i));

    % Get xlim and ylim for the current subplot
    xLimits = xlim;
    yLimits = ylim;
    xLabel = get(get(gca, 'XLabel'), 'String');
    yLabel = get(get(gca, 'YLabel'), 'String');

    % Save the results
    line1 = (['Subplot ' num2str(i) ' - Xlabel: ' xLabel]);
    line2 = (['Subplot ' num2str(i) ' - Xlim: ' num2str(xLimits(1)) ' to ' num2str(xLimits(2))]);
    line3 = (['Subplot ' num2str(i) ' - Ylabel: ' yLabel]);
    if iscategorical(yLimits)
        % get yTicks as categorical array
        yticks = get(gca,"YTick");

        % Convert categorical array to cell array of strings
        strCellArray = cellstr(yticks);

        % Join cell array elements into a single string with whitespaces
        resultString = strjoin(strCellArray, ' ');
        line4 = ['Subplot',num2str(i),'Yticks with categorical values: ', resultString];
    else
    line4 = (['Subplot ' num2str(i) ' - Ylim: ' num2str(yLimits(1)) ' to ' num2str(yLimits(2))]);
    end
    

    addLine(line1,textFilePath)
    addLine(line2,textFilePath)
    addLine(line3,textFilePath)
    addLine(line4,textFilePath)
end
end

allText = getAllTextBoxText;
addLine(allText,textFilePath)

addLine(['End ', figName],textFilePath)
addLine('\n',textFilePath)
removeLinesBetweenMarkers(textFilePath)
removeExtraEmptyLines(textFilePath)



% functions
% functions
% functions
% functions
% functions
% functions
% functions
% functions
% functions
% functions

function addLine(stringToAdd,textFilePath)
% Open the file in append mode ('a')
fileID = fopen(textFilePath, 'a');

% Add a new line to the file
newLine = [stringToAdd,'\n'];
try
fprintf(fileID, newLine);
catch me
    fprintf(fileID, 'Unable to write line. Reason: ');    
    fprintf(fileID, me.message);
end
% Close the file
fclose(fileID);
end
function removeLinesIfAlreadyPresent(textFilePath,figName)
filename = textFilePath;

% Specify the two lines to search for
startLine = ['Start ', figName];
endLine = ['End ', figName];

% Read the entire file into a cell array of strings
fileContent = cell(0, 1);
try
    fileID = fopen(filename, 'r');
    if fileID == -1
        error(['Cannot open file: ' filename]);
    end

    % Read lines into cell array
    while ~feof(fileID)
        fileContent{end+1, 1} = fgetl(fileID);
    end

    fclose(fileID);
catch
    error(['Error reading file: ' filename]);
end

% Find the indices of the start and end markers
startIndex = find(strcmp(fileContent, startLine));
endIndex = find(strcmp(fileContent, endLine))+1;

% Check if both markers are present
if isempty(startIndex) || isempty(endIndex)
%     disp('Start or End marker not found in the file.');
else
    % Delete lines between start and end markers (inclusive)
    fileContent(startIndex:endIndex) = [];

    % Write the modified content back to the file
    try
        fileID = fopen(filename, 'w');
        if fileID == -1
            error(['Cannot open file for writing: ' filename]);
        end

        % Write lines back to the file
        fprintf(fileID, '%s\n', fileContent{:});

        fclose(fileID);

%         disp(['Lines between ' startLine ' and ' endLine ' deleted successfully.']);
    catch
        error(['Error writing to file: ' filename]);
    end
end
end

function removeLinesBetweenMarkers(textFilePath)
    filename = textFilePath;

    % Specify the lines to search for
    startMarker = 'Start';

    % Read the entire file into a cell array of strings
    fileContent = cell(0, 1);
    try
        fileID = fopen(filename, 'r');
        if fileID == -1
            error(['Cannot open file: ' filename]);
        end

        % Read lines into cell array
        while ~feof(fileID)
            fileContent{end+1, 1} = fgetl(fileID);
        end

        fclose(fileID);
    catch
        error(['Error reading file: ' filename]);
    end
%     startingLine = 'FigInfo file automatically created with info on figures in this folder.';

    % Find the index of the line containing the specified marker
    startMarkerIndex = find(contains(fileContent, startingLine));

    % Find the index of the first line starting with 'Start'
    startIndex = find(startsWith(fileContent, startMarker), 1);

    % Check if both markers are present
    if isempty(startMarkerIndex) || isempty(startIndex)
        % Both markers not found in the file.
    else
        % Delete lines between the two markers (inclusive)
        fileContent(startMarkerIndex+1:startIndex-1) = [];

        % Write the modified content back to the file
        try
            fileID = fopen(filename, 'w');
            if fileID == -1
                error(['Cannot open file for writing: ' filename]);
            end

            % Write lines back to the file
            fprintf(fileID, '%s\n', fileContent{:});

            fclose(fileID);

            disp('Lines deleted successfully.');
        catch
            error(['Error writing to file: ' filename]);
        end
    end
end

function removeExtraEmptyLines(textFilePath)
    filename = textFilePath;

    % Read the entire file into a cell array of strings
    fileContent = cell(0, 1);
    try
        fileID = fopen(filename, 'r');
        if fileID == -1
            error(['Cannot open file: ' filename]);
        end

        % Read lines into cell array
        while ~feof(fileID)
            fileContent{end+1, 1} = fgetl(fileID);
        end

        fclose(fileID);
    catch
        error(['Error reading file: ' filename]);
    end

    % Remove consecutive empty lines if more than 3 found
    maxConsecutiveEmptyLines = 3;
    countEmptyLines = 0;
    newFileContent = {};
    
    for i = 1:length(fileContent)
        if isempty(fileContent{i})
            countEmptyLines = countEmptyLines + 1;
            if countEmptyLines <= maxConsecutiveEmptyLines
                newFileContent{end+1} = fileContent{i};
            end
        else
            countEmptyLines = 0;
            newFileContent{end+1} = fileContent{i};
        end
    end

    % Write the modified content back to the file
    try
        fileID = fopen(filename, 'w');
        if fileID == -1
            error(['Cannot open file for writing: ' filename]);
        end

        % Write lines back to the file
        fprintf(fileID, '%s\n', newFileContent{:});

        fclose(fileID);

        disp('Extra empty lines removed successfully.');
    catch
        error(['Error writing to file: ' filename]);
    end
end


end
function textLogFile = toggleSessionLog(folderPath, flag, msgCode)
% folderPath --> location where to save a session_log.txt file
% flag == 1 --> start logging what you display
% flag == 0 --> stop logging what you display
% msgCode --> give unique code if you want to log at multiple places or
% different things. Will overwrite part of this unique code if already
% present


echo off all
warning off 
logFile = fullfile(folderPath, 'session_log.txt');
logFileTemp = replace(logFile,'.txt','_temp.txt');
if isfile(logFileTemp)
    delete(logFileTemp);
end

if isfile(logFile)
    removeLinesIfAlreadyPresent(logFile,msgCode);
end

if ~isfile(logFile)
    fileID = fopen(logFile, 'w'); % Open or create the file for writing
    fprintf(fileID, '' ); % Write a line of text
    fclose(fileID); % Close the file
end

if flag 
    diary(logFileTemp);
    disp(['Start <',num2str(msgCode),'>'])
    disp(['Date and time <',char(datetime),'>'])
else
    disp(['End <',num2str(msgCode),'>'])
    diary off

    if ~isfile(logFile)
        movefile(logFileTemp,logFile)
    else
        removeLinesIfAlreadyPresent(logFile,msgCode)

        textLogFileTemp = fileread(logFileTemp);

        % 1. Open the file for appending (or create if it doesn't exist)
        fid = fopen(logFile, 'a');  % 'a'    = append in text mode

        if fid == -1
            error('Cannot open file for appending.');
        end

        % 2. Append your message (remember newline!)
        fprintf(fid, '%s\n', textLogFileTemp);

        % 3. Close the file
        fclose(fid);
    end
end
pause(0.1);

if isfile(logFileTemp)
    delete(logFileTemp);
end
textLogFile = fileread(logFile);
%%
% removeLinesIfAlreadyPresent(logFile,msgCode)

end

function removeLinesIfAlreadyPresent(textFilePath,msgCode)
filename = textFilePath;

% Specify the two lines to search for
startLine = ['Start <',num2str(msgCode),'>'];
endLine = ['End <',num2str(msgCode),'>'];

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
endIndex = find(strcmp(fileContent, endLine));

% Check if both markers are present
if isempty(startIndex) || isempty(endIndex)
%     disp('Start or End marker not found in the file.');
else
    % Delete lines between start and end markers (inclusive)
    fileContent(startIndex:endIndex) = [];

    % Remove double empty lines
    idxToDel = [];
    for iline = 2:length(fileContent)-1
        if isempty(fileContent{iline-1}) && isempty(fileContent{iline}) && isempty(fileContent{iline+1})
            idxToDel = [idxToDel,iline];
        end
    end
    fileContent(idxToDel) = [];

    % Write the modified content back to the file
    try
        fileID = fopen(filename, 'w');
        if fileID == -1
            error(['Cannot open file for writing: ' filename]);
        end

        % Write lines back to the file
        fprintf(fileID, '%s\n', fileContent{:});

        fclose(fileID);

        disp(['Lines between ' startLine ' and ' endLine ' deleted successfully.']);
    catch
        error(['Error writing to file: ' filename]);
    end
end
%%

end

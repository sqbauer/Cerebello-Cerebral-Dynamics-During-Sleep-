%5 check if two types of events co-occur
function [Output1, Output2] = CompareTwoOutputs(Output1, name1, Output2, name2,intervalToCheck)
% Example
% Output1 = SpindleOutput;
% name1 = 'Spindles';
% Output2 = TwitchOutput;
% name2 = 'Twitches';
% intervalToCheck = 4*fs;

Output2Starts = Output2.idx_start;
fieldName = ['OutputWith',name2];
counter = 0;

for i=1:length(Output1.idx_start)
    idx_to_check = Output1.idx_start(i);
    Output2Starts_temp = Output2Starts;
    Output2Starts_temp(Output2Starts_temp<idx_to_check-intervalToCheck) = [];
    Output2Starts_temp(Output2Starts_temp>idx_to_check+intervalToCheck) = [];
    
    if length(Output2Starts_temp) > 0
        counter = counter +1;
        Output1.(fieldName).idx_start(counter) = Output1.idx_start(i);
        Output1.(fieldName).idx_end(counter) = Output1.idx_end(i);
        Output1.(fieldName).originalIndex(counter) = i;
    end
end

Output1Starts = Output1.idx_start;
fieldName = ['OutputWith',name1];
counter = 0;

for i=1:length(Output2.idx_start)
    idx_to_check = Output2.idx_start(i);
    Output1Starts_temp = Output1Starts;
    Output1Starts_temp(Output1Starts_temp<idx_to_check-intervalToCheck) = [];
    Output1Starts_temp(Output1Starts_temp>idx_to_check+intervalToCheck) = [];
    
    if length(Output1Starts_temp) > 0
        counter = counter +1;
        Output2.(fieldName).idx_start(counter) = Output2.idx_start(i);
        Output2.(fieldName).idx_end(counter) = Output2.idx_end(i);
        Output2.(fieldName).originalIndex(counter) = i;
    end
end
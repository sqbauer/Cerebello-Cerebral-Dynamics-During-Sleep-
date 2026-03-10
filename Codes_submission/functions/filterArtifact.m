function filtered_output = filterArtifact(input_signal,n_std)
% Check the input signal for time points which are n times the standard
% deviation above the mean. If that is true, then cut it off from 1 time
% std above the mean.
% 
% Example code to check the function
% input_signal = rand(10000,1);
% multiplication_signal = ones(size(input_signal));
% multiplication_signal(480:490) = -60:-50;
% multiplication_signal(490:500) = 50:60;
% multiplication_signal(501:511) = flip(50:60);
% input_signal = input_signal.*multiplication_signal;
% 
% 
% filtered_output = filterArtifact(input_signal,5);
% 
% figure(1)
% hold off
% plot(input_signal)
% hold on
% plot(filtered_output)
% yline(n_std)
% yline(1,'.-.')
% 
% xlim([350 650])

if nargin == 1
    n_std = 50;
end

filtered_output = input_signal;
threshold_detection = n_std;
threshold_start_end = 1;

z_score_signal = zscore(input_signal);
abs_z_score_signal = abs(z_score_signal);

logical_vector_above_start_threshold = abs_z_score_signal>threshold_start_end;
logical_vector_above_detection_threshold = abs_z_score_signal>threshold_detection;
heightOfEvents = [];
eventCounter =0;

L = logical_vector_above_start_threshold';
dL = diff([0, L, 0]);             % Compute differences with padding
startIdx = find(dL == 1);         % Indices where sequences start
endIdx = find(dL == -1) - 1;      % Indices where sequences end

for i=1:length(startIdx)
    idxToUse = startIdx(i):endIdx(i);
    if max(logical_vector_above_detection_threshold(idxToUse))  == 1
%         filtered_output(idxToUse) = 0;
        filtered_output(idxToUse) = nan;
    end
end

filtered_output = fillmissing(filtered_output,"linear",'EndValues',0);

end
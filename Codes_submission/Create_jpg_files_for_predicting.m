%% Create cwt data matrix for images
clearvars -except data nn_data


%% Create images from left and right whisker data and store them in the 'Data' folder.
clc
% folderName = 'AlexData';
folderName = 'VGGData_2';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\MATLAB\DL_Data\Predict_REM_vs_NREM';

tic
for ii = 1:length(nn_data)
    sig = real(nn_data(ii).data);
    labels = nn_data(ii).label;
    imageRoot = fullfile(folderPath, folderName);
    im = ind2rgb(im2uint8(rescale(sig)),jet(128));
    imgLoc = fullfile(imageRoot, char(labels));
    imFileName = [(labels), '_', num2str(ii),'.jpg'];
%     imwrite(imresize(im,[227 227]), fullfile(imgLoc, imFileName)); % AlexNet
    imwrite(imresize(im,[224 224]), fullfile(imgLoc, imFileName)); % VGG-19
   disp_string = [num2str(ii/length(nn_data)*100),'% - Time passed: ', num2str(toc)];
   disp(disp_string)
end

%%
figure
ax(1) = subplot(6,1,1);
plot(signal)
ax(2) = subplot(6,1,[2 3 4 5 6]);
imagesc(cwt_data)
caxis([-35 35])
windowSize = 4*data(1).fs;
linkaxes(ax,'x')

% Create a VideoWriter object
v = VideoWriter('my_video2.mp4', 'MPEG-4');
open(v);

% Loop through each time step
for i=windowSize+1:windowSize/10:length(cwt_data)/10-windowSize
    xlim([i i+ windowSize])
    ylim([0 60])
    pause(0.01)
    
    % Capture frame
    frame = getframe(gcf);
    
    % Write frame to video
    writeVideo(v, frame);
end

% Close the VideoWriter object
close(v);

%% Split Time-Frequency representation images into training and test set
clc
rootFolder = folderPath;
rng('default');
allImagesLocations = imageDatastore(strcat(rootFolder,filesep,folderName), 'IncludeSubfolders', true,'LabelSource','foldernames');

[trainingImages, testImages] = splitEachLabel(allImagesLocations, 0.8, 'randomize');


% Balance the training set
numSamplesPerClass = min(countEachLabel(trainingImages).Count);
balancedTrainImages = [];
unique_labels = unique(trainingImages.Labels);
for i = 1:numel(unique_labels)
    % Select random samples from each class
    idx = find(trainingImages.Labels == unique_labels(i));
    idx = idx(randperm(length(idx), numSamplesPerClass));
    if isempty(balancedTrainImages)
        balancedTrainImages = trainingImages.subset(idx);
    else
        categorical_labels = [balancedTrainImages.Labels; trainingImages.subset(idx).Labels];
        balancedTrainImages = [balancedTrainImages.Files;trainingImages.subset(idx).Files];
        
    end
end

% Shuffle the balanced training set
% balancedTrainImages = balancedTrainImages(randperm(length(balancedTrainImages)));
imageDatastoreFromCombined = imageDatastore(balancedTrainImages');
imageDatastoreFromCombined.Labels = categorical_labels;

imageDatastoreFromCombined = imageDatastoreFromCombined.subset(randperm(length(imageDatastoreFromCombined.Files)));
trainingImages = imageDatastoreFromCombined;
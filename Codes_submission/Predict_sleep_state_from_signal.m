%% Check if every epoch of 4 sec the sleep stage can be detected with a K clustering method
clc
clearvars -except data
folderName = 'AlexData';
% folderName = 'VGGData_2';
folderPath = '\\Freenasc\WhiskerStore\Users\staf\MATLAB\DL_Data\Predict_REM_vs_NREM';

length_of_epoch = 4; % in seconds
all_sleep_epochs = [];
counter = 0;
for i=1:length(data)
    disp(num2str(i))
    sleep_scores = data(i).sleep_scores;
    epoch_windowSize = length_of_epoch*data(i).fs;
            % EEG
        eeg = data(i).M1;
        if ~isempty(data(i).ref)
            eeg = eeg-data(i).(data(i).ref);
            %             eeg = filter_staf(eeg,fs,0.5,30,5);
        end

        signal = eeg;

    [cwt_data, f_cwt] = spectrogram_cwt_sb(signal,data(i).fs,[0 30],.1);
    cwt_data = abs(cwt_data);

    for ii = 1:epoch_windowSize:length(sleep_scores)-epoch_windowSize
        idx = ii:ii+epoch_windowSize-2;
        if length(unique(sleep_scores(idx))) > 1
            error('WTF')
        end

        epoch_specs(1) = mean(signal(idx));
        epoch_specs(2) = max(signal(idx));
        epoch_specs(3) = min(signal(idx));
        epoch_specs(4) = std(signal(idx));
        epoch_specs(5) = getStrongestFrequency(signal(idx),data(i).fs);
        epoch_specs(6) = median(signal(idx));
        
        matrix = cwt_data(:,idx);
        


        if contains(string(sleep_scores(idx(1))),'NREM')
        counter = counter +1;
        labels = 'NREM';
        
%         all_sleep_epochs(counter,:) =  signal(idx);
% %         all_sleep_epochs(counter,:) =  epoch_specs;
%         sleep_epoch_score(counter) = categorical("NREM");
        elseif contains(string(sleep_scores(idx(1))),'REM')
        counter = counter +1;
        labels = 'REM';
        
%         all_sleep_epochs(counter,:) =  signal(idx);
% %         all_sleep_epochs(counter,:) =  epoch_specs;
%         sleep_epoch_score(counter) = categorical("REM");
        elseif contains(string(sleep_scores(idx(1))),'Wake')
        counter = counter +1;
        labels = 'Wake';
        
%         all_sleep_epochs(counter,:) =  signal(idx);
% %         all_sleep_epochs(counter,:) =  epoch_specs;
%         sleep_epoch_score(counter) = categorical("REM");
        end

        if ~isempty(labels)
        sig = real(matrix);
        imageRoot = fullfile(folderPath, folderName);
        im = ind2rgb(im2uint8(rescale(sig)),jet(128));
        imgLoc = fullfile(imageRoot, char(labels));
        imFileName = [(labels), '_', num2str(counter),'.jpg'];
            imwrite(imresize(im,[227 227]), fullfile(imgLoc, imFileName)); % AlexNet
%         imwrite(imresize(im,[224 224]), fullfile(imgLoc, imFileName)); % VGG-19
        disp([imFileName,' is created.'])
        end
        labels = [];
    end
end

%% Create datastore
clc
rootFolder = folderPath;
rng('default');
allImagesLocations = imageDatastore(strcat(rootFolder,filesep,folderName), 'IncludeSubfolders', true,'LabelSource','foldernames');

[trainingImages, testImages] = splitEachLabel(allImagesLocations, 0.8, 'randomize');


% Balance the training set
numSamplesPerClass = min(countEachLabel(trainingImages).Count);
balancedTrainImages = [];
unique_labels = unique(trainingImages.Labels);
categorical_labels = [];
for i = 1:numel(unique_labels)
    % Select random samples from each class
    idx = find(trainingImages.Labels == unique_labels(i));
    idx = idx(randperm(length(idx), numSamplesPerClass));
    if isempty(balancedTrainImages)
        balancedTrainImages = trainingImages.subset(idx).Files;
        categorical_labels = trainingImages.subset(idx).Labels;
        imageDatastoreFromCombined = imageDatastore(balancedTrainImages');
        imageDatastoreFromCombined.Labels = categorical_labels;
    else
        categorical_labels = [categorical_labels; trainingImages.subset(idx).Labels];
        balancedTrainImages = [imageDatastoreFromCombined.Files;trainingImages.subset(idx).Files];
        imageDatastoreFromCombined = imageDatastore(balancedTrainImages');
        imageDatastoreFromCombined.Labels = categorical_labels;
    end
end

% Shuffle the balanced training set
% balancedTrainImages = balancedTrainImages(randperm(length(balancedTrainImages)));
% imageDatastoreFromCombined = imageDatastore(balancedTrainImages');
% imageDatastoreFromCombined.Labels = categorical_labels;

imageDatastoreFromCombined = imageDatastoreFromCombined.subset(randperm(length(imageDatastoreFromCombined.Files)));
trainingImages = imageDatastoreFromCombined;

%% Suppose your data matrix is stored in 'data_matrix' and your categorical
% variable is stored in 'categories'
data_matrix = all_sleep_epochs;
categories_to_check = sleep_epoch_score;

% Your clustering method (e.g., k-means)
k = 2; % number of clusters
[idx, centroids] = kmeans(data_matrix, k);

figure(1)
subplot(1,2,1)
pie(sleep_epoch_score(idx==1))
title('Cluster 1')

subplot(1,2,2)
pie(sleep_epoch_score(idx==2))
title('Cluster 2')

%%
% Load your data and categories here...
% For demonstration, let's assume you already have your data loaded as 'data_matrix'
% and your categories loaded as 'categories'.

% Split the data into training and testing sets (e.g., 80% training, 20% testing)
cv = cvpartition(length(categories_to_check), 'HoldOut', 0.2);
trainIdx = training(cv);
testIdx = test(cv);

X_train = data_matrix(trainIdx,:);
y_train = categories_to_check(trainIdx);
X_test = data_matrix(testIdx,:);
y_test = categories_to_check(testIdx);

% Make sure the categories are evenly represented in the training set
unique_y = unique(y_train);
for cat = 1:length(unique_y)
    num_of_cat(cat) = sum(y_train==unique_y(cat)); 
end
num_of_obs_per_cat =min(num_of_cat);
idx_to_use = [];
for cat = 1:length(unique_y)
    idx_of_cat = find(y_train == unique_y(cat));
    idx_to_use = [idx_to_use idx_of_cat(1:num_of_obs_per_cat)];
end
idx_to_use = idx_to_use(randperm(length(idx_to_use)));
X_train = X_train(idx_to_use,:);
y_train = y_train(idx_to_use);

% Train a Support Vector Machine (SVM) classifier
SVMModel = fitcecoc(X_train, y_train);

% Predict categories for the test data
predicted_categories = predict(SVMModel, X_test);

% Calculate accuracy
accuracy = sum(predicted_categories == y_test') / length(y_test);

disp(['Accuracy of SVM classifier: ', num2str(accuracy)]);

%% Learn a DL model to predict based on 4 sec epochs of the CWT 
clearvars -except data nn_data
Create_jpg_files_for_predicting.m;
%%
%% Load Network
% Load and set pre-trained network AlexNet
clc
% load('alexnet.mat');
alex = alexnet;
numberOfClasses = 3; 
layers = alex.Layers;
layers(23) = fullyConnectedLayer(numberOfClasses);
layers(25) = classificationLayer;

% % Load and set pre-trained network VGG-19
% clc
% net = vgg19();
% numberOfClasses = 2; 
% layers = net.Layers;
% layers(45) = fullyConnectedLayer(numberOfClasses);
% layers(47) = classificationLayer;


%% Training options
folderName
ilr = 0.0001; % initial learn rate
mxEpochs = 50;
mbSize = 25;
opts = trainingOptions('sgdm','InitialLearnRate', ilr, ...
    'ExecutionEnvironment','gpu', ...
    'MaxEpochs', mxEpochs,...
    'MiniBatchSize',mbSize,...
    'Plots','training-progress');
% Train the pre-trained network
triningImages.ReadFcn = @readFunctionTrain;
myNet_2 = trainNetwork(trainingImages, layers, opts);
folderName


%% Evaluate the Trained Model
clc
% testImages.ReadFcn = @readFunctionTrain;
predictedLabels = classify(myNet_2, testImages,'ExecutionEnvironment','gpu');
accuracy = mean(predictedLabels == testImages.Labels)

[confmat, order] = confusionmat(testImages.Labels, predictedLabels);
figure
heatmap(order, order, confmat);
title('Confusion Matrix')
ylabel('True value')
xlabel('Predicted value')









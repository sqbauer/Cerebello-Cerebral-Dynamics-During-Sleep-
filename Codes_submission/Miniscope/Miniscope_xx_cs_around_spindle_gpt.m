%% Optimized MATLAB Code for Miniscope Analysis
% Profiling and memory optimization applied to improve performance.

tic
clearvars

% Load required data selectively
matObj = matfile('\\freenasc\whiskerstore\Users\staf\MATLAB\DataSets\Cathrin_data\MiniScope\Struct_29_blocks.mat');
data = matObj.data;
data(1:11) = []; % Trim unnecessary sections
data(5:18) = [];

toc

%% Display REM/NREM Distribution
figureHandles = gobjects(1, length(data)); % Preallocate
for i = 1:length(data)
    figureHandles(i) = figure('Name', ['Data Index: ', num2str(i)]);
    pie(data(i).sleep_scores_new);
end

%% Main Processing Loop
clc
folderPaths = { ...
    'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_spindle', ...
    'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\CS_around_twitch' ...
};

numRand = 100;
n_sec = 2;
for run = 1:2
    folderPath = folderPaths{run};
    for i = 1:length(data)
        disp(num2str(i))
        try
            % Extract data and preprocess
            [mc, emg, C_all, fs] = getDataFromMiniscope(data, i);
            if isempty(emg), continue; end

            mc_filtered = filter_staf(fillmissing(mc, "nearest"), fs, 9, 16, 5);
            mc = makeSleepSignalClean(mc, data(i).sleep_scores);
            sleep_scores = data(i).sleep_scores_new;

            % Extract Spindle or Twitch Events
            if run == 1
                SpindleOutput = ExtractSpindleEvents(mc, fs);
            else
                SpindleOutput = ExtractTwitchesFromEMG(emg, fs, 0.1, 5);
            end

            % Preallocate counters and structures
            nrem_counter = 0;
            rem_counter = 0;
            SpindleOutputNREM = struct();
            SpindleOutputREM = struct();

            % Process Events
            fn = fieldnames(SpindleOutput);
            for is = 1:length(SpindleOutput.idx_start)
                sleep_scores_temp = sleep_scores(SpindleOutput.idx_event{is});
                sleep_scores_temp = strrep(sleep_scores_temp, 'NREM1', 'NREM');
                sleep_scores_temp = strrep(sleep_scores_temp, 'NREM2', 'NREM');
                sleep_scores_temp = strrep(sleep_scores_temp, 'NREM3', 'NREM');

                if length(unique(sleep_scores_temp)) == 1
                    category = string(sleep_scores_temp(1));
                    if contains(category, 'NREM')
                        nrem_counter = nrem_counter + 1;
                        outputStruct = SpindleOutputNREM;
                        counter = nrem_counter;
                    else
                        rem_counter = rem_counter + 1;
                        outputStruct = SpindleOutputREM;
                        counter = rem_counter;
                    end

                    for ifn = 1:length(fn)
                        fieldData = SpindleOutput.(fn{ifn});
                        if length(fieldData) == length(SpindleOutput.idx_start)
                            try
                                outputStruct.(fn{ifn})(counter) = fieldData{is};
                            catch
                                outputStruct.(fn{ifn})(counter) = fieldData(is);
                            end
                        end
                    end
                end
            end

            % PSTH Calculations
            spindleOnset = SpindleOutput.idx_start;
            spindleOffset = SpindleOutput.idx_end;
            spindlePeak = SpindleOutput.idxPeakOfEvents;
            tv = createtimevector(mc, fs);

            PSTH_conv_start = nan(size(C_all, 1), 301);
            PSTH_conv_end = nan(size(C_all, 1), 301);
            PSTH_conv_peak = nan(size(C_all, 1), 301);

            for ic = 1:size(C_all, 1)
                disp(['Processing Cell: ', num2str(ic)]);
                C_temp = C_all(ic, :);
                [pks, idx] = findpeaks(C_temp, "MinPeakHeight", 2);
                
                PSTH_conv_start(ic, :) = peth_plot_with_randomize(spindleOnset', idx', n_sec * fs, 0, 1, rand(1, 3), numRand);
                PSTH_conv_end(ic, :) = peth_plot_with_randomize(spindleOffset', idx', n_sec * fs, 0, 1, rand(1, 3), numRand);
                PSTH_conv_peak(ic, :) = peth_plot_with_randomize(spindlePeak', idx', n_sec * fs, 0, 1, rand(1, 3), numRand);
            end

            % Plot and Save Results
            sortAndSaveFigures(tv, mc, mc_filtered, SpindleOutput, folderPath, data(i).abfFile);
        catch ME
            disp(['Error in data index ', num2str(i), ': ', ME.message]);
        end
    end
end

%% Helper Functions
function sortAndSaveFigures(tv, mc, mc_filtered, SpindleOutput, folderPath, abfFile)
    figure;
    subplot(2, 1, 1);
    plot(tv, mc);
    title('Raw Signal');
    subplot(2, 1, 2);
    plot(tv, mc_filtered);
    title('Filtered Signal');
    MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath, [abfFile, '_signals']));

    % Spindle Thresholds
    figure;
    plot(tv, SpindleOutput.amplitude_signal_for_threshold);
    title('Amplitude Thresholds');
    MakeSuitableForIllustratorAndSaveFigure(fullfile(folderPath, [abfFile, '_thresholds']));
end

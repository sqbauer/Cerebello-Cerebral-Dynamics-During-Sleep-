load('\\Freenasc\WhiskerStore\Users\staf\MATLAB\DataSets\Cathrin_data\Workspaces\Mini_workspace_ripple_detection_example.mat')
%%
save_fig = 0;
figure(1)
ax(1) = subplot(2,1,1);
hold off
plot(tv,hip)
hold on

ax(2) = subplot(2,1,2);
hold off
plot(tv,ripple_filtered)
hold on
plot(tv,RippleHipOutput.amplitude_signal_for_threshold)
linkaxes(ax,'x')
yline(RippleHipOutput.threshold_detection,'-.r')
yline(RippleHipOutput.threshold_start_end,'-.b')

i = 43;
xlim_1 = tv(RippleHipOutput.idx_start(i))-.2;
xlim_2 = tv(RippleHipOutput.idx_start(i))+.2;
xlim([xlim_1 xlim_2])

% for i=1:length(RippleHipOutput.idx_start)
% % i = 6;
% xlim_1 = tv(RippleHipOutput.idx_start(i))-.2;
% xlim_2 = tv(RippleHipOutput.idx_end(i))+.2;
% xlim([xlim_1 xlim_2])
% input_ans = input(['Current number <',num2str(i),'> | next = 1 | stop = 2']);
% if input_ans == 2
%     break
% end
% end


folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Example_ripple_detection';
figName = 'Ripple_detection_example';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

%%

flim = [0 250];
stepsize = 0.1;
resampleFactorClean = 2;
fsD = fs/resampleFactorClean;
hipDownSampled = resample(hip,1,resampleFactorClean);
tvDownSampled = createtimevector(hipDownSampled,fsD);
idxToUse = round(xlim_1*fsD)-(50*fsD):round(xlim_1*fsD)+(50*fsD);
hipDownSampled = hipDownSampled(idxToUse);
tvDownSampled = tvDownSampled(idxToUse);

[cwt_data, f_cwt, cwt_data_raw, f_cwt_raw] = spectrogram_cwt_sb(hipDownSampled, fsD, flim, stepsize);


figure
imagesc(cwt_data,xData=tvDownSampled,YData=f_cwt)
xlim([xlim_1 xlim_2])
clim([0 1])

folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Example_ripple_detection';
figName = 'Ripple_detection_example_spectrogram';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath,save_fig);

RippleHip_start_times = [1, 3, 45, 5]
[snippets_wcoh,xx] = ExtractSnippetAroundEvent(RippleHip_start_times,cwt_data,tvDownSampled,.5*fsD);  



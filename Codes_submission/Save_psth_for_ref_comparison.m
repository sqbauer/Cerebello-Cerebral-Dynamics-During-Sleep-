folderPath = '\\Freenasc\WhiskerStore\Users\staf\Sleep_project_Cathrin\Paper_submission\Figures\Coh_around_REM_twitch';

figure
plotmeanandsem(mean_psth_line_spindle_m1_ref,xvector,rand_color(2,:));
figName = 'spindle_m1_ref';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

figure
plotmeanandsem(mean_psth_line_spindle_cb_ref,xvector,rand_color(2,:));
figName = 'spindle_cb_ref';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

figure
plotmeanandsem(mean_psth_line_spindle_hip_ref,xvector,rand_color(2,:));
figName = 'spindle_hip_ref';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

%
figure
plotmeanandsem(mean_psth_line_spindle_m1_cb,xvector,rand_color(2,:));
figName = 'spindle_m1_cb';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

figure
plotmeanandsem(mean_psth_line_spindle_m1_hip,xvector,rand_color(2,:));
figName = 'spindle_m1_hip';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

figure
plotmeanandsem(mean_psth_line_spindle_cb_hip,xvector,rand_color(2,:));
figName = 'spindle_cb_hip';
figPath = fullfile(folderPath,figName);
MakeSuitableForIllustratorAndSaveFigure(figPath);

% %
% figure
% plotmeanandsem(mean_psth_line_twitch_spindle_cb,xvector,rand_color(2,:));
% figName = 'twitch_spindle_m1';
% figPath = fullfile(folderPath,figName);
% MakeSuitableForIllustratorAndSaveFigure(figPath);

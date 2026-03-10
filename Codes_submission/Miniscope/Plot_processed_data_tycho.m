clear
% data = load('\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\structures_processed_CaImagingData_3Nov2020.mat');
data = load('\\Freenasc\WhiskerStore\Users\staf\DataTychoSleep\22Sep2020_0103_TrigCaTransientsOffEMG.mat');

wake = data.Wakes;
nrem1 = data.NREM1s;
nrem2 = data.NREM2s;
nrem3 = data.NREM3s;
rem = data.REMs;
%%
close all
figure; plotmeanandsem(wake); ylim([-0.2 1.2])
figure; plotmeanandsem(nrem1); ylim([-0.2 1.2])
figure; plotmeanandsem(nrem2); ylim([-0.2 1.2])
figure; plotmeanandsem(nrem3); ylim([-0.2 1.2])
figure; plotmeanandsem(rem); ylim([-0.2 1.2])




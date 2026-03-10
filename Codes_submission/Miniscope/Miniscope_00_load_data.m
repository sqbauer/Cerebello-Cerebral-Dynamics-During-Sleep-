%% Miniscope analysis
% Steps to take:
% 1. Load data
% 2. Perform drift correction using NoRMCOrre 
% 3. Extract signals using CNMF-E
% 4. Perform analysis


clearvars -except data

mainFolder = 'F:\Miniscope sleep\Miniscope with EEG data';

abfPath = 'F:\Miniscope sleep\Miniscope with EEG data + Ca Imaging\17314004.abf';
aa = Catabfload(abfPath);
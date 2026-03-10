function startfresh
% clear
close all
clc

addpath(genpath("\\Freenasc\WhiskerStore\Users\staf\MATLAB\Codes\"))

try
ss = get(0, 'ScreenSize');         % [left, bottom, width, height] of screen
figW = 560;  figH = 420;           % define your desired figure size
left = (ss(3) - figW) / 2;         % horizontally center
bottom = 200;                       % minimal vertical offset from bottom
set(groot, 'DefaultFigureUnits', 'pixels', ...
           'DefaultFigurePosition', [left, bottom, figW, figH]);
catch me
    warning(me.message)
end

end
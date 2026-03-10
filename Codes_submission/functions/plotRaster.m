function varargout = plotRaster(timings, varargin)
%% PLOTRASTER plots the prepared timings as raster over several trials 
%       HAXES = rasterPlot(TIMINGS) creates a new axes, returns the axes handles in HAXES
%       and plots the TIMINGS as a raster plot, where TIMINGS is a matrix 
%       with each row defining the timings of each trial. Note: The timings of
%       each trial must be measured from onset of the individual trials 
%       HAXES = rasterPlot(TIMINGS, AXES) plots the raster in the specified AXES
%
%   Example: 
%       timings = [1 2 0; 3 0.5 1.5; 0 0 2.5];  % three epoches
%       axHand = axes;                          % new axes
%       rasterPlot(timings, axes)
%
%   Note: 
%       You can always use 'aRast = data.plotRaster(settings)' to plot a
%       PSTH or PSPH with corresponding raster plot
%
%   See also: 
%       calcFrequencies calcSineFit calcHistoFreq calcSpikes calcSpikeShapes
%       calcSineValues plotISI plotPSPH plotPSTH plotTrigHist
%
%   Author: Kai Voges (k.voges@neurasmus.com)
%
%   Copyright 2010-2013 Kai Voges
%
%   Version 1.09
%

if nargin == 2
    axHand = varargin{1};
    color = 'k';
elseif nargin == 3
    axHand = varargin{1};
    color = varargin{2};
else
    figure;
    axHand = axes;
    color = 'k';
end

% number of trials
numEpo = length(timings(1, :));

% doesn't work with 2 epochs, because of line function <- should
% work now
if length(timings(:,1)) <= 2
     timings(3,:) = nan;
end

% y position of the trials in the axes
y = ones(numEpo, 2);
y(:,1) = (0:1:numEpo-1)+0.2;
y(:,2) = (1:1:numEpo)-0.2;

hold on
for i = 1:numEpo; 
        hL = line([timings(:,i) timings(:,i)], [y(i,1) y(i,2)]);
        % if timings would also contain the marker codes, it would be
        % possible to color the the raster plot according to SpikeTrains
        % color scheme
        set(hL, 'Parent', axHand,...
        'Color', color)
end
hold off

varargout{1} = axHand;


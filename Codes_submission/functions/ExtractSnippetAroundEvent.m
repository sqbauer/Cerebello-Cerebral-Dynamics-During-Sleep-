function [snippets,xvector] = ExtractSnippetAroundEvent(events,data,time_vector,size_of_snippet)
% Extract snippets around event. Like the whisker behaviour around the
% complex spikes or the respiration around the air puffs.

if min(size(data)) == 1
    vector_of_interest = data;
    datatype = 1;
else
    matrix_of_interest = data;
    datatype = 2;
end
fs = round(1/mean(diff(time_vector)));
xvector = -(size_of_snippet/(2*fs)):1/fs:(size_of_snippet/(2*fs));
snippets = [];
if length(events) == 0
    return
end

if datatype == 1
    if length(vector_of_interest) == length(time_vector)

    else
        error('vector_of_interest and time_vector should be of similar length')
    end

%     for i=1:length(events)
%         [~, idx_per_event(i)] = min(abs(time_vector-events(i)));
%     end
%     fs = 1/mean(diff(time_vector));
%     idx_per_event = round(events*fs);
    idx_per_event = knnsearch(time_vector(:), events(:));



    parfor i=1:length(idx_per_event)
        try
            idx_start = idx_per_event(i)-round((size_of_snippet/2));
            idx_end = idx_per_event(i)+round((size_of_snippet/2));
            time_window_of_interest = idx_start:idx_end;
            snippets(i,:) = vector_of_interest(time_window_of_interest);
        catch ME
%                     disp(ME.message)
            snippets(i,:) = nan(size(time_window_of_interest));
        end
    end
end

if datatype ==2
    if size(matrix_of_interest,2) == length(time_vector)

    else
        error('matrix_of_interest and time_vector should be of similar length')
    end

    for i=1:length(events)
        [~, idx_per_event(i)] = min(abs(time_vector-events(i)));
    end

    for i=1:length(idx_per_event)
        try
            idx_start = idx_per_event(i)-round((size_of_snippet/2));
            idx_end = idx_per_event(i)+round((size_of_snippet/2));
            time_window_of_interest = idx_start:idx_end;
            snippets{i} = matrix_of_interest(:,time_window_of_interest);
        catch ME
            %         disp(ME.message)
            snippets{i} = [];
        end
    end
end


end

% function [snippets, tRel, idxEvent] = ExtractSnippetAroundEvent(events, data, timeVec, windowSamples, varargin)
% %EXTRACTSNIPPETAROUNDEVENT Extract time-locked snippets around events.
% %
% %   [snippets, tRel, idxEvent] = ExtractSnippetAroundEvent(events, data, timeVec, windowSamples)
% %
% %   Inputs
% %   ------
% %   events        : [nEvents x 1] event times in seconds (same timebase as timeVec)
% %   data          : [1 x nTime] or [nChannels x nTime] signal(s)
% %   timeVec       : [1 x nTime] time stamps in seconds, monotonically increasing
% %   windowSamples : scalar integer, total window length in samples (approx),
% %                   enforced to odd length as (2*half+1).
% %
% %   Name-value options
% %   ------------------
% %   'UseParallel' : logical (default false). If true, uses parfor for vector input.
% %   'Fs'          : scalar. If provided, overrides sampling rate estimation.
% %
% %   Outputs
% %   -------
% %   snippets : vector input  -> [nEvents x nSamples]
% %              matrix input  -> [nEvents x nSamples x nChannels]
% %              Out-of-bounds samples are NaN-padded.
% %   tRel     : [1 x nSamples] relative time vector (seconds), centered at 0
% %   idxEvent : [nEvents x 1] nearest sample index in timeVec for each event
% %
% %   Notes
% %   -----
% %   - This function is toolbox-free (does not require knnsearch).
% %   - Assumes uniform sampling; Fs is estimated from median(diff(timeVec)).
% %
% %   Author: Staf Bauer, Erasmus MC, Neuroscience Department, Chris de Zeeuws' lab
% %   GitHub: <repo url>
% %
% %   Example
% %   -------
% %   % Vector signal
% %   [snip, tRel] = ExtractSnippetAroundEvent(evTimes, lfp, t, 501);
% %   plot(tRel, mean(snip,1,'omitnan'));
% %
% 
% % -------------------------- Parse + validate -----------------------------
% p = inputParser;
% p.FunctionName = mfilename;
% 
% addRequired(p, 'events', @(x) isnumeric(x) && isvector(x));
% addRequired(p, 'data',   @(x) isnumeric(x) && (isvector(x) || ismatrix(x)));
% addRequired(p, 'timeVec',@(x) isnumeric(x) && isvector(x));
% addRequired(p, 'windowSamples', @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0);
% 
% addParameter(p, 'UseParallel', false, @(x) islogical(x) && isscalar(x));
% addParameter(p, 'Fs', [], @(x) isempty(x) || (isnumeric(x) && isscalar(x) && isfinite(x) && x > 0));
% parse(p, events, data, timeVec, windowSamples, varargin{:});
% 
% events = p.Results.events(:);
% timeVec = p.Results.timeVec(:);
% useParallel = p.Results.UseParallel;
% 
% % Basic sanity
% if isempty(events)
%     snippets = [];
%     tRel = [];
%     idxEvent = [];
%     return;
% end
% if numel(timeVec) ~= size(data,2) && ~(isvector(data) && numel(data)==numel(timeVec))
%     error('Data and timeVec must have matching time dimension (columns).');
% end
% if any(diff(timeVec) <= 0)
%     error('timeVec must be strictly increasing.');
% end
% 
% % Force odd window length: nSamples = 2*half + 1
% half = floor(windowSamples/2);
% nSamples = 2*half + 1;
% 
% % Sampling rate
% if isempty(p.Results.Fs)
%     dt = median(diff(timeVec));
%     Fs = 1/dt;
% else
%     Fs = p.Results.Fs;
% end
% tRel = (-half:half) / Fs; % relative time (s)
% 
% % Standardize data shape: [nChannels x nTime]
% if isvector(data)
%     data = data(:).';          % [1 x nTime]
% else
%     % assume [nChannels x nTime] already (as your convention)
%     % if someone gave [nTime x nChannels], they deserve an error unless you want to support it
%     if size(data,2) ~= numel(timeVec)
%         error('For matrix input, data must be [nChannels x nTime] to match timeVec.');
%     end
% end
% nCh = size(data,1);
% nT  = size(data,2);
% nEv = numel(events);
% 
% % --------------------- Map events to nearest indices ---------------------
% % Toolbox-free nearest index: interpolate time->index then clamp and refine.
% idxFloat = interp1(timeVec, (1:nT)', events, 'linear', 'extrap');
% idxEvent = round(idxFloat);
% idxEvent = max(1, min(nT, idxEvent));
% 
% % Optional local refinement: ensure true nearest within +/-1 sample
% % (interp1+round is usually enough; this makes it exact)
% for i = 1:nEv
%     k = idxEvent(i);
%     cand = unique(max(1,min(nT,[k-1 k k+1])));
%     [~, j] = min(abs(timeVec(cand) - events(i)));
%     idxEvent(i) = cand(j);
% end
% 
% % -------------------------- Extract snippets -----------------------------
% % Output: [nEvents x nSamples x nChannels]
% snippets = nan(nEv, nSamples, nCh, 'like', data);
% 
% % Precompute relative indices once
% relIdx = -half:half;
% 
% if nCh == 1
%     % Vector case: optionally parallelize
%     if useParallel
%         parfor i = 1:nEv
%             idx = idxEvent(i) + relIdx;
%             good = (idx >= 1) & (idx <= nT);
%             tmp = nan(1, nSamples, 'like', data);
%             tmp(good) = data(1, idx(good));
%             snippets(i,:,1) = tmp;
%         end
%     else
%         for i = 1:nEv
%             idx = idxEvent(i) + relIdx;
%             good = (idx >= 1) & (idx <= nT);
%             tmp = nan(1, nSamples, 'like', data);
%             tmp(good) = data(1, idx(good));
%             snippets(i,:,1) = tmp;
%         end
%     end
% 
%     % For backwards convenience: return [nEvents x nSamples] for vector input
%     snippets = snippets(:,:,1);
% 
% else
%     % Multi-channel case (deterministic loop; parallelizing this is often not worth it)
%     for i = 1:nEv
%         idx = idxEvent(i) + relIdx;
%         good = (idx >= 1) & (idx <= nT);
%         tmp = nan(nSamples, nCh, 'like', data); % [nSamples x nCh]
%         tmp(good,:) = data(:, idx(good)).';     % transpose to [nSamples x nCh]
%         snippets(i,:,:) = permute(tmp, [3 1 2]); % -> [1 x nSamples x nCh]
%     end
% end
% 
% end

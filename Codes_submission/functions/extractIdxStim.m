function idx_stim = extractIdxStim(stim,threshold_value)
if nargin == 1
    threshold_value = 2;
end
idx_stim = [];
for i=2:length(stim)
   if stim(i)>threshold_value && stim(i-1) <threshold_value
        idx_stim = [idx_stim,i];
   end
end
end
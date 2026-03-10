function [wcoh_data,f_cwt,coi,wtx,wty,wcoh_data_raw,wcs] = wcoherence_staf(x,y,fs,flim,stepsize)


[wcoh_data_raw,wcs,f_wcoh_raw,coi,wtx,wty] = wcoherence(x,y,fs,'FrequencyLimits',flim);
%%
wcoh_data_raw = abs(wcoh_data_raw);
f_cwt = flim(1):stepsize:flim(2);
wcoh_data = zeros(length(f_cwt),size(wcoh_data_raw,2));
for ii=1:size(wcoh_data,2)
    wcoh_data(:,ii) = interp1(f_wcoh_raw,wcoh_data_raw(:,ii),f_cwt);
end

end

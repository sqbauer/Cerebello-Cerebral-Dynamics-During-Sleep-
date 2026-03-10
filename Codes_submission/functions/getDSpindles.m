function [dspindle_onsets, dspindle_offsets, single_spindle_onset, single_spindle_offset] = getDSpindles(spindle_onset,spindle_offset,cbspindle_onset,cbspindle_offset,tv) 
logical_spindle_vector = zeros(1,length(tv));
logical_cbspindle_vector = zeros(1,length(tv));
logical_dspindle_vector = zeros(1,length(tv));
dspindle_onsets = [];
dspindle_offsets = [];
for i=1:length(spindle_onset)
    idx_start = spindle_onset(i);
    idx_end = spindle_offset(i);

    logical_spindle_vector(idx_start:idx_end) = 1;
end

for i=1:length(cbspindle_onset)
    idx_start = cbspindle_onset(i);
    idx_end = cbspindle_offset(i);

    logical_cbspindle_vector(idx_start:idx_end) = 1;
end

logical_dspindle_vector = logical_spindle_vector + logical_cbspindle_vector;
[Ypk,Xpk,Wpk,Ppk] = findpeaks(logical_dspindle_vector,"MinPeakHeight",1.5);
% findpeaks(logical_dspindle_vector,'MinPeakProminence',2,'Annotate','extents')
for i=1:length(Xpk) 
    idx_peak = Xpk(i);
    idx_start = [];
    idx_end = [];
    min_counter = 0;
    plus_counter = 0;

    while isempty(idx_start) 
        min_counter = min_counter + 1;
        if logical_dspindle_vector(idx_peak-min_counter) == 0
            idx_start = idx_peak-min_counter + 1;
        end
    end

    while isempty(idx_end) 
        plus_counter = plus_counter  +100;
        if logical_dspindle_vector(idx_peak+plus_counter) == 0
            idx_end = idx_peak+plus_counter - 1;
        end
    end
    dspindle_onsets = [dspindle_onsets,idx_start];
    dspindle_offsets = [dspindle_offsets,idx_end];
end
    



%%
% figure,
% plot(logical_dspindle_vector)
% xline(dspindle_onsets,'r')
% xline(dspindle_offsets,'g')

end
%% investigate the phase locking of events
function [phase_values, no, xo] = phaseLockingEvents(events,input_signal,fs,FLIM_Lower, FLIM_upper,in_plot)

filtered_signal = filter_staf(input_signal,fs,FLIM_Lower,FLIM_upper,5);
phase_transform = angle(hilbert(filtered_signal));
idx_events = round(events.*fs);
phase_values = phase_transform(idx_events);
x_plot = -pi:(2*pi)/16:pi;
[no, xo] = hist(phase_values,x_plot);

if in_plot == 1
    polarplot_sb(no)
end

end
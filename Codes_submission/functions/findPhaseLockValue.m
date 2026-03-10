function phaseLockValue = findPhaseLockValue(events, signal, fs, frequencyBand)
    % Check and handle missing values in the signal
    if length(find(isnan(signal))) > 0
        signal = fillmissing(signal, 'constant', 0);
    end
    
    % Filter the signal in the specified frequency band
    signal_filtered = filter_staf(signal, fs, frequencyBand(1), frequencyBand(2), 4);

    % Calculate the Phase Locking Value
    phaseLockValue = calculate_plv(signal_filtered, events, fs);
end

function plv = calculate_plv(signal, event_times, fs)
    % Calculate Phase Locking Value (PLV) between a signal and discrete events.
    %
    % Parameters:
    % - signal: 1D array of the signal
    % - event_times: 1D array of event times (in seconds)
    % - fs: Sampling frequency of the signal (in Hz)
    %
    % Returns:
    % - plv: Phase Locking Value

    % Compute the analytic signal to get the instantaneous phase
    analytic_signal = hilbert(signal);
    instantaneous_phase = angle(analytic_signal);
    
    % Convert event times to sample indices
    event_indices = round(event_times .* fs);
    
    % Ensure event indices are within the bounds of the signal
    event_indices(event_indices < 1 | event_indices > length(signal)) = [];
    
    % Extract phases at event times
    event_phases = instantaneous_phase(event_indices);
    
    % Calculate PLV
    plv = abs(mean(exp(1i * event_phases)));
end

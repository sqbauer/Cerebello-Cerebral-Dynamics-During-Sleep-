function [frequencies, powerSpectrum] = calculatePowerSpectrum(signal, Fs)
    % Calculate Power Spectrum for a given signal
    %
    % Parameters:
    % signal: Input signal (1D array)
    % Fs: Sampling frequency (Hz)
    %
    % Outputs:
    % frequencies: Frequency values (0 to 50 Hz with step size of 0.1 Hz)
    % powerSpectrum: Power spectral density corresponding to frequencies

    % Define desired frequency range and resolution
    fMin = 0;     % Minimum frequency (Hz)
    fMax = 450;    % Maximum frequency (Hz)
    fStep = 0.1;  % Frequency step size (Hz)
    frequencies = fMin:fStep:fMax;

    % Calculate the Power Spectrum
    nfft = 2^nextpow2(length(signal));  % Next power of 2 for FFT length
    fftResult = fft(signal, nfft);     % Compute FFT
    psd = (abs(fftResult).^2) / (length(signal) * Fs); % Power spectral density
    psd = psd(1:nfft/2+1);              % One-sided spectrum
    freqAxis = (0:(nfft/2)) * (Fs / nfft); % Frequency axis

    % Interpolate PSD to match desired frequencies
    powerSpectrum = interp1(freqAxis, psd, frequencies, 'linear', 0);
end

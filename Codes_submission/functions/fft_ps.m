function [fft_ps, f] = fft_ps(input_signal_y,input_signal_x,in_plot,fs)
if in_plot == 1
figure
subplot(2,1,1);                         % Plot and label it in upper half of figure window
plot(input_signal_x,input_signal_y);
title('Signal')
xlabel('time, t')
end

fy=fft(input_signal_y);                 % Compute Fourier transform
sy=fy .* conj(fy);                      % Multiply by complex conjugate
plotrange=1:length(fy)/2;               % Define plotrange as half length of y
fft_ps=real(sy(plotrange));             % ps = power spectrum
f=(plotrange-1)./range(input_signal_x); % Create frequency axis (reciprocal of t)


% n = length(input_signal_x);         % number of samples
% f = (0:n-1)*(fs/n);                 % frequency range
% power = abs(fy).^2/n;               % power of the DFT
% fft_ps = power;
% 
% plot(f,power)
% xlabel('Frequency')
% ylabel('Power')


if in_plot ==1
subplot(2,1,2);                         % Plot and label it in lower half of figure window
plot(f,fft_ps)
hold on
plot(f,smooth(fft_ps))
title('Power spectrum')
xlabel('frequency, f')
end
end
function time_vector = createtimevector(input_signal,fs)
time_vector = 0:length(input_signal)-1;
time_vector = time_vector./fs;
end
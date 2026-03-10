function CV2 = cv2(input_signal)
diff_signal = diff(input_signal);
CV2 = zeros(1,length(input_signal));

for ii=2:length(diff_signal)-1
     CV2(ii) = (2*abs(diff_signal(ii+1)-diff_signal(ii-1)))/(diff_signal(ii+1)+diff_signal(ii-1)); 
     if isnan(CV2(ii))
        CV2(ii) = nan;
     end
end
CV2(1) = nan;
CV2(end) = nan;
end
function angle = convertEdgesToAngle(EDGES,idx)
% EDGES are the edges of the phases to be considered. 
% The assumption that is made is that EDGES is from -pi to pi and contains
% 0. So the EDGES must be uneven in length.
% The output 'angle' is text

length_EDGES = length(EDGES);
half_length_EDGES = (length_EDGES-1)/2;
zero_idx = find(EDGES==0);
diff_idx_to_zero_idx = abs(zero_idx-idx);

if idx < half_length_EDGES +1 
    angle = ['-',num2str(diff_idx_to_zero_idx),'/',num2str(half_length_EDGES),' pi'];
elseif idx > half_length_EDGES + 1
    angle = [num2str(diff_idx_to_zero_idx),'/',num2str(half_length_EDGES),' pi'];
elseif idx == half_length_EDGES +1
    angle = '0';
end

end
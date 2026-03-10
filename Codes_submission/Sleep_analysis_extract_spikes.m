%% Sleep - extract spike times
clearvars -except data
clc
fs = data(1).fs;
close all
for i=1:length(data)
    unique_phases = unique(data(i).sleep_scores);
    tv = data(i).time_vector(1:end-1);
    if length(unique_phases) > 4

    sleep_scores = data(i).sleep_scores(1:length(tv));
    for si =1:length(unique_phases)
        idx_per_stage{si} = find(sleep_scores == unique_phases(si));
    end

    if isempty(data(i).An_A1)
        cell_trace = data(i).An_A2;
    else
        cell_trace = data(i).An_A1;
    end

    filtered_cell_trace = filter_staf(cell_trace,fs,1000,0,5);
%     [pks,locs] = findpeaks(filtered_cell_trace);
%     [NN,XX] = hist(pks,100);
%     figure
%     histogram(pks,100)
%     hold on
%     plot(XX,NN)
%     [peaks_in_hist,loc_peak_hist] = findpeaks(NN,"NPeaks",2,'SortStr','descend');
%     loc_peak_hist = sort(loc_peak_hist,"ascend");
%     idx_for_cutoff = loc_peak_hist(1):loc_peak_hist(2);
%     [cutoff_pk,cutoff_loc] = findpeaks(-NN(idx_for_cutoff),"NPeaks",1,'SortStr','descend');
%     cutoff_value = XX((idx_for_cutoff(cutoff_loc)));
%     xline(cutoff_value)
    
    filtered_cell_trace = normalize(filtered_cell_trace);
    cutoff_value = 3;
    [~,idx_spikes] = findpeaks(filtered_cell_trace,"MinPeakHeight",cutoff_value);
    spikes = idx_spikes/fs;
    
%     figure
%     plot(tv,filtered_cell_trace,'DisplayName','cell trace')
%     classify_line = zeros(size(tv));
%     hold on
%     for si = 1:length(unique_phases)
%         idx = find(sleep_scores == unique_phases(si));
%         plot(tv(idx),classify_line(idx),'.',DisplayName=string(unique_phases(si)))
%     end
%     scatter(tv(spikes(1)),0,'xr','DisplayName','extracted events')
%     scatter(tv(spikes),0,'xr','handleVisibility','off')


    break
    end
end

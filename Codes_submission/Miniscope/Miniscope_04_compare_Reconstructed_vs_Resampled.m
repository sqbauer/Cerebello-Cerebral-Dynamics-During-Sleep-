clearvars -except data
for i=2
    icell = 1;
    cell_transientResampled = data(i).C_All_Resampled(icell,:);
    tvResampled = data(i).tvNew;
    Miniscope = data(i).MinNew;
    cell_transientReconstructed = data(i).C_allReconstructed(icell,:);
    tvReconstructed = data(i).tvReconstructed;

    figure
    plot(tvResampled,cell_transientResampled,'r')
    
    hold on
    plot(tvReconstructed,cell_transientReconstructed)

    plot(tvResampled,Miniscope,'r')
end

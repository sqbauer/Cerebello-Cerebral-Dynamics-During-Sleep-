%% Visualize the aligned miniscope data

for i=4:6%:length(data)
    tv = data(i).tvNew;
    MC = data(i).MCNew;
    Front = data(i).FrontNew;
    emg = data(i).EMGNew;

   

    if ~isempty(data(i).MCNew) && ~isempty(data(i).EMGNew) && ~isempty(data(i).FrontNew)

         if data(i).RefSubtracted == 0
        MC = MC - Front;
        emg = emg - Front;
         end

        figure(i)
        ax(1) = subplot(4,1,1);
        hold off
        plot(tv,MC)

        ax(2) = subplot(4,1,2);
        hold off
        plot(tv,data(i).MinNew)
        
        ax(3) = subplot(4,1,3);
        hold off 
        plot(tv,data(i).C_All_Resampled(1,:))
        hold on
        plot(data(i).tvMiniscopeRaw,data(i).C_All(1,:),'o')

        ax(4) = subplot(4,1,4);
        hold off
        plot(tv,data(i).sleep_scores_new)
        hold on
        plot(data(i).tvMiniscopeRaw,data(i).sleep_scores)

        linkaxes(ax,'x')
    end
    
end
close all
xvector = x;
mousenrs = [data.mouseNr];
folderPath = 'C:\Users\staf\iCloudDrive\PhD\Cathrin_shared\Miniscope_resp_versus_no_resp_cells_new';
saveFig = 1;
all_max_psth_idx_resp(all_max_psth_idx_resp==0) = NaN;
clc
for ii = 1:size(all_mean_psth_resp,2)
    cc = 0;
    ccc = 0;
    clear matrix_* mousenr*
    for iii=1:size(all_mean_psth_resp,1)
        if ~isempty(all_mean_psth_resp{iii,ii})
            cc = cc +1;
            matrix_resp(cc,:) = all_mean_psth_resp{iii,ii};
            mousenrscc(cc) = data(iii).mouseNr;
        end

        if ~isempty(all_mean_psth_resp{iii,ii})
            ccc = ccc +1;
            matrix_nonresp(ccc,:) = all_mean_psth_nonresp{iii,ii};
            mousenrsccc(ccc) = data(iii).mouseNr;

        end

        if ~isempty(all_mean_psth_all{iii,ii})
        matrix_all(iii,:) = all_mean_psth_all{iii,ii};
        mousenr(iii) = data(iii).mouseNr;
        end
    end

%     figure
%     plotmeanandsem(matrix_resp,xvector,[1 0 0]);
%     plotmeanandsem(matrix_nonresp,xvector,[0 0 1]);
%     plotmeanandsem(matrix_all,xvector,[0 1 0]);
%     title(replace(PSTH_vars{ii,1},'_',' '))

    if ~contains(PSTH_vars{ii,1},'Wake')
%         continue
    end

    matrix_resp_per_mouse = getMeanPerMouse(mousenrscc,matrix_resp);
    matrix_nonresp_per_mouse = getMeanPerMouse(mousenrsccc,matrix_nonresp);
    matrix_all_per_mouse = getMeanPerMouse(mousenr,matrix_all);
    


%     figure
    fig = figure;
    movegui(fig, 'center');
    plotmeanandsem(matrix_resp_per_mouse,xvector,[1 0 0]);
    plotmeanandsem(matrix_nonresp_per_mouse,xvector,[0 0 1]);
    plotmeanandsem(matrix_all_per_mouse,xvector,[0 1 0]);
    xlim([-1000 1000])
    title(replace(PSTH_vars{ii,1},'_',' '))
    figName = ['Mean_per_mouse_with_sem_',PSTH_vars{ii,1}];
    figPath = fullfile(folderPath,figName);
    if saveFig == 1
        MakeSuitableForIllustratorAndSaveFigure(figPath)
    end

    idxMaxTemp = all_max_psth_idx_resp(:,ii);
    idxMaxTemp(isnan(idxMaxTemp)) = [];
%     figure
    fig = figure;
    movegui(fig, 'center');
    bar_iqr_sb(xvector(idxMaxTemp)',[1 0 0]);
    ylim([-200 200]);
    figName = ['Mean_per_mouse_with_sem_bar_iqr',PSTH_vars{ii,1}];
    figPath = fullfile(folderPath,figName);
    if saveFig == 1
        MakeSuitableForIllustratorAndSaveFigure(figPath)
    end

    
end

% if saveFig == 1
%     saveworkspace(folderPath)
% end

%%



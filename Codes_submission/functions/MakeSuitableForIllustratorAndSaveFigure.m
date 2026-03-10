function MakeSuitableForIllustratorAndSaveFigure(filePath,save_fig)

if nargin == 1
    save_fig = 1;
end

if save_fig == 0
    return
end

% [folderPath, name, ext] = fileparts(filePath);


if ~contains(filePath,'.fig')
    filePath = [filePath,'.fig'];
end
filePath = join(filePath);
% create filePaths
filePath_eps = replace(filePath,'.fig','.eps');
filePath_svg = replace(filePath,'.fig','.svg');
filePath_pdf = replace(filePath,'.fig','.pdf');
filePath_jpg = replace(filePath,'.fig','.jpg');

% save original matlab figure
try
saveas(gcf,filePath)
catch me
    disp(me.message)
    delete(filePath)
end

% copy figure to only save edited one
newfig = CopyAndRescaleFigure;

% save as svg file
saveas(gcf,filePath_svg)

% write text file with info on figure
try
writeTextFileWithFigInfo(filePath);
catch
end

% remove unwanted parts of the axis
gg = gcf;
set(gg,"Renderer","painters")
set(gcf, 'color', 'none');

newFigure = gcf;
for iaxis = 1:length(newFigure.Children)
    try
        aa = newFigure.Children(iaxis);
        axes(aa)
        % remove unwanted parts of the axis
        axis off
        set(aa, 'color', 'none');
        title('')
        ClearTextFromAxes(aa)

        % add vertical line to keep height of plot
        % aa = get(gcf,"CurrentAxes");
        xlinevalue = aa.XLim(1);
        if ~contains(class(xlinevalue),'categorical')
        xl = xline(xlinevalue,'Color','w',LineWidth=0.00000001);
        xl.Color = [1,1,1,1];
        elseif contains(class(xlinevalue),'categorical')
        ylinevalue = aa.YLim(2);
        yl = yline(ylinevalue,'Color','w',LineWidth=0.00000001);
        yl.Color = [1,1,1,1];   
        end
        ylinevalue = aa.YLim(1);
        yl = yline(ylinevalue,'Color','w',LineWidth=0.00000001);
        yl.Color = [1,1,1,1];
    catch me
        warning(me.message)
    end
end

% save as eps file
for i=1:10
    set(gcf,"Renderer","painters")
    exportgraphics(gcf,filePath_eps,...   % since R2020a
        'ContentType','vector',...
        'BackgroundColor','none')
    pause(0.5)
    if isfile(filePath_eps)
        break
    else
        disp(['try again, nr ', num2str(i)])
    end
end



% save as svg file
% saveas(gcf,filePath_pdf)

% save as jpg file
% saveas(gcf,filePath_jpg)


% close new fig
close(newfig)

disp(['File is saved as <',filePath,'>'])

% Save the from the figure in the same folder.
try
    % saveworkspace(folderPath);
    figData = extractFigureData(gcf);
    filePath_data = replace(filePath,'.fig','_data.mat');
    save(filePath_data,"figData");
    disp(['Saved fig data <',filePath_data,'>'])
catch me
    disp(['Unable to save the data. Reason <',me.message,'>'])
end
end
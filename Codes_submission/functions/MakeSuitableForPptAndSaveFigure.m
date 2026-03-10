function MakeSuitableForPptAndSaveFigure(filePath)

if ~contains(filePath,'.fig')
    filePath = [filePath,'.fig'];
end
% create filePaths
filePath_eps = replace(filePath,'.fig','.eps');
filePath_svg = replace(filePath,'.fig','.svg');
filePath_pdf = replace(filePath,'.fig','.pdf');


% save original matlab figure
try
saveas(gcf,filePath)
catch me
    disp(me.message)
end

% copy figure to only save edited one
newfig = CopyAndRescaleFigure;

% write text file with info on figure
writeTextFileWithFigInfo(filePath);

% save as svg file
saveas(gcf,filePath_svg)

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
        xl = xline(xlinevalue,'Color','k',LineWidth=0.00000001);
        xl.Color = [1,1,1,1];
        elseif contains(class(xlinevalue),'categorical')
        ylinevalue = aa.YLim(2);
        yl = yline(ylinevalue,'Color','k',LineWidth=0.00000001);
        yl.Color = [1,1,1,1];   
        end
        ylinevalue = aa.YLim(1);
        yl = yline(ylinevalue,'Color','k',LineWidth=0.00000001);
        yl.Color = [1,1,1,1];
    catch me
        warning(me.message)
    end
end

% save as eps file
for i=1:10
    exportgraphics(gcf,filePath_eps,...   % since R2020a
        'ContentType','vector',...
        'BackgroundColor','none')
    pause(0.5)
    if isfile(filePath_eps)
        break
    end
end



% save as svg file
% saveas(gcf,filePath_pdf)


% close new fig
close(newfig)

disp(['File is saved as <',filePath,'>'])
end
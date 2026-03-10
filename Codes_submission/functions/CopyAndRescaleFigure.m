function newfig = CopyAndRescaleFigure(originalfigure)
originalaxis = gca;
originalfigure = gcf;

newfig = figure;
for iaxis = 1:length(originalfigure.Children)
    originalaxis = originalfigure.Children(iaxis);

    originalfigure_features = get(originalaxis);
    originalfigure_features = originalfigure_features.Parent;
    copiedfigure = copyobj(originalaxis,newfig);
end
figsame(originalfigure,gcf)
end
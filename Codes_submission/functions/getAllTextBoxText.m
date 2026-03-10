

function allText = getAllTextBoxText()
textBoxInfo = [];
   allTexts = findall(gcf,'Type','Text');

    for itext = 1:length(allTexts)
        if ~isempty(allTexts(itext).String)
            if isempty(textBoxInfo)
                textBoxInfo = ['<Box <1> ', allTexts(itext).String,'>'];
            else
                textBoxInfo = [textBoxInfo,' <Box <',num2str(itext),'>', allTexts(itext).String,'>'];
            end
        end
    end
allText = textBoxInfo;
end
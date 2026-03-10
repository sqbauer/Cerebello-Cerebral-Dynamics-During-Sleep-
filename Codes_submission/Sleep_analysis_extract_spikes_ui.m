%% classify simple spikes
clearvars -except data
clc
for i= 12:13
    blSuccess = 0;
    answers = {};
    if isempty(data(i).An_A1)
        cell_trace = data(i).An_A2;
    else
        cell_trace = data(i).An_A1;
    end
    
    cell_trace = filter_staf(cell_trace,data(i).fs,100,0,1);
    tv = createtimevector(cell_trace,data(i).fs);
    
    while blSuccess == 0
    figure(1)
    hold off
    plot(tv,cell_trace)
    hold on
    
    % check if it is ok
    if isempty(answers)
        answers = GetThresholdInput;
    else
        answers = GetThresholdInput(answers);
    end
    
    if isempty(answers)
        error('Cancel button pressed by user')
    end
    
    if ~isempty(answers{2}) && ~isempty(answers{3})  
        idx_to_use = str2double(answers{2})*data(i).fs:str2double(answers{3})*data(i).fs;
    else
        idx_to_use = 1:length(cell_trace);
    end

    [pks, idx_pks] = findpeaks(-cell_trace(idx_to_use),"MinPeakHeight",str2double(answers{1}));
    idx_pks = idx_to_use(idx_pks);
    ss = idx_pks/data(i).fs;
    scatter(ss,cell_trace(idx_pks),'red')
    if ~isempty(answers{2}) && ~isempty(answers{3})
    xlim([str2double(answers{2}) str2double(answers{3})])
    end
    
    check_answer = questdlg('Is everything good');
    if contains(check_answer,'Yes')
        blSuccess = 1;
        [pks, idx_pks] = findpeaks(-cell_trace,"MinPeakHeight",str2double(answers{1}));
        ss = idx_pks/data(i).fs;
        data(i).threshold_simple_spike = str2double(answers{1});
        data(i).ss = ss;
    else
        blSuccess = 0;
    end
    end

end


%% functions
function threhsold_input = GetThresholdInput(prev_answers)
if nargin == 0
    prev_answers{1} = 0;
    prev_answers{2} = 1;
    prev_answers{3} = 5;
end
prompt = {'Enter threshold for SSs:','Enter start of threshold:','Enter end of threshold:'};
dlgtitle = 'Input';
dims = [1 35];
definput = {num2str(prev_answers{1}),num2str(prev_answers{2}),num2str(prev_answers{3})};
threhsold_input = inputdlg(prompt,dlgtitle,dims,definput);
end
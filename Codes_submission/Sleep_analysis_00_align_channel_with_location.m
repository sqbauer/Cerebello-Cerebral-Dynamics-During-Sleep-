% uiopen('\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Raw data - Electrode recordings\Overzicht_dieren_slaapmeting_analyse.xlsx',1)
% uiopen('\\Freenasc\WhiskerStore\Users\staf\Data_Cathrin\Raw data - Electrode recordings\CC Overzicht_dieren_slaapmeting_analyse_.xlsx',1)
% input('continue?')

tableToUse = CCOverzichtdierenslaapmetinganalyseS1;
% tableToUse = CCOverzichtdierenslaapmetinganalyseS2;

fn = fieldnames(data);
columns = tableToUse.Properties.VariableNames;

for i=1:length(data)
    
    for irow = 1:size(tableToUse,1)
        if strlength(table2array(tableToUse(irow,'name')))< 6
            continue
        end
        if contains(string(data(i).name),table2array(tableToUse(irow,"name")))
            disp(data(i).name)
            break
        end
    end
    data(i).ref = string(table2array(tableToUse(irow,'ref')));
    data(i).ref_cb = string(table2array(tableToUse(irow,'ref_cb')));
    data(i).ref_emg = string(table2array(tableToUse(irow,'ref_emg')));

    for ifn=1:length(fn)
        
        if length(fn{ifn}) == 5 && contains(fn{ifn},'El_')
            field = fn{ifn};
            chanNumber = field(4:5);
            for ic = 1:length(columns(1:end-2))
                try
                if contains(table2array(tableToUse(irow,columns(ic))),"")
                    continue
                end
                catch
                end

                if ~contains(columns{ic},'name') && ~contains(columns{ic},'Day') && ~contains(columns{ic},'mouse')&& ~contains(columns{ic},'loc') && ...
                         ~contains(columns{ic},'ref') &&  table2array(tableToUse(irow,columns(ic))) == str2double(chanNumber)
                    % isempty(table2array(tableToUse(irow,columns(ic)))) &&

                    data(i).(columns{ic}) = notch_filter(data(i).(fn{ifn}),data(i).fs,50);
                end
            end
        end
    end
end
%% add session number
for i=1:length(data)
    for ir = 1:size(CCOverzichtdierenslaapmetinganalyseS2,1)
        if contains(data(i).name,table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"name"))) && contains(data(i).date,string(table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"Day")))) 
            data(i).session = table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"session"));
        end
    end
end

%% check data and write the info from the table in data structure
for ir = 1:size(CCOverzichtdierenslaapmetinganalyseS2,1)
    for i=1:length(data)
        if contains(table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"name")),replace(data(i).name,'W.abf','')) && contains(string(table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"Day"))),data(i).date) 
            data(i).checked = 1;
            data(i).name2 = table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"name"));
            data(i).date2 = table2array(CCOverzichtdierenslaapmetinganalyseS2(ir,"Day"));
            continue
        end
    end
end

%%
for i=1:length(data)
    data(i).ref = "Front";
end

%%
for i=1:length(data)
    if ~contains(data(i).filePath,data(i).date)
        disp(data(i).name)
    end
end
%% subtract ref
% clc
% fn = fieldnames(data);
% for i=1:length(data)
%     for ifn = 1:length(fn)
%         if i==1
%             disp(fn{ifn})
%         end
% 
%         if (contains(fn{ifn},'M1') || contains(fn{ifn},'Hip'))  && ~isempty(data(i).ref)
%             data(i).(fn{ifn}) = data(i).(fn{ifn})- data(i).(data(i).ref);
%         elseif ~(contains(fn{ifn},'ref')) && (contains(fn{ifn},'cb'))  && ~isempty(data(i).ref_cb) && length(data(i).(fn{ifn})) > 1000
%             data(i).(fn{ifn}) = data(i).(fn{ifn})- data(i).(data(i).ref_cb);
%         elseif ~(contains(fn{ifn},'ref')) && (contains(fn{ifn},'emg'))  && ~isempty(data(i).ref_emg)
%             data(i).(fn{ifn}) = data(i).(fn{ifn})- data(i).(data(i).ref_cb);
%         end
%     end
% end

% data = rmfield(data, {'ss', 'cs', 'spikeFile', 'Ch_48', 'Ch_58', 'Ch_38', 'Ch_28', 'Ch_47'});
% data = rmfield(data, {'El_27', 'El_28', 'El_36', 'El_37', 'El_38', 'El_45', 'El_46', 'El_48', 'El_47', 'El_56', 'El_57', 'El_58'});

%%
for i=1:length(data)
    
    for irow = 1:size(tableToUse,1)
        if contains(string(data(i).name),table2array(tableToUse(irow,"name")))
            disp(data(i).name)
            break
        end
    end
    data(i).ChannelsUsed = tableToUse(irow,:);
end


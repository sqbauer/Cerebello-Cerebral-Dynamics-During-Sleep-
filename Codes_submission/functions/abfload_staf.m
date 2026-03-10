function data = abfload_staf(filePath,fs_new,data)

% Load data
try
    [d, si, h] = Catabfload(filePath);
catch me
    disp(me.message)
end
if nargin == 3
    originalDataLength = length(data);
else
    originalDataLength = 1;
end

%             % preprocess data
%             if keep_subtractRef
%                 % subtract reference signal
%                 ref = d(:,keep_refNum);
%                 for ii=1:size(d,2)
%                     d(:,ii) = d(:,ii)-ref;
%                 end
%             end

if (length(d(:,1))/(h.recTime(2)-h.recTime(1))) > fs_new
    % resample to new sampling rate
    %                 fs_new = 1000;
    fs = length(d(:,1))/(h.recTime(2)-h.recTime(1));
    time_vector = createtimevector(d(:,1),fs);
    xnew = h.recTime(1):1/fs_new:h.recTime(2);
    for ii=1:size(d,2)
        dd(:,ii) = resample(d(:,ii),1,round(fs/fs_new));
    end
else
    fs = length(d(:,1))/h.recTime(2);
    fs_new = fs;
    time_vector = createtimevector(d(:,1),fs);
    xnew = h.recTime(1):1/fs_new:h.recTime(2);
    for ii=1:size(d,2)
        dd(:,ii) = d(:,ii);
    end
end

% add each channel to data structure
for ichanName = 1:length(h.recChNames)
    channame = replace(h.recChNames{ichanName},' ','_');
    data(originalDataLength+1).(channame) = dd(:,ichanName);
end

data(originalDataLength+1).filePath = filePath;
data(originalDataLength+1).fs = fs;
data(originalDataLength+1).h = h;

end
%% Get all the spindles/twitches categorized into the sleep stages

function NewOutput = ClassifySleepOutput(Input,caterogicalVector)

counter_rem = 0;
counter_nrem1 = 0;
counter_nrem2 = 0;
counter_nrem3 = 0;
counter_nrem = 0;

NewOutput = Input;
for i=1:length(Input.idx_start)
    idx = Input.idx_start(i);
    currentState = string(caterogicalVector(idx));
    switch currentState
        case "REM"
            counter_rem = counter_rem + 1;
            NewOutput.REM.idx_start(counter_rem) = Input.idx_start(i);
            NewOutput.REM.idx_end(counter_rem) = Input.idx_start(i);
            NewOutput.REM.originalIndex(counter_rem) = i;
        case "NREM1"
            counter_nrem1 = counter_nrem1 + 1;
            NewOutput.NREM1.idx_start(counter_nrem1) = Input.idx_start(i);
            NewOutput.NREM1.idx_end(counter_nrem1) = Input.idx_start(i);
            NewOutput.NREM1.originalIndex(counter_nrem1) = i;
        case "NREM2"
            counter_nrem2 = counter_nrem2 + 1;
            NewOutput.NREM2.idx_start(counter_nrem2) = Input.idx_start(i);
            NewOutput.NREM2.idx_end(counter_nrem2) = Input.idx_start(i);
            NewOutput.NREM2.originalIndex(counter_nrem2) = i;
        case "NREM3"
            counter_nrem3 = counter_nrem3 + 1;
            NewOutput.NREM3.idx_start(counter_nrem3) = Input.idx_start(i);
            NewOutput.NREM3.idx_end(counter_nrem3) = Input.idx_start(i);
            NewOutput.NREM3.originalIndex(counter_nrem3) = i;
        case "NREM"
            counter_nrem = counter_nrem + 1;
            NewOutput.NREM.idx_start(counter_nrem) = Input.idx_start(i);
            NewOutput.NREM.idx_end(counter_nrem) = Input.idx_start(i);
            NewOutput.NREM.originalIndex(counter_nrem) = i;
    end      
end
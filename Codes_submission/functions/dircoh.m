function [I12,I21,coh,ph12,ph21,phcoh,freqvec] = dircoh(V1, V2, NFFT,fs);          
    %I12 is the directed coherence from signal 1 to 2
    %I21 is the directed coherence from signal 2 to 1
    %coh is magnitude squared coherence
    %ph12 is phase of direted coherence from signal 1 to 2
    %ph21 is phase of direted coherence from signal 2 to 1
    %phcoh is phase of the cross spectrum of the two signals
    
    %V1 is signal 1
    %V2 is signal 2
    %bsize is the length of the chunk of data you want to process
    %NFFT is the length of the FFT window you wish to specify
    
    % Code recieved from Wei Xu

    % Additionally i would make Bsize = NFFT*20.  This means that you're only losing 5% of your chunk of data in the autoregression fit.  
    bsize = 20*NFFT;

               v(:,1)=(V1-mean(V1)); %must be zero mean
               v(:,2)=(V2-mean(V2)); 
               nblock = floor(size(v,1) / bsize);
               A=[]; C=[];
               for n=1:nblock
                   block = detrend(v((n-1)*bsize+1:n*bsize,:),'constant');
                   [w,A(:,:,n),C(:,:,n),SBC,FPE,th]=arfit(block,NFFT,NFFT,'zero');
               end
               [I12,I21,coh,ph12,ph21,phcoh] = A2meas_Geweke(mean(A,3),mean(C,3));
               I12 = I12(1:round(length(I12)/2)); I21 = I21(1:round(length(I21)/2));
               I12(1) = 0; I21(1)=0; 

               if nargin == 4
               freqvec = linspace(0, fs/2, (NFFT/2)+1);
               end
end
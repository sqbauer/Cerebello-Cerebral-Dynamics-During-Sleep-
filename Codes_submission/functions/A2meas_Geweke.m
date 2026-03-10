function [I12,I21,coh,ph12,ph21,phcoh] = A2meas_Geweke(A,C);

A11=[1,-A(1,1:2:end)];
A12=[0,-A(1,2:2:end)];
A21=[0,-A(2,1:2:end)];
A22=[1,-A(2,2:2:end)];

a11=fft(A11);
a22=fft(A22);
a12=fft(A12);
a21=fft(A21);

detA=a11.*a22-a12.*a21;

h11=a22./detA;
h22=a11./detA;
h12=-a12./detA;
h21=-a21./detA;

S11=h11; S12=S11; S22=S11; S21=S11;
for n=1:length(S11)
    h=[h11(n),h12(n);h21(n),h22(n)];
    S=h*C*h';
    S11(n)=S(1,1);
    S12(n)=S(1,2);
    S21(n)=S(2,1);
    S22(n)=S(2,2);
end



%I12=abs(h12).^2./real(S11).*real(S22)./abs(h22).^2; %./(abs(h12).^2+abs(h11).^2);
%I21=abs(h21).^2./real(S22).*real(S11)./abs(h11).^2; %./(abs(h21).^2+abs(h22).^2);

I12=abs(h12*C(2,2).*conj(h12))./abs(h12*C(2,2).*conj(h12)+h11*C(1,1).*conj(h11));

I21=abs(h21*C(1,1).*conj(h21))./abs(h21*C(1,1).*conj(h21)+h22*C(2,2).*conj(h22));

% fprintf (1,'h12^2 = %.3f\r\n',abs(h12(11)).^2);
% fprintf (1,'h22^2 = %.3f\r\n',abs(h22(11)).^2);
% fprintf (1,'S22^2 = %.3f\r\n',real(S22(11)));
% fprintf (1,'S11^2 = %.3f\r\n',real(S11(11)));

coh=abs(S12).^2./(real(S11).*real(S22));

% fprintf (1,'I12 = %.3f  I21 = %.3f\r\n',mean(I12(2:20)),mean(I21(2:20)));


ph12=angle(h12);
ph21=angle(h21);
phcoh=angle(S12);

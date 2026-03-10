function polarplot_sb_gray(histdata)
binnumber = length(histdata)+1;
N = histdata;
binedges=linspace(-pi,pi,binnumber); %specifies edges of each bin
% find centeres
bin_centers=NaN(1,binnumber-1);
for jj=1:length(binedges)-1;
    bin_centers(jj)=(binedges(jj)+binedges(jj+1))/2;
end
% plot line
p=N;
a=max(p).*cos(binedges);
b=max(p).*sin(binedges);
for iii=1:length(bin_centers)
    line([0 a(iii)],[0 b(iii)],'color',[.6 .6 .6],'LineStyle',':','LineWidth',1)
end
circ_line_gray(bin_centers, N,[1 0 1],3)


x=(max(p)-(0.2*max(p)))*cos(bin_centers);
y=(max(p)-(0.2*max(p)))*sin(bin_centers);

for j=1:length(bin_centers)
    text(x(j),y(j),num2str(N(j)))
end
textscale = 1.2;

text(a(1)*textscale,0,'0')
text(-a(1)*textscale,0,'\pi')
text(0,a(1)*textscale,'\pi/2')
text(0,-a(1)*textscale,'3\pi/2')

axisscale = 1.3;
xlim([a(1)*axisscale -a(1)*axisscale])
ylim([a(1)*axisscale -a(1)*axisscale])


% xlabel('phase (0-2pi)')
% ylabel('number of spikes')
end
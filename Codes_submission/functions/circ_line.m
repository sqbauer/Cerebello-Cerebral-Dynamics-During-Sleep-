function varargout = circ_line(X,Y, varargin)
% plots 


if nargin==2
    color = [1 0 0];
    alpha_v = .2;
    intLineWidth = 1;
elseif nargin == 3
    color = varargin{1};
    alpha_v = .2;
    intLineWidth =1 ;
else
    color = varargin{1};
    alpha_v = .2;
    intLineWidth = varargin{2};
end

xcomp = [Y ] .* cos(X );
ycomp = [Y ] .* sin(X );

p = line(xcomp,ycomp, 'color' , color,'LineWidth',intLineWidth);

starts=[xcomp(1) xcomp(length(X))];
ends=[ycomp(1) ycomp(length(X))];
line(starts, ends, 'color', color,'LineWidth',intLineWidth);
hold on
line(max(Y)*sin(linspace(0,2*pi,50)), max(Y)*cos(linspace(0,2*pi,50)),'color', 'k', 'linestyle' , '--')

% alpha(alpha_v)
axis equal


if nargout>0
    varargout{1} = p;
   
end
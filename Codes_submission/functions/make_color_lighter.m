function lighter_color = make_color_lighter(colorcode,alpha)
if nargin == 1
alpha = 0.5;          % how much lighter/darker
end

lighter_color  = colorcode + (1 - colorcode) * alpha;
end
function ConvertMaxPoolCoords()

Unpooled_rowidx = [246 242 230 1 1];
Unpooled_colidx = [12 16 32 31 29];

%%CroppedRegion
xlow = 2.1;
xhigh = 3.375;
ylow = -1.28;
yhigh = 1.275;

%%params
dx=5;
dy=5;

Nx=2048;
Ny=2048;

xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

[xInds,yInds] = ReturnPositionInd([xlow,xhigh],[ylow,yhigh],xrange,yrange);

DATA_Nx = xInds(2)-xInds(1)+1;
DATA_Ny = yInds(2)-yInds(1)+1;

xpos_output2 = Unpooled_rowidx+xInds(1);
ypos_output2 = Unpooled_colidx+yInds(1);

xrange(xpos_output2)
yrange(ypos_output2)

end

function [x,y] = ReturnPositionInd(xpos,ypos,xrange,yrange)

x = zeros(length(xpos),1);
y = zeros(length(xpos),1);

for n=1:length(xpos)
[~,x(n)] = min(abs(xrange-xpos(n)));
[~,y(n)] = min(abs(yrange-ypos(n)));
end
end
function [x,y] = ConvertIndexToPosition(xpos,ypos)

%%params
dx=5;
dy=5;

Nx=2048;
Ny=2048;

xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

x = xrange(xpos);
y = yrange(ypos);

end
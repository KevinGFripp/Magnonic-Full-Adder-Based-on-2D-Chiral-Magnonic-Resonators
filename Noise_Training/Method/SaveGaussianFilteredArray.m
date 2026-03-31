function SaveGaussianFilteredArray()
%%params
dx=5;
dy=5;
Nx=2048;
Ny=2048;
xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

%%Sum radius
DIAMETER = 190;

%%Gaussian Filtering
GaussianKernel = Make2DGaussianKernel(DIAMETER,dx,dy,Nx,Ny);


%%Data Masking of CMR positions
 Mask = MaskCMRPositions(dx,dy,xrange,yrange, ...
                         [-0.68 1.9],[-1.0 -0.33 0.33 1.0],0.14);
  
 D=load("ScatteredComplexAmplitudes_Demag_2D_FullData.mat");
 SIZE = size(D.ScatteredAmplitudes);
ScatteredData=zeros(SIZE(1),SIZE(2),SIZE(3));
for n=1:SIZE(1)
ScatteredData(n,:,:) = Make2DGaussianConvolution(Mask.*squeeze(D.ScatteredAmplitudes(n,:,:)), ...
                                                 GaussianKernel);

end
save("ScatteredWavesArray_Filtered.mat","ScatteredData",'-v7.3');
end

function Grid = Make2DGaussian(FWHM,dx,dy,Lx,Ly)

sigma = FWHM/2/sqrt(2*log(2));

xrange = ((1:Lx) - Lx/2).*dx;
yrange = ((1:Ly) - Ly/2).*dy;

[X,Y]=meshgrid(xrange,yrange);

Grid = exp(-(X.*X)./(2.*sigma.*sigma)).*exp(-(Y.*Y)./(2.*sigma.*sigma));

end

function GaussianKernel = Make2DGaussianKernel(FWHM,dx,dy,Nx,Ny)

GaussianKernel = fftshift(Make2DGaussian(FWHM,dx,dy,Nx,Ny));
GaussianKernel = fft2(GaussianKernel);

NormFactor = max(max(abs(GaussianKernel)));
GaussianKernel = sqrt(2).*GaussianKernel./NormFactor;

end

function C = Make2DGaussianConvolution(Data,Kernel)

FFTData = fft2(Data);

C = ifft2(FFTData.*Kernel);

end

function M = MaskCMRPositions(dx,dy,xrange,yrange,CMRxpos,CMRypos,MaskRadius)

M = ones(length(xrange),length(yrange));

CMR_xInds = zeros(length(CMRxpos),1);
CMR_yInds = zeros(length(CMRxpos),1);

MaskIndsX = ceil((MaskRadius/dx)*1000);
MaskIndsY = ceil((MaskRadius/dy)*1000);
%CMR positions to mask
for n=1:length(CMRxpos)
    for m=1:length(CMRypos)
[~,CMRxInds(n)]=min(abs(xrange-CMRxpos(n)));
[~,CMRyInds(m)]=min(abs(yrange-CMRypos(m)));
  
%Mask the data

%%check circle radius
xcoords = (CMRxInds(n)-MaskIndsX):(CMRxInds(n)+MaskIndsX);
ycoords = (CMRyInds(m)-MaskIndsY):(CMRyInds(m)+MaskIndsY);

for i=1:length(xcoords)
    for j=1:length(ycoords)
    
        xdist = (xcoords(i)-CMRxInds(n))^2;
        ydist = (ycoords(j)-CMRyInds(m))^2;

        if( (xdist +ydist) <= 0.5*(MaskIndsX^2 + MaskIndsY^2) )
             M(xcoords(i),ycoords(j))=0;
        end

    end
end
    end
end

end


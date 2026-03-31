function ArtificialNoisePerturbationTraining()
%% params
dx=5;
dy=5;
Nx=2048;
Ny=2048;
xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

%% Gaussian Filter
%%Sum radius
DIAMETER = 190;

%%Gaussian Filtering
GaussianKernel = Make2DGaussianKernel(DIAMETER,dx,dy,Nx,Ny);


%% Data
D = load('ScatteredDataArray.mat');
SIZE = size(D.ScatteredData);
ScatteredData=zeros(SIZE(1),SIZE(2),SIZE(3));



%% Noise params
NoiseScale =  0.015902074429052;
r_noise = 0:0.2:5;
Iterations = 32;

%% Training params
TrainSize = 32;

%% Solver params
options = optimoptions(@lsqnonlin,'Algorithm','levenberg-marquardt', ...
                                  'Display','off',...
                                  'FunctionTolerance',1e-12,...
                                  'OptimalityTolerance',1e-12,...
                                  'StepTolerance',1e-12,...
                                  'MaxIterations',1000,...
                                  'MaxFunctionEvaluations',1e5);


%% Full adder 
 T_Output = zeros(8,2);
 %% Normalised Outputs
 T_Output(1,:) = [0 0];
 T_Output(2,:) = [0 1];
 T_Output(3,:) = [0 1];
 T_Output(4,:) = [1 0];
 T_Output(5,:) = [0 1];
 T_Output(6,:) = [1 0];
 T_Output(7,:) = [1 0];
 T_Output(8,:) = [1 1];

 %% thresholding of scattered wave for normalisation
 LowThreshold = [0 0.013];
 HighThreshold =[0.015 0.025];

 LogicalMidPoints = [0.0078 0.021];
 
%% Sampling Positions (indexes)
X1 = load('Output1_xPoints_3.mat');
Y1 = load("Output1_yPoints_3.mat");
xInds_Output1 = X1.xpos_output1;
yInds_Output1 = Y1.ypos_output1;
X2 = load('Output2_xPoints_3.mat');
Y2 = load("Output2_yPoints_3.mat");
xInds_Output2 = X2.xpos_output2;
yInds_Output2 = Y2.ypos_output2;

%% Generating 2 * 2048x2048 random numbers is slow per Iteration
% -> Define a rectangular region around the sampling points to generate random noise


% Find the size of the regions
Output1_NoiseRegion = struct('x',[0 0],'y',[0 0]);
xvals = [min(X1.xpos_output1)-(DIAMETER*2/dx) max(X1.xpos_output1)+(DIAMETER*2/dx)];
yvals = [min(Y1.ypos_output1)-(DIAMETER*2/dy) max(Y1.ypos_output1)+(DIAMETER*2/dy)];

Output1_NoiseRegion.x = xvals;
Output1_NoiseRegion.y = yvals;

Output2_NoiseRegion = struct('x',[0 0],'y',[0 0]);
xvals = [min(X2.xpos_output2)-(DIAMETER*2/dx) max(X2.xpos_output2)+(DIAMETER*2/dx)];
yvals = [min(Y2.ypos_output2)-(DIAMETER*2/dy) max(Y2.ypos_output2)+(DIAMETER*2/dy)];

Output2_NoiseRegion.x = xvals;
Output2_NoiseRegion.y = yvals;


%% Regions 
NUMPOSITIONS = length(xInds_Output1);

B_Output1 = zeros(TrainSize*8,1);
B_Output2 = zeros(TrainSize*8,1);

AMatrix_Output1 = zeros(TrainSize*8,NUMPOSITIONS);
AMatrix_Output2 = zeros(TrainSize*8,NUMPOSITIONS);


for n = 1 : TrainSize
   indexes = ( (n-1)*8 +1 ):1:( n*8 );
   B_Output1(indexes,1) = LogicalMidPoints(squeeze(T_Output(:,1))+1);
   B_Output2(indexes,1) = LogicalMidPoints(squeeze(T_Output(:,2))+1);
end


 %% Iterate over different noise levels
 Index = length(r_noise) +1;
 AverageAccuracy = 8.*2.*Iterations.*ones(length(r_noise),1);

 progressbar();

for r = 1 : length(r_noise)

    %% Initialise Arrays

Output1_Data = zeros(8,NUMPOSITIONS);
Output2_Data = zeros(8,NUMPOSITIONS);
    
if (r == 1)

    %% Training Stage
    for n = 1 : TrainSize
    rng(r);
    indexes = ( (n-1)*8 +1 ):1:( n*8 );

    %% Add noise and apply Gaussian convolution
       ScatteredData = D.ScatteredData;
       for m=1:SIZE(1)
         ScatteredData(m,:,:) = AddNoise(squeeze(ScatteredData(m,:,:)), ...
                                         NoiseScale, ...
                                         r_noise(r), ...
                                         Output1_NoiseRegion, ...
                                         Output2_NoiseRegion);

         ScatteredData(m,:,:) = Make2DGaussianConvolution(...
                                 squeeze(ScatteredData(m,:,:)), ...
                                 GaussianKernel);
       end

     for m=1:NUMPOSITIONS
        Output1_Data(:,m) = ScatteredData(:,xInds_Output1(m),yInds_Output1(m));
        Output2_Data(:,m) = ScatteredData(:,xInds_Output2(m),yInds_Output2(m));
     end



    AMatrix_Output1(indexes,:) = Output1_Data;
    AMatrix_Output2(indexes,:) = Output2_Data;

    end
        
    A_re = real(AMatrix_Output1);
    A_im = imag(AMatrix_Output1);

    x0 = 2*(0.5 + rand(NUMPOSITIONS,1));

     Weights1 = lsqnonlin(@(x)DataFunc(x,A_re,A_im,B_Output1), ...
                                       x0,...
                                       [], ...
                                       [], ...
                                       options);

    A_re = real(AMatrix_Output2);
    A_im = imag(AMatrix_Output2);

     Weights2 = lsqnonlin(@(x)DataFunc(x,A_re,A_im,B_Output2), ...
                                       x0, ...
                                       [], ...
                                       [], ...
                                       options);

end       
    %%

    for I = 1:Iterations
    rng(Index);

     %% Add noise and apply Gaussian convolution
       ScatteredData = D.ScatteredData;
       for m=1:SIZE(1)
         ScatteredData(m,:,:) = AddNoise(squeeze(ScatteredData(m,:,:)), ...
                                         NoiseScale, ...
                                         r_noise(r), ...
                                         Output1_NoiseRegion, ...
                                         Output2_NoiseRegion);

         ScatteredData(m,:,:) = Make2DGaussianConvolution(...
                                 squeeze(ScatteredData(m,:,:)), ...
                                 GaussianKernel);
       end

     for m=1:NUMPOSITIONS
        Output1_Data(:,m) = ScatteredData(:,xInds_Output1(m),yInds_Output1(m));
        Output2_Data(:,m) = ScatteredData(:,xInds_Output2(m),yInds_Output2(m));
     end
         

         Output1_Array = Output1_Data;
         Output2_Array = Output2_Data;


         Output1 = abs(Output1_Array*Weights1);
         Output2 = abs(Output2_Array*Weights2);
         
         %% Classify
         [Output1,Output2] = ThresholdOutput(Output1,Output2,LowThreshold,HighThreshold);

         AverageAccuracy(r,1) = AverageAccuracy(r,1) ...
                              - sum(abs(Output1-T_Output(:,1))) ...
                              - sum(abs(Output2-T_Output(:,2)));
    Index = Index +1;
    end

  progressbar(r/length(r_noise));

end

AverageAccuracy = 100.*AverageAccuracy./(8.*2.*Iterations);

 figure(2)
 plot(r_noise,AverageAccuracy, ...
     'b-','LineWidth',1.0,'Marker','d','MarkerFaceColor','w');
  
 set(gcf,'color','w');
 set(gca,'FontSize',18,'FontName','Times','fontweight','normal');
 set(gcf,'Position',[1000 500 500 400]);
 xlabel('r_{noise}')
 ylabel('Accuracy (%)')
 ylim([0 100])

 fname = strcat('TrainingResults_',...
                'rmin_',...
                num2str(min(r_noise)),...
                '_rmax_',...
                 num2str(max(r_noise)),...
                '.mat');
  save(fname,"AverageAccuracy",'-v7.3');


end

function f = DataFunc(x,A_re,A_im,b)

Ax_re = A_re*x;
Ax_im = A_im*x;

f = Ax_re.^2 + Ax_im.^2 - b.^2;

end

function Cstar = NoisyInputFunction(Input,ConstantValue,r_noise,NumPositions)
  ComplexNoise = 2*ConstantValue.*r_noise.*complex(1/2 - rand(8,NumPositions), ...
                                                   1/2 - rand(8,NumPositions));
  Cstar = Input + ComplexNoise;

 
end

function Cstar = AddNoise(Input,ConstantValue,r_noise,Output1Region,Output2Region)

   SIZE = size(Input);

   Factor = 2*ConstantValue.*r_noise;
   ComplexNoise = complex(zeros(SIZE(1),SIZE(2)),zeros(SIZE(1),SIZE(2)));
  
   Output1Ind_x = Output1Region.x(1):Output1Region.x(2);
   Output1Ind_y = Output1Region.y(1):Output1Region.y(2);

   Output2Ind_x = Output2Region.x(1):Output2Region.x(2);
   Output2Ind_y = Output2Region.y(1):Output2Region.y(2);

   RealPart_Output1 = 1/2 - rand(length(Output1Ind_x),length(Output1Ind_y));
   ImagPart_Output1 = 1/2 - rand(length(Output1Ind_x),length(Output1Ind_y));

   RealPart_Output2 = 1/2 - rand(length(Output2Ind_x),length(Output2Ind_y));
   ImagPart_Output2 = 1/2 - rand(length(Output2Ind_x),length(Output2Ind_y));

   ComplexNoise(Output1Ind_x,Output1Ind_y) = complex(RealPart_Output1,ImagPart_Output1);
   ComplexNoise(Output2Ind_x,Output2Ind_y) = complex(RealPart_Output2,ImagPart_Output2);

  Cstar = Input + Factor.*ComplexNoise;
end


function [Output1,Output2] = ThresholdOutput(Output1,Output2,Low,High)

for m=1:length(Output1)
   Output1(m) = ReturnThresholdValue(Output1(m),Low,High);
   Output2(m) = ReturnThresholdValue(Output2(m),Low,High);
end

end

function y = ReturnThresholdValue(Value,Low,High)
y=1;
    if(Value <= Low(2))
    y=0;
    end

    if(Value >= High(1))
    y=1;
    end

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

function Algorithm_Parallel_Search(NUMPOSITIONS)
%%Simulation params
dx=5;
dy=5;

Nx=2048;
Ny=2048;

xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

D = load("ScatteredData_Cropped.mat");
B = load("Bvector_Output1.mat");
B2 = load("Bvector_Output2.mat");


%%CroppedRegion
xlow = 2.1;
xhigh = 3.615;
ylow = -1.515;
yhigh = 1.52;

[xInds,yInds] = ReturnPositionInd([xlow,xhigh],[ylow,yhigh],xrange,yrange);

DATA_Nx = xInds(2)-xInds(1)+1;
DATA_Ny = yInds(2)-yInds(1)+1;

%% Midpoint Pooling Layer
STENCILSIZE = 38;

row_STENCIL_IND = 38/2;
col_STENCIL_IND = 38/2;


MaxPooledData = zeros(8,DATA_Nx/STENCILSIZE,DATA_Ny/STENCILSIZE);

%%Pool Data
for i=1:DATA_Nx/STENCILSIZE
    xvals = (1 +(i-1)*STENCILSIZE):(i*STENCILSIZE);
    rowidx = xvals(row_STENCIL_IND);

    for j=1:DATA_Ny/STENCILSIZE
    yvals = (1 +(j-1)*STENCILSIZE):(j*STENCILSIZE);
    colidx = yvals(col_STENCIL_IND);

       for n=1:8
         MaxPooledData(n,i,j) = D.ScatteredData(rowidx,colidx,n);
       end

    end
end

%%Split data into Output regions
PooledData_Output1 = MaxPooledData(:,:,9:16);
PooledData_Output2 = MaxPooledData(:,:,1:8);


%%Permutations without repeats (half grid)
%%indexes into flat arrays
C = combinator(8*8,NUMPOSITIONS,'c');
LENGTH_C = length(C);


options = optimoptions(@lsqnonlin,'Algorithm','levenberg-marquardt', ...
                                  'Display','off',...
                                  'FunctionTolerance',1e-10,...
                                  'OptimalityTolerance',1e-10,...
                                  'StepTolerance',1e-10,...
                                  'MaxIterations',1000,...
                                  'MaxFunctionEvaluations',1e5);
b = B.T_Output1_Scaled;
b2 = B2.T_Output2_Scaled;


  
solution_min = ones(NUMPOSITIONS+1+8,1);


 parfor n=1:LENGTH_C   

   Output2_Array = zeros(8,NUMPOSITIONS);
   Output2_Array(1,:) = PooledData_Output2(1,C(n,:));
   Output2_Array(2,:) = PooledData_Output2(2,C(n,:));
   Output2_Array(3,:) = PooledData_Output2(3,C(n,:));
   Output2_Array(4,:) = PooledData_Output2(4,C(n,:));
   Output2_Array(5,:) = PooledData_Output2(5,C(n,:));
   Output2_Array(6,:) = PooledData_Output2(6,C(n,:));
   Output2_Array(7,:) = PooledData_Output2(7,C(n,:));
   Output2_Array(8,:) = PooledData_Output2(8,C(n,:));


   %%Solve
    A_re = real(Output2_Array);
    A_im = imag(Output2_Array);

    Weights2 = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b2), ...
                                     2*(0.5 + rand(NUMPOSITIONS,1)), ...
                                      [], ...
                                      [], ...
                                      options);

    Output2_Regression = abs(Output2_Array*Weights2);

    resnormsq = (Output2_Regression - b2).^2;

    solution_n = zeros(NUMPOSITIONS+9,1);
    solution_n(1:8) = resnormsq;
    solution_n(9) = n;
    solution_n(10:(NUMPOSITIONS+9)) = Weights2;

    solution_min = mindata(solution_min,solution_n);


 end

 %%Convert linear indexes back to row and col indexes
 ResidualError_Output2 = solution_min(1:8,1)
 IndexCounter = solution_min(9,1);
 Weights_Output2 = solution_min(10:NUMPOSITIONS+9,1);

 Result_Indexes = C(IndexCounter,:);
 [rows_Output2,cols_Output2] = ind2sub([8,8],Result_Indexes);

 %%Find exact coordinates in unpooled data
 Unpooled_rowidx = zeros(NUMPOSITIONS,1);
 Unpooled_colidx = zeros(NUMPOSITIONS,1);

 %%Pool Data
 for N=1:NUMPOSITIONS
     i = rows_Output2(N);
     j = cols_Output2(N);
     xvals = (1 +(i-1)*STENCILSIZE):(i*STENCILSIZE);
     yvals = (1 +(j-1)*STENCILSIZE):(j*STENCILSIZE);     

    rowidx = xvals(row_STENCIL_IND);
    colidx = yvals(col_STENCIL_IND);

    Unpooled_rowidx(N)= rowidx;
    Unpooled_colidx(N)= colidx;

 end


 [xInds,yInds] = ReturnPositionInd([xlow,xhigh],[ylow,yhigh],xrange,yrange);

xpos_output2 = Unpooled_rowidx+xInds(1)-1;
ypos_output2 = Unpooled_colidx+yInds(1)-1;

fname = strcat('Points_',num2str(NUMPOSITIONS));

save(strcat('Output2_ResidualError_',fname,'.mat'),"ResidualError_Output2");
 save(strcat('Output2_Weights_',fname,'.mat'),"Weights_Output2");
 save(strcat('Output2_PooledData_Indices_',fname,'.mat'),"Result_Indexes");
 save(strcat('Output2_x',fname,'.mat'),"xpos_output2");
 save(strcat('Output2_y',fname,'.mat'),"ypos_output2");

 %% Save A Matrix
   Output2_Array = zeros(8,NUMPOSITIONS);
   Output2_Array(1,:) = PooledData_Output2(1,C(IndexCounter,:));
   Output2_Array(2,:) = PooledData_Output2(2,C(IndexCounter,:));
   Output2_Array(3,:) = PooledData_Output2(3,C(IndexCounter,:));
   Output2_Array(4,:) = PooledData_Output2(4,C(IndexCounter,:));
   Output2_Array(5,:) = PooledData_Output2(5,C(IndexCounter,:));
   Output2_Array(6,:) = PooledData_Output2(6,C(IndexCounter,:));
   Output2_Array(7,:) = PooledData_Output2(7,C(IndexCounter,:));
   Output2_Array(8,:) = PooledData_Output2(8,C(IndexCounter,:));

   save(strcat('Output2_AMatrix_',fname,'.mat'),"Output2_Array");






 solution_min = ones(NUMPOSITIONS+9,1);


 parfor n=1:LENGTH_C   

   Output1_Array = zeros(8,NUMPOSITIONS);
   Output1_Array(1,:) = PooledData_Output1(1,C(n,:));
   Output1_Array(2,:) = PooledData_Output1(2,C(n,:));
   Output1_Array(3,:) = PooledData_Output1(3,C(n,:));
   Output1_Array(4,:) = PooledData_Output1(4,C(n,:));
   Output1_Array(5,:) = PooledData_Output1(5,C(n,:));
   Output1_Array(6,:) = PooledData_Output1(6,C(n,:));
   Output1_Array(7,:) = PooledData_Output1(7,C(n,:));
   Output1_Array(8,:) = PooledData_Output1(8,C(n,:));


   %%Solve
    A_re = real(Output1_Array);
    A_im = imag(Output1_Array);

    Weights1 = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b), ...
                                     5*(0.5 - rand(NUMPOSITIONS,1)), ...
                                      [], ...
                                      [], ...
                                       options);

    Output1_Regression = abs(Output1_Array*Weights1);

    resnormsq = (Output1_Regression - b).^2;

    solution_n = zeros(NUMPOSITIONS+9,1);
    solution_n(1:8) = resnormsq;
    solution_n(9) = n;
    solution_n(10:(NUMPOSITIONS+9)) = Weights1;

    solution_min = mindata(solution_min,solution_n);

 end

 %%Convert linear indexes back to row and col indexes
 ResidualError_Output1 = solution_min(1:8,1)
 IndexCounter = solution_min(9,1);
 Weights_Output1 = solution_min(10:NUMPOSITIONS+9,1);


 Result_Indexes = C(IndexCounter,:);
 [rows_Output1,cols_Output1] = ind2sub([8,8],Result_Indexes);

 %%Find exact coordinates in unpooled data
 Unpooled_rowidx = zeros(NUMPOSITIONS,1);
 Unpooled_colidx = zeros(NUMPOSITIONS,1);

 %%Pool Data
 for N=1:NUMPOSITIONS
     i = rows_Output1(N);
     j = cols_Output1(N)+8;
     xvals = (1 +(i-1)*STENCILSIZE):(i*STENCILSIZE);
     yvals = (1 +(j-1)*STENCILSIZE):(j*STENCILSIZE);

      rowidx = xvals(row_STENCIL_IND);
      colidx = yvals(col_STENCIL_IND);

    Unpooled_rowidx(N)= rowidx;
    Unpooled_colidx(N)= colidx;

 end

 xpos_output1 = Unpooled_rowidx+xInds(1)-1;
 ypos_output1 = Unpooled_colidx+yInds(1)-1;

 fname = strcat('Points_',num2str(NUMPOSITIONS));

 %% Save Residual, Weights and Output Positions
 save(strcat('Output1_ResidualError_',fname,'.mat'),"ResidualError_Output1");
 save(strcat('Output1_Weights_',fname,'.mat'),"Weights_Output1");
 save(strcat('Output1_PooledData_Indices_',fname,'.mat'),"Result_Indexes");
 save(strcat('Output1_x',fname,'.mat'),"xpos_output1");
 save(strcat('Output1_y',fname,'.mat'),"ypos_output1");

 %% Save A Matrix
   Output1_Array = zeros(8,NUMPOSITIONS);
   Output1_Array(1,:) = PooledData_Output1(1,C(IndexCounter,:));
   Output1_Array(2,:) = PooledData_Output1(2,C(IndexCounter,:));
   Output1_Array(3,:) = PooledData_Output1(3,C(IndexCounter,:));
   Output1_Array(4,:) = PooledData_Output1(4,C(IndexCounter,:));
   Output1_Array(5,:) = PooledData_Output1(5,C(IndexCounter,:));
   Output1_Array(6,:) = PooledData_Output1(6,C(IndexCounter,:));
   Output1_Array(7,:) = PooledData_Output1(7,C(IndexCounter,:));
   Output1_Array(8,:) = PooledData_Output1(8,C(IndexCounter,:));

   save(strcat('Output1_AMatrix_',fname,'.mat'),"Output1_Array");



end

function s = mindata(A,B)

valA = max(A(1:8));
valB = max(B(1:8));

if (valA < valB)
    s = A;
else
    s = B;
end

end

function f = DataFunc(x,A_re,A_im,b)

Ax_re = A_re*x;
Ax_im = A_im*x;

f = Ax_re.^2 + Ax_im.^2 - b.^2;

end

function [x,y] = ReturnPositionInd(xpos,ypos,xrange,yrange)

x = zeros(length(xpos),1);
y = zeros(length(xpos),1);

for n=1:length(xpos)
[~,x(n)] = min(abs(xrange-xpos(n)));
[~,y(n)] = min(abs(yrange-ypos(n)));
end

end


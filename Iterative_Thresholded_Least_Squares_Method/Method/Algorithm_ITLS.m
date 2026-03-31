function Algorithm_ITLS(NUMPOSITIONS)
% Simulation parameters
dx=5;
dy=5;

Nx=2048;
Ny=2048;

%% Setup
NUMITERATIONS = 1024;

%%CroppedRegion
xlow = 2.1;
xhigh = 3.375;
ylow = -1.28;
yhigh = 1.275;

xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

B = load("Bvector_Output1.mat");
B2 = load("Bvector_Output2.mat");

b = B.T_Output1_Scaled;
b2 = B2.T_Output2_Scaled;

P1 = load("PooledData_Output1.mat");
P2 = load('PooledData_Output2.mat');

Data1 = P1.PooledData_Output1;
Data2 = P2.PooledData_Output2;

DIMS = size(Data1);

Output1_Array0 = zeros(DIMS(1),DIMS(2)*DIMS(3));
Output2_Array0 = zeros(DIMS(1),DIMS(2)*DIMS(3));

for i=1:DIMS(2)
    for j=1:DIMS(3)
        ind = (i-1)*DIMS(3) +j;
        for n=1:8
          Output1_Array0(n,ind) = Data1(n,i,j);
          Output2_Array0(n,ind) = Data2(n,i,j);
        end
    end
end

  

options = optimoptions(@lsqnonlin,'Algorithm','levenberg-marquardt', ...
                                  'Display','off',...
                                  'FunctionTolerance',1e-10,...
                                  'OptimalityTolerance',1e-10,...
                                  'StepTolerance',1e-10, ...
                                  'MaxFunctionEvaluations',1e5,...
                                  'MaxIterations',1000);



rn = zeros(NUMITERATIONS,8);

for I = 1:NUMITERATIONS

Output1_Array = Output1_Array0;
Output2_Array = Output2_Array0;
A_re = real(Output1_Array);
A_im = imag(Output1_Array);

DIMS = size(Data1);
Indexes_0 = 1:DIMS(2)*DIMS(3);

for n=1:(DIMS(2)*DIMS(3)-NUMPOSITIONS)

DIMS = size(A_re);  
 %%solve
 if(n == 1)
 Wn = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b), ...
                -3.*(0.5 - rand(DIMS(2),1)),[],[],options);
 end



 %% find the n lowest values and remove
    [val,rows] =mink(sqrt(abs(Wn)),1);
     Wn(rows) = 0;
     rows = find(abs(Wn) > 0);



 %% restrict to threshold values
 Indexes_0=Indexes_0(rows);
 Wn = Wn(rows);
 Output1_Array=Output1_Array(:,rows);
 A_re=A_re(:,rows);
 A_im=A_im(:,rows);

 %% compute solution
 %% Use Thresholded Wn array as start position
 DIMS = size(A_re);  
 %%solve
 Wn = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b), ...
                Wn,[],[],options);

 Output1 = abs(Output1_Array*Wn);
 r1= ((Output1 - b).^2);

end
 nnz(Wn);
 rn(I,:)=r1;
end
nnz(Wn)
[resmax, Ind] = min(max(rn,[],2))

 ResidualError_temp = rn(Ind,:);


 fname = strcat('Points_',num2str(nnz(Wn)));

 if exist(strcat('ResidualError_Output1_',fname,'.mat'),'file')
        load(strcat('ResidualError_Output1_',fname,'.mat'),'ResidualError');
 else
    ResidualError = ResidualError_temp;
 end

 if( sum(ResidualError_temp) <= sum(ResidualError) )
     ResidualError = ResidualError_temp;
     save(strcat('ResidualError_Output1_',fname,'.mat'),'ResidualError');
     save(strcat('Weights_Output1_',fname,'.mat'),'Wn');
     save(strcat('Indexes_Output1',fname,'.mat'),"Indexes_0");
 else

 end


   
for I = 1:NUMITERATIONS
Output2_Array = Output2_Array0;
A_re = real(Output2_Array);
A_im = imag(Output2_Array);

DIMS = size(Data1);
Indexes_0 = 1:DIMS(2)*DIMS(3);

for n=1:(DIMS(2)*DIMS(3)-NUMPOSITIONS)

DIMS = size(A_re);  
 %%solve
 if(n == 1)
 Wn = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b2), ...
                -3.*(0.5-rand(DIMS(2),1)),[],[],options);
 end



 %% find the n lowest values and remove
    [val,rows] =mink(sqrt(abs(Wn)),1);
     Wn(rows) = 0;
     rows = find(abs(Wn) > 0);



 %% restrict to threshold values
 Indexes_0=Indexes_0(rows);
 Wn = Wn(rows);
 Output2_Array=Output2_Array(:,rows);
 A_re=A_re(:,rows);
 A_im=A_im(:,rows);

 %% compute solution
 %% Use Thresholded Wn array as start position
 DIMS = size(A_re);  
 %%solve
 Wn = lsqnonlin(@(x)DataFunc(x,A_re,A_im,b2), ...
                Wn,[],[],options);

 Output2 = abs(Output2_Array*Wn);
 r1= ((Output2 - b2).^2);

end
 nnz(Wn);
 rn(I,:)=r1;
end
nnz(Wn)

[resmax, Ind] = min(max(rn,[],2))

 ResidualError_temp = rn(Ind,:);

 fname = strcat('Points_',num2str(nnz(Wn)));

 if exist(strcat('ResidualError_Output2_',fname,'.mat'),'file')
        load(strcat('ResidualError_Output2_',fname,'.mat'),'ResidualError');
 else
    ResidualError = ResidualError_temp;
 end

 if( sum(ResidualError_temp) <= sum(ResidualError) )
     ResidualError = ResidualError_temp;
     save(strcat('ResidualError_Output2_',fname,'.mat'),'ResidualError');
     save(strcat('Weights_Output2_',fname,'.mat'),'Wn');
     save(strcat('Indexes_Output2',fname,'.mat'),"Indexes_0");
 else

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
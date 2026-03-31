function CreateDataArray()

%%params
dx=5;
dy=5;

Nx=2048;
Ny=2048;

xrange = (linspace(1,Nx,Nx) - Nx/2).*dx./1000;
yrange = (linspace(1,Ny,Ny) - Ny/2).*dy./1000;

Data_100 = load("ScatteredWave_100.mat");
Data_010 = load("ScatteredWave_010.mat");
Data_001 = load("ScatteredWave_001.mat");
Data_110 = load("ScatteredWave_110.mat");
Data_011 = load("ScatteredWave_011.mat");
Data_101 = load("ScatteredWave_101.mat");
Data_111 = load("ScatteredWave_111.mat");
Data_000 = load("ScatteredWave_000.mat");


ScatteredData = zeros(8,Nx,Ny);
% %% assuming A B C input config
ScatteredData(1,:,:) = (Data_000.Mdata);
ScatteredData(2,:,:) = (Data_100.Mdata);
ScatteredData(3,:,:) = (Data_010.Mdata);
ScatteredData(4,:,:) = (Data_110.Mdata);
ScatteredData(5,:,:) = (Data_001.Mdata);
ScatteredData(6,:,:) = (Data_101.Mdata);
ScatteredData(7,:,:) = (Data_011.Mdata);
ScatteredData(8,:,:) = (Data_111.Mdata);


save('ScatteredDataArray.mat',"ScatteredData",'-v7.3');

end

function AMatrixFromIndices(NUMPOSITIONS)

Ind1 = load(strcat('Output1_PooledData_Indices_Points_',num2str(NUMPOSITIONS),'.mat'));
Ind2 = load(strcat('Output2_PooledData_Indices_Points_',num2str(NUMPOSITIONS),'.mat'));

load('PooledData_Output1.mat');
load('PooledData_Output2.mat');

   Output1_Array = zeros(8,NUMPOSITIONS);
   Output2_Array = zeros(8,NUMPOSITIONS);
   for n = 1:8
        Output1_Array(n,:) = PooledData_Output1(n,Ind1.Result_Indexes);
        Output2_Array(n,:) = PooledData_Output2(n,Ind2.Result_Indexes);
   end


end
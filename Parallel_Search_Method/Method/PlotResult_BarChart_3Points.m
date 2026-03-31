function PlotResult_BarChart_3Points()


load('Output1_AMatrix_Points_3.mat');
load('Output2_AMatrix_Points_3.mat');
load('Bvector_Output1.mat');
load('Bvector_Output2.mat');
load('Output1_Weights_Points_3.mat');
load('Output2_Weights_Points_3.mat');

%%thresholding of scattered wave for normalisation
  LowThreshold = [0 0.0155];
  HighThreshold =[0.017 0.025];

%% Full adder 

 T_Input =zeros(8,3);
 T_Input(1,:) = [0 0 0];
 T_Input(2,:) = [1 0 0];
 T_Input(3,:) = [0 1 0];
 T_Input(4,:) = [1 1 0];
 T_Input(5,:) = [0 0 1];
 T_Input(6,:) = [1 0 1];
 T_Input(7,:) = [0 1 1];
 T_Input(8,:) = [1 1 1];

 T_Output = zeros(8,2);
 %%Normalised Outputs
 T_Output(1,:) = [0 0];
 T_Output(2,:) = [0 1];
 T_Output(3,:) = [0 1];
 T_Output(4,:) = [1 0];
 T_Output(5,:) = [0 1];
 T_Output(6,:) = [1 0];
 T_Output(7,:) = [1 0];
 T_Output(8,:) = [1 1];


 InputCombinations =linspace(1,8,8);

 Output1 = abs(Output1_Array*Weights_Output1);
 Output2 = abs(Output2_Array*Weights_Output2);

 colour_Sum = [70/255 177/255 245/255];
 colour_Cout = [216/255 110/255 230/255];

figure(1)
 
w1 = 0.6; 
bar(InputCombinations,Output1,w1,'FaceColor',colour_Cout)
hold on
w2 = 0.35; 
bar(InputCombinations,Output2,w2,'FaceColor',colour_Sum)
hold off

ax = gca;
ax.XTickLabels = {'000','100','010','110','001','101','011','111'};
ax.XTickLabelRotation = 60;

ylabel('Output (arb. units)')
xlabel('Input')
set(gca,'FontSize',12,'FontName','Times','fontweight','normal');
set(gcf,'color','w');
yticks(0:0.025/5:0.025)


end

function [Output1,Output2] = ThresholdOutput(Output1,Output2,Low,High)

for m=1:length(Output1)
   Output1(m) = ReturnThresholdValue(Output1(m),Low,High);
   Output2(m) = ReturnThresholdValue(Output2(m),Low,High);
end

end

function y = ReturnThresholdValue(Value,Low,High)
y=2;
    if(Value <= Low(2))
    y=0;
    end

    if(Value >= High(1))
    y=1;
    end

end
function PlotErrorVersusPoints()

B1 = load('Bvector_Output1.mat');
B2 = load('Bvector_Output2.mat');
b1 = B1.T_Output1_Scaled;
b2 = B2.T_Output2_Scaled;
b1 = norm(b1);
b2 = norm(b2);

%% sum of squares of residual
N21 = load("Output2_ResidualError_Points_1.mat");
N22 = load("Output2_ResidualError_Points_2.mat");
N23 = load('Output2_ResidualError_Points_3.mat');
N24 = load("Output2_ResidualError_Points_4.mat");
N25 = load("Output2_ResidualError_Points_5.mat");
N26 = load('ResidualError_Output2_Points_6.mat');
N27 = load('ResidualError_Output2_Points_7.mat');
N28 = load("ResidualError_Output2_Points_8.mat");

N11 = load("Output1_ResidualError_Points_1.mat");
N12 = load("Output1_ResidualError_Points_2.mat");
N13 = load('Output1_ResidualError_Points_3.mat');
N14 = load("Output1_ResidualError_Points_4.mat");
N15 = load("Output1_ResidualError_Points_5.mat");
N16 = load('ResidualError_Output1_Points_6.mat');
N17 = load('ResidualError_Output1_Points_7.mat');
N18 = load("ResidualError_Output1_Points_8.mat");

Errors_Output2 = zeros(8,8);
Errors_Output2(1,:) = N21.ResidualError_Output2;
Errors_Output2(2,:) = N22.ResidualError_Output2;
Errors_Output2(3,:) = N23.ResidualError_Output2;
Errors_Output2(4,:) = N24.ResidualError_Output2;
Errors_Output2(5,:) = N25.ResidualError_Output2;
Errors_Output2(6,:) = N26.ResidualError;
Errors_Output2(7,:) = N27.ResidualError;
Errors_Output2(8,:) = N28.ResidualError;
Errors_Output2 = sqrt(Errors_Output2);


Errors_Output1 = zeros(8,8);
Errors_Output1(1,:) = N11.ResidualError_Output1;
Errors_Output1(2,:) = N12.ResidualError_Output1;
Errors_Output1(3,:) = N13.ResidualError_Output1;
Errors_Output1(4,:) = N14.ResidualError_Output1;
Errors_Output1(5,:) = N15.ResidualError_Output1;
Errors_Output1(6,:) = N16.ResidualError;
Errors_Output1(7,:) = N17.ResidualError;
Errors_Output1(8,:) = N18.ResidualError;
Errors_Output1 = sqrt(Errors_Output1);


colororder({'b','r'})

   

yyaxis left
hold off
plot(1:8,log10(squeeze(sum((Errors_Output1./b1),2))),'b-','Marker','d', ...
    'MarkerFaceColor','b','MarkerSize',8,'linewidth',1.5);
hold on
plot(1:8,log10(squeeze(sum((Errors_Output2/b2),2))),'b--','Marker','.', ...
     'MarkerSize',32,'linewidth',1.5);
hold off
xlabel('Number of sampling points')
yticks(-15:1:0);
ylabel('log_{10}( ||\epsilon||_2 / ||b||_2 )')


yyaxis right
hold off

maxerrorscale =(0.021-0.017);
plot(1:8,max(Errors_Output1.')./maxerrorscale,'r-','Marker','d', ...
    'MarkerFaceColor','r','MarkerSize',8,'linewidth',1.0);
hold on
plot(1:8,max(Errors_Output2.')./maxerrorscale,'r--','Marker','o','MarkerSize',7, ...
         'MarkerFaceColor','r','linewidth',1.0);
hold off
ylabel('max(\epsilon/\epsilon_0)')
yticks(0:0.25:3);
set(gcf,'color','w');
set(gcf,'Position',[100 100 500 500])
set(gca,'FontSize',12,'FontName','Times','fontweight','normal');

legend({'||\epsilon(C_{out})/b||_2', ...
       '||\epsilon(Sum)/b||_2', ...
        'max(\epsilon(C_{out}))/b^*', ...
        'max(\epsilon(Sum))/b^*'}, ...
        'EdgeColor','none')
end
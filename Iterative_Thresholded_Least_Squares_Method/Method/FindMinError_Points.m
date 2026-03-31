function FindMinError_Points()

%% NNz I= 15, N = 8, I =16, N = 7, I =17, N = 6

R1 = load('ResidualErrorSpace_Output1.mat');
R2 = load('ResidualErrorSpace_Output2.mat');

Error1 = squeeze(sum(R1.ResidualIter,1));
Error2 = squeeze(sum(R2.ResidualIter,1));
size(Error1)
NumPoints = [8 7 6];

Residual1 = zeros(8,length(NumPoints));
Residual2 = zeros(8,length(NumPoints));
Offset = 15-1;

for n=1:length(NumPoints)

[~,ind1] = min(squeeze(Error1(Offset+n,:)));
ResidualError = squeeze(R1.ResidualIter(:,Offset+n,ind1));
Residual1(:,n) = ResidualError;

fname = strcat('ResidualError_Output1_Points_',num2str(NumPoints(n)),'.mat');
save(fname,"ResidualError");

[~,ind2] = min(squeeze(Error2(Offset+n,:)));
ResidualError = squeeze(R2.ResidualIter(:,Offset+n,ind2));
Residual2(:,n) = ResidualError;

fname = strcat('ResidualError_Output2_Points_',num2str(NumPoints(n)),'.mat');
save(fname,"ResidualError");

end

colororder({'k','r'})
yyaxis left
plot(NumPoints,squeeze(sum(Residual1,1)),'k-')
hold on
plot(NumPoints,squeeze(sum(Residual2,1)),'k--')
hold off

yyaxis right
plot(NumPoints,max(Residual1),'r-')
hold on
plot(NumPoints,max(Residual2),'r--')
hold off

end
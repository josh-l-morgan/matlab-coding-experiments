


cMean = 1136
cSE = 126.26
cN = 14

eMean = 1136.36
eSE = 126.19
eN = 12

dMean = abs(cMean-eMean);
dSE = abs(cSE-eSE);


cStd = cSE * sqrt(cN)



reps = 10000000



res = zeros(eN,reps);

for r = 1:reps
    res(:,r) = randn(eN,1)*cStd + cMean;    
    
end

rMean = mean(res,1);
rStd = std(res);
rSE = rStd/sqrt(eN);

rdMean = abs(rMean - cMean);
rdSE = abs(rSE - cSE);

rangeSE = [0:.01:100];
rangeMean = [0: 1: 1000];
hRDMean = hist(rdMean,rangeMean);
hRDSE = hist(rdSE,rangeSE);

pMean = sum(rdMean<=dMean)/reps
pSE = sum(rdSE<=dSE)/reps
pBoth = sum((rdMean<=dMean) & (rdSE<=dSE))/reps


subplot(2,1,1)
bar(rangeMean,hRDMean/max(hRDMean))
ylim([0 1])

hold on
scatter(0,dMean)
hold off


subplot(2,1,2)
bar(rangeSE,hRDSE/max(hRDSE))
ylim([0 1])
hold on
scatter(0,dSE)
hold off


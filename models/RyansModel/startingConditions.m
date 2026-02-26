
arborSize = 100;
axNum = 12;
pos = rand(arborSize,3,axNum);

for i = 1:axNum 
    for p = 1 : axNum
        dists = sqrt((pos(:,1,i)-pos(:,1,p)).^2 + (pos(:,2,i)-pos(:,2,p)).^2 + (pos(:,3,i)-pos(:,3,p)).^2);
        meanDist(i,p) = mean(dists);
    end
end
meanDist
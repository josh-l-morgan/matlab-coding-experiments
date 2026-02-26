







tic

        yDif = s.pos(:,1)-s.pos(:,1)';
        xDif = s.pos(:,2)-s.pos(:,2)';
        zDif = s.pos(:,3)-s.pos(:,3)';
        pDif = cat(3,yDif,xDif,zDif);
        
        sumDif = sum(abs(pDif),3);
        dist = sqrt(sum(pDif.^2,3));

toc
tic
    %pullForce = f.pull * (dist/f.pullDist);
    %pullForce = f.pull * (dist/pullDist);%*0+1);;%(1+(dist/pullDist));
    
     pullForce = f.pull * (dist>f.pullDist);
    pullForce = pullForce .* (s.con+s.con');
    vecPull = forceDifVec(pullForce,pDif,sumDif);
    %s.vec = s.vec - vecPull;

toc


%%
forceMat = zeros(s.num,s.num);

tic
flip2 = [2 1];

eDif = s.pos(s.edges(:,1),:)-s.pos(s.edges(:,2),:);
eSumDif = sum(eDif,2);
eDists = sqrt(sum(eDif,2).^2);
pullForce = f.pull * (eDists>f.pullDist);
dimForce = eDif .* repmat(pullForce./eSumDif,[1 3]);

edgeInd = sub2ind([s.num s.num 3],s.edges(:,1),s.edges(:,2));
vecPush = zeros(s.num, 3);
for d = 1:3
    forceMat = forceMat * 0;
    forceMat(edgeInd) = dimForce(:,d);
    vecPush(:,d) = (sum(forceMat,2) + sum(forceMat,1)')/2;
end
toc

% tic
% for i = 1:s.num
%    
%    [a b] = find(s.edge==i);
%    
%    if ~isempty(a)
%        c = flip2(b);
%        partners = sub2ind(
%        
%    end
%     
% end
% 
% 
% toc





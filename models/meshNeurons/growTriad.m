function[s,source] = growTriad(dest,s,e,n,f);


triNodes = s.triads(dest,:);
%targetDist2(triNodes(:)) = 0;
newEdges = [];
lostEdges = [];
%source = find(targetDist2(:,tn) == max(targetDist2(:,tn)),1);
source = find(s.type == 0,1);
if isempty(source)
    [s e n] = makeReserves(s,e,n,100);
    source = find(s.type == 0,1);
end
%growthSites = [growthSites source];

s.pos(source,:) = mean(s.pos(triNodes,:),1);
s.type(source) = s.type(triNodes(1));
s.vec(source,:) = s.vec(triNodes(1),:);
s.canMove(source,:) = 1;%s.canMove(triNodes(1));
s.canCon = repmat(s.type',[s.num 1]) == repmat(s.type,[1 s.num]);
s.readyCon(source) = -10;
s.origin(source) = 1;

%%push
nearNodes = [find(sum(s.con(triNodes,:),1))'; find(sum(s.con(:,triNodes),2))];
nearNodes = setdiff(nearNodes,triNodes);

if ~isempty(nearNodes)
    nearPos = s.pos(nearNodes,:);%cat(3,s.pos(nearNodes,:),s.pos(nearNodes,:),s.pos(nearNodes,:));
    meanNear = mean(nearPos,1);
    
    nDif = s.pos(source,:) - meanNear;
    nSumDif = sum(abs(nDif));
    nDist = sqrt(sum(nDif.^2));
    dPush = nDif / nSumDif;
    pPush = dPush * f.growForce;
    pPush(isnan(pPush)) = 0;
    s.vec(source,:) = s.vec(source,:) + pPush;
    s.pos(source,:) = s.pos(source,:) + (dPush * f.bumpDist/3);
    s.vec(nearNodes,:) = s.vec(nearNodes,:) - ...
        (repmat(pPush,[length(nearNodes) 1])/length(nearNodes));
    
end


%% manage edges
newEdges = cat(1,newEdges,...
    [triNodes' [source; source; source]]);
newEdges = sort(newEdges,2);

breakEdges = sum(s.edges == source,2)>0;
lostEdges = cat(1,lostEdges,s.edges(breakEdges,:));
s.edges = s.edges(~breakEdges,:);

edgeInd = sub2ind([s.num s.num], s.edges(:,1),s.edges(:,2));
s.con = zeros(s.num,s.num);
s.con(edgeInd) = 1;

[allLostTriads allLostDiads] = findLostTriDi(s.triads,s.diads,lostEdges);
s.triads = s.triads(~allLostTriads,:);
s.diads = s.diads(~allLostDiads,:);

[addTri addDi ] = findNewTriads(s.edges,newEdges);
s.triads = cat(1,s.triads,addTri);
s.diads = cat(1,s.diads,addDi);


s.edges = cat(1,s.edges,newEdges);


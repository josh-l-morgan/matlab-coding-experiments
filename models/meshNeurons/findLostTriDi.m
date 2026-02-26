function[allLostTriads allLostDiads] = findLostTriDi(triads,diads,lostEdges);

num = max([triads(:); diads(:); lostEdges(:);]);

lostEdgeInds = sub2ind([num num],lostEdges(:,1),lostEdges(:,2));
if ~isempty(diads)
    diadInds = sub2ind([num num],diads(:,1),diads(:,2));
else
    diadInds = [];
end
allLostDiads = zeros(size(diadInds,1),1);

if ~isempty(triads)
    ti1 = sub2ind([num num],triads(:,1),triads(:,2));
    ti2 = sub2ind([num num], triads(:,2),triads(:,3));
    ti3 = sub2ind([num num], triads(:,1),triads(:,3));
    triadInds = [ti1 ti2 ti3];
else
    triadInds = [];
end

allLostTriads = zeros(size(triadInds,1),1);;

for L = 1:size(lostEdges,1)
    allLostTriads = allLostTriads + sum(triadInds==lostEdgeInds(L),2);
    allLostDiads = allLostDiads + (diadInds == lostEdgeInds(L));
end
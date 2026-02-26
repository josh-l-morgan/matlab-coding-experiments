function[con] = numEdge2BiCon(num,edges);

if ~isempty(edges)
    edgeInd = sub2ind([num num], edges(:,1),edges(:,2));
else
    edgeInd = [];
end
con = zeros(num,num);
con(edgeInd) = 1;
con = con | con';

function[con] = numEdge2Con(num,edges);

if ~isempty(edges)
    edgeInd = sub2ind([num num], edges(:,1),edges(:,2));
else
    edgeInd = [];
end
con = zeros(num,num);
con(edgeInd) = 1;

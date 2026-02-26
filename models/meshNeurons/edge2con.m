function[con] = edge2con(num,edges);

if ~isempty(edges)
    edgeInd = sub2ind([num num], s.edges(:,1),s.edges(:,2));
else
    edgeInd = [];
end
con = zeros(num,num);
con(edgeInd) = 1;

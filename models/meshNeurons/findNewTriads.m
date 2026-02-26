function[addTri addDi  ] = findNewTriads(edges,newEdges);

num = max([edges(:); newEdges(:)]);
if num
    con = zeros(num); conOld = con; conNew = con;
    edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
    newEdgeInd = sub2ind([num num],newEdges(:,1),newEdges(:,2));
    con(edgeInd) = 1;
    con(newEdgeInd) = 1;
    addTri = []; addDi = [];
    for e = 1:size(newEdges,1)
        ed = newEdges(e,:);
        conTo = con(ed(1),:) + con(ed(2),:)+ con(:,ed(1))' + con(:,ed(2))';
        third = find(conTo==2);
        if isempty(third)
            addDi = cat(1,addDi,ed);
        else
            newTri = cat(2,repmat(ed,[length(third) 1]),third');
            addTri = cat(1,addTri,newTri);
        end
    end
    
    if ~isempty(addTri)
        addTri = sort(addTri,2);
        triInd = sub2ind([num num num],addTri(:,1),addTri(:,2),addTri(:,3));
        triInd = unique(triInd);
        [y x z] = ind2sub([num num num], triInd);
        addTri = [y x z];
    end
    
else
    addTri = [];
    addDi = [];
    
end



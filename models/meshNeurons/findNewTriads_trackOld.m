function[addTri addDi isTriad goodTri] = findNewTriads(edges,newEdges);

num = max([edges(:); newEdges(:)]);
isTriad = zeros(size(newEdges,1),1);
if num
    con = zeros(num,'logical'); conOld = con; conNew = con;
    edgeInd = sub2ind([num num],edges(:,1),edges(:,2));
    newEdgeInd = sub2ind([num num],newEdges(:,1),newEdges(:,2));
    conOld(edgeInd) = 1;
    conNew(newEdgeInd) = 1;
    con = (conOld + conNew)>0;
    addTri = []; addDi = [];
    
    for e = 1:size(newEdges,1)
        ed = newEdges(e,:);
        conTo = con(ed(1),:) + con(ed(2),:)+ con(:,ed(1))' + con(:,ed(2))';
        third = find(conTo==2);
        conToOld = conOld(ed(1),:) + conOld(ed(2),:)+ conOld(:,ed(1))' + conOld(:,ed(2))';
        oldThird = find(conToOld==2);
        if isempty(third)
            addDi = cat(1,addDi,ed);
        else
            newTri = cat(2,repmat(ed,[length(third) 1]),third');
            addTri = cat(1,addTri,newTri);
            isTriad(e) = 1 + isempty(oldThird);
            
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

if ~isempty(addTri)
    safeEdgeInd =  sub2ind([num num],newEdges(isTriad == 1,1),newEdges(isTriad == 1,2));
    conSafe = conOld;
    conSafe(safeEdgeInd) = 1;
    
    safe1 = conSafe(sub2ind([num num],addTri(:,1),addTri(:,2)));
    safe2 = conSafe(sub2ind([num num],addTri(:,2),addTri(:,3)));
    safe3 = conSafe(sub2ind([num num],addTri(:,1),addTri(:,3)));
    
    goodTri = safe1 & safe2 & safe3;
else
    goodTri = [];
end


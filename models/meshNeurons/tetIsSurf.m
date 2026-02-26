function[isSurf] = tetIsSurf(s);


%%%k = boundary(s.pos(:,1),s.pos(:,2),s.pos(:,3))
s.bicon = numEdge2BiCon(s.num,s.edges);
isSurf = zeros(length(s.triads),1,'logical');
for tr = 1:length(s.triads)
    triad = s.triads(tr,:);
    fourths = find(sum(s.bicon(triad,:),1)==3);
    fourths = setdiff(fourths,triad);
    
    pts = s.pos(triad,:);
    normal = cross(pts(1,:) - pts(2,:), pts(1,:) - pts(3,:));
    d = pts(1,1)*normal(1) + pts(1,2)*normal(2) + pts(1,3)*normal(3);
    Z = (d - (normal(1)*s.pos(fourths,1)) - (normal(2)*s.pos(fourths,2)))/normal(3);
    
    zdif = s.pos(fourths,3)-Z;
    side = sign(zdif);
    
    if abs(sum(side))== length(side)
        isSurf(tr) = 1;
    end
    
end
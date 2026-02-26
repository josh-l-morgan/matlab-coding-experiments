function[dist] = distMat3D(pos1,pos2);

    yDif = pos1(:,1)-pos2(:,1)';
    xDif = pos1(:,2)-pos2(:,2)';
    zDif = pos1(:,3)-pos2(:,3)'; 
     
    
    dist = sqrt(yDif.^2+xDif.^2+zDif.^2);
  
function[pDif] = dimDif(pos,posB);
%Return differences in three dimensions in the form [n n 3];

if ~exist('posB','var')
    posB = pos;
end


if 1
    yDif = pos(:,1)-posB(:,1)';
    xDif = pos(:,2)-posB(:,2)';
    zDif = pos(:,3)-posB(:,3)';
else
    num = size(pos,1);
    posP1 = permute(pos,[1 3 2]);
    posP2 = permute(pos,[3 1 2]);
    pos1 = repmat(posP1,[1 num 1]);
    pos2 = repmat(posP2,[num 1 1]);
    dif = pos1 - pos2;
    yDif = dif(:,:,1);
    xDif = dif(:,:,2);
    zDif = dif(:,:,3);
end

pDif = cat(3,yDif,xDif,zDif);

%{

failed = 0;
try %if matlab version allows
    yDif = pos(:,1)-pos(:,1)';
    xDif = pos(:,2)-pos(:,2)';
    zDif = pos(:,3)-pos(:,3)';
catch err
    failed = 1;
    
end

if failed;
    posP1 = permute(pos,[1 3 2]);
    posP2 = permute(pos,[3 1 2]);
    pos1 = repmat(posP1,[1 num 1]);
    pos2 = repmat(posP2,[num 1 1]);
    dif = pos1 - pos2;
    yDif = dif(:,:,1);
    xDif = dif(:,:,2);
    zDif = dif(:,:,3);
end

pDif = cat(3,yDif,xDif,zDif);
%}
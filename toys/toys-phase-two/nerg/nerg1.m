colormap gray(255)
while 1
fsize = 100;

largefox = rand(fsize*3);
gkern = gaus3d([10,10,1],3);
largefox = fastCon(largefox,gkern);
fox = largefox(fsize+1:fsize*2,fsize+1:fsize*2);

fox = rand(fsize);
fox = 1-fastCon(fox,gkern);
fox = fox - min(fox(:));
fox = fox / max(fox(:));



siz = size(fox);
ring = zeros(fsize);
past = ring;
ring(:,1) = 1;
ring(:,fsize) = 1;
ring(1,:) = 1;
ring(fsize,:) = 1;
fox = fox + ring*100;

image(fox*255)

a.x = fix(rand*(fsize-2))+2;
a.y = fix(rand*(fsize-2))+2;
colA = [255 0 0];

land = uint8(cat(3,fox,fox,fox)* 100);
image(land)


ly = [-1 1 0 0];
lx = [0 0 -1 1];

while 1
    fox = fox + ring;
    past(a.y,a.x) = past(a.y,a.x) + 1;
    fox(a.y,a.x) = fox(a.y,a.x) + .01;
    land(a.y,a.x,2) = land(a.y,a.x,2)+20;
    ny = ly + a.y;
    nx = lx + a.x;
    nid = sub2ind(siz,ny,nx);
    vals = fox(nid);
    targ = find(vals == min(vals));
    a.y = ny(targ);
    a.x = nx(targ);
    landa = land;
    landa(a.y,a.x,:) = colA;
    image(landa), pause(.01)
    if max(past(:))>20, break, end
end
image(fitH(past))
pause(5)
end





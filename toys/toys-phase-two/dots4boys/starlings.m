colormap gray(256)
fsize = 200;
field = zeros(fsize);

dnum = 2000;

rad = 1;
dx = fix(ones(dnum,1)*fsize)+1;
dy = fix(ones(dnum,1)*fsize)+1;
mx = dx*0;
my = dy *0;
topspeed = 2;

follow = .05;

while 1
    
    ty = dy(1);
    tx = dx(1);
    tmy = my(1);
    tmx = mx(1);
    
    difx = (tx-dx);
    difx = sign(difx)*follow;
    dify = (ty-dy);
    dify = sign(dify)*follow;
    
    my = my + randn(size(my))/10 + dify;
    mx = mx + randn(size(mx))/10 + difx;
    %my = my +tmy/100;
    %mx = mx + tmx/100;
    
    my(my> topspeed) = topspeed;
    my(my<-topspeed) = -topspeed;
    mx(mx>topspeed) = topspeed;
    mx(mx<-topspeed) = -topspeed;
    
    dy = dy+my;
    %(rad *3 * rand(size(dy)))*rand/2;
    dx = dx+mx;
    %(rad *3 * rand(size(dx)))*rand/2;
    
    %my((dy>fsize) | (dy<1))    = -1 * my((dy>fsize) | (dy<1) );
    %mx((dx<1) | (dx>fsize))    = -1 * mx((dx<1) | (dx>fsize));
    
    dy(dy<1) = dy(dy<1)+fsize-1;
    dy(dy>fsize) = dy(dy>fsize)-fsize+1;
    dx(dx<1) = dx(dx<1)+fsize-1;
    dx(dx>fsize) = dx(dx>fsize)-fsize+1;
    dind = sub2ind(size(field),round(dy),round(dx));
    field = field * 0;
    field(dind) = 1;
    
    %dfield = fastCon(field,fspecial('disk',rad));
    dfield = field;
    image(~dfield*150),pause(.01)
    dfield = field * 0;
end



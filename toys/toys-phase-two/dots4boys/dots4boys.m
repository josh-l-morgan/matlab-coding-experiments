colormap gray(256)
fsize = 200;
field = zeros(fsize);

dnum = 1*10^3;

rad = 1;
dx = fix(rand(dnum,1)*fsize)+1;
dy = fix(rand(dnum,1)*fsize)+1;
mx = dx*0;
my = dy *0;
topspeed = 2;

while 1


my = my + randn(size(my))/100;
mx = mx + randn(size(mx))/100;


my(my> topspeed) = topspeed;
my(my<-topspeed) = -topspeed;
mx(mx>topspeed) = topspeed;
mx(mx<-topspeed) = -topspeed;

dy = dy+my;
%(rad *3 * rand(size(dy)))*rand/2;
dx = dx+mx;
%(rad *3 * rand(size(dx)))*rand/2;

my((dy>fsize) | (dy<1))    = 0;%-1 * my((dy>fsize) | (dy<1) );
mx((dx<1) | (dx>fsize))    = 0;%-1 * mx((dx<1) | (dx>fsize));

dy(dy<1) = 1;
dy(dy>fsize) = fsize;
dx(dx<1) = 1 ;
dx(dx>fsize) = fsize;
dind = sub2ind(size(field),round(dy),round(dx));
field = field * 0;
field(dind) = 1;

%dfield = fastCon(field,fspecial('disk',rad));
dfield = field;
image(~dfield*50),pause(.01)
dfield = field * 0;
end



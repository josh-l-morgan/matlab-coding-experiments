fsize = 200;
field = rand(fsize,fsize)*256;
fkern = gaus3d([80,80,1],5);
field = fastCon(field,fkern);
field = fitH(255-field);
colField = uint8(cat(3,field,field,field));
colField2 = colField;

image(colField)

bsize = 11;
ball = zeros(bsize,bsize);
ball(round(bsize/2),round(bsize/2))= 1;
ball = bwdist(ball); 
ball = ball(round(bsize/2),1) - ball + 1;
ball(ball<0) = 0;
ball = ball * 255/max(ball(:));
ball = uint8(cat(3,ball,ball*0,ball*0.5));
image(ball);

wall = fsize-bsize/2;

%% Gradients
[FX FY] = gradient(field);



%%
while 1
y = 20;
x = 20;
[by bx] = ind2sub([size(ball,1),size(ball,2)], find(ball(:,:,1)>50));
oz = by./by;
by = [by;by;by]; bx = [bx;bx;bx]; bz = [oz * 1; oz * 2; oz * 3];
getBall = sub2ind(size(ball),by,bx,bz);
vx = 1;
vy = 0;
for r  = 1:1000000
    
    sy =  FY(round(y),round(x)); sx = FX(round(y),round(x)); %slope
    vx = vx + sx/-5; vy = vy + sy/-5; % velocity
    y = y + vy; x = x + vx; % position
    
    %%Bounce
    if y<(0+bsize),y = bsize; vy = vy*-1; end
    if y>(fsize-bsize),y = fsize-bsize; vy = vy*-1; end
    if x<(0+bsize),x = bsize; vx = vx*-1; end
    if x>(fsize-bsize),x = fsize - bsize; vx = vx*-1; end
    
    my =round(by + y); mx = round(bx + x); % moved ball
    


ballIn = sub2ind(size(colField),my,mx,bz);

colField2 = colField;
colField2(ballIn) = ball(getBall);
image(colField2), pause(.001)

end
end
%% 













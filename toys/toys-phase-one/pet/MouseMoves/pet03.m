'start'
colormap colorcube
clear spritep showsprite sprite color
numsprites=6;
fsize=200;
petr(1:numsprites)=.1;
reps=100000000;
petsize(1:numsprites)=.5;
for s=1:numsprites
[sprite(:,:,s)]=getsprite(s);;
petyx(numsprites,:)=[round(fsize/5)+20*s round(fsize/5)];
end
seg=15*petsize(1,1);
maxspeed=5;
change=maxspeed/10;
speedchange=pi/10;
buff=fix(maxspeed)+1;
stiffness=.3; %conduction of angle
varspeed=0;

field=zeros(fsize)+57; % Clear field
image(field);pause(.01);

mouser=0;
art(1,:)=[fsize/2 fsize/2];
for a=2:7
    art(a,1)=art(a-1,1)-cos(mouser)*seg;
    art(a,2)=art(a-1,2)-sin(mouser)*seg;
end %make art

while 1==1 %rep=1:reps
field=zeros(fsize)+57; % Clear field
field(1:buff,:)=60;field(fsize-buff:fsize,:)=60;
field(:,1:buff)=60;
field(:,fsize-buff:fsize)=60;

varspeed=varspeed+rand*2*speedchange-speedchange;
speed=sin(varspeed)*maxspeed;
mouser=mouser+rand*2*change-change;

%%move 
art(1,1)=art(1,1)+cos(mouser)*speed;
art(1,2)=art(1,2)+sin(mouser)*speed;

%%wall
if art(1,1)>=fsize-buff,mouser=mouser+pi;art(1,1)=fsize-buff;end
if art(1,1)<=buff,mouser=mouser+pi;art(1,1)=buff;end
if art(1,2)>=fsize-buff,mouser=mouser+pi;art(1,2)=fsize-buff;end
if art(1,2)<=buff,mouser=mouser+pi;art(1,2)=buff;end

r(1)=mouser+pi;
for a=2:7 %position articulation points
    ydif=art(a,1)-art(a-1,1);
	xdif=art(a,2)-art(a-1,2); 
    r(a)=atan2(xdif,ydif);
    pully=cos(r(a))*seg; 
    pullx=sin(r(a))*seg;   
    pushy=cos((r(a-1)))*seg; 
    pushx=sin((r(a-1)))*seg;
    stiff=a/10*stiffness;
    y=(pully+pushy*stiff)/2;x=(pullx+pushx*stiff)/2; %combine vectors
	nr=atan2(x,y); %find combined angle
    
    art(a,1)=art(a-1,1)+cos(nr)*seg; 
    art(a,2)=art(a-1,2)+sin(nr)*seg;
       
    %%wall
    if art(a,1)>=fsize-buff,art(a,1)=fsize-buff;end
    if art(a,1)<=buff,art(a,1)=buff;end
    if art(a,2)>=fsize-buff,art(a,2)=fsize-buff;end
    if art(a,2)<=buff,art(a,2)=buff;end

end


for a=2:7 %position sprites
    ydif=art(a-1,1)-art(a,1);xdif=art(a-1,2)-art(a,2); 
    petr(a-1)=atan2(xdif,ydif);
    petyx(a-1,1)=art(a,1)+ydif/2; petyx(a-1,2)=art(a,2)+xdif/2;
end

for nums=1:numsprites %run sprites
    s=7-nums;
    clear showsprite
    [showsprite(:,:),color(:,s)]=transform(sprite(:,:,s),petyx(s,:),petr(s),petsize(s)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,s);
    end %end draw sprite
end %run sprites

image(field)
pause (.01)
end %end reps
'stop'
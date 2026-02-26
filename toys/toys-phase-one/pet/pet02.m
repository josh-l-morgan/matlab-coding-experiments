'start'
colormap colorcube
clear spritep showsprite sprite color
numsprites=6;
fsize=200;
petr(1:numsprites)=.1;
reps=100000000;
petsize(1:numsprites)=.8;
for s=1:numsprites
[sprite(:,:,s)]=getsprite(s);;
petyx(numsprites,:)=[round(fsize/5)+20*s round(fsize/5)];
end
seg=12;
change=.1;

field=zeros(fsize)+57; % Clear field
image(field);pause(.01);

mouser=0;
art(1,:)=[fsize/2 fsize/2];
for a=2:7
    art(a,1)=art(a-1,1)-cos(mouser)*seg;
    art(a,2)=art(a-1,2)-sin(mouser)*seg;
end %make art

for rep=1:reps
field=zeros(fsize)+57; % Clear field

mouser=mouser+rand*2*change-change;

%%move 
art(1,1)=art(1,1)+cos(mouser);
art(1,2)=art(1,2)+sin(mouser);

%%wall
if art(1,1)>fsize-10,mouser=mouser+pi;art(1,1)=fsize-10;end
if art(1,1)<10,mouser=mouser+pi;art(1,1)=10;end
if art(1,2)>fsize-10,mouser=mouser+pi;art(1,2)=fsize-10;end
if art(1,2)<10,mouser=mouser+pi;art(1,2)=10;end

for a=2:7 %position sprites
    ydif=art(a,1)-art(a-1,1);
	xdif=art(a,2)-art(a-1,2); 
    r=atan2(xdif,ydif);
    art(a,1)=art(a-1,1)+cos(r)*seg; 
    art(a,2)=art(a-1,2)+sin(r)*seg;
end

for a=1:7
    field(round(art(a,1)),round(art(a,2)))=45-a;
end

for a=2:7 %position sprites
    ydif=art(a-1,1)-art(a,1);xdif=art(a-1,2)-art(a,2); 
    petr(a-1)=atan2(xdif,ydif);
    petyx(a-1,1)=art(a,1)+ydif/2; petyx(a-1,2)=art(a,2)+xdif/2;
end

for s=1:numsprites %run sprites
    clear showsprite
    %[showsprite(:,:),color(:,s)]=transform(sprite(:,:,s),petyx(s,:),petr(s),petsize(s)); %transform sprite
    [showsprite(:,:),color(:,s)]=transform(sprite(:,:,s),petyx(s,:),petr(s),petsize(s)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,s)*100;
    end %end draw sprite
end %run sprites

image(field)
pause (.01)
end %end reps
'stop'
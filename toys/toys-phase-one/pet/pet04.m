'start'
%%notes
% multiple mice
colormap colorcube
clear spritep showsprite sprite color
numsprites=7;
numtoys=2;
fsize=200;
petr(1:numsprites)=.1;
reps=100000000;
petsize(1:numsprites)=.5;
for s=1:numsprites
[sprite(:,:,s)]=getsprite(s);
petyx(numsprites,:)=[round(fsize/5)+20*s round(fsize/5)];
end
for i=1:numtoys
    [toy(:,:,i)]=toys(i);
end
seg=15*petsize(1,1);
maxspeed=6;
change=maxspeed/10;
speedchange=pi/10;
buff=fix(maxspeed)+1;
stiffness=.3; %conduction of angle
varspeed=0;
ball=[fsize/3; fsize/3; 0; 3;  .8]; %Balls y,x,r,speed
friction=.99;
motive=1; %define mouse start motive
chaseballt=.2; % threshold below which mouse chases ball. 
chaseball=pi; %start chase mood. 
bounce=2;
stuffing=[buff,buff];
motivation=[.5 .5 .5 .5];
busy=0; %busy doing something
numbed=0;gnaw=0; %number of bedding materials
nest=[fsize*4/5 fsize/5]; %place nest


field=zeros(fsize)+57; % Clear field
image(field);pause(.01);

mouser=0;
art(1,:)=[fsize/2 fsize/2];
for a=2:7
    art(a,1)=art(a-1,1)-cos(mouser)*seg;
    art(a,2)=art(a-1,2)-sin(mouser)*seg;
end %make art

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
while 1==1 %rep=1:reps
for rep=1:reps
    field=zeros(fsize)+57; % Clear field
field(1:buff,:)=60;field(fsize-buff:fsize,:)=60;
field(:,1:buff)=60;
field(:,fsize-buff:fsize)=60;

%%%%%%%%%%%%%%%%%%%%%%  Motive  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5
if busy==0
chaseball=chaseball+rand*change/30;
if (sin(chaseball)+1)/2<chaseballt, motive=1;
elseif mod(rep,100)<30, motive=2; end
if motive==1 & numbed<100, motive=2;end
end %if busy

%%%%%%%%%%%%%%%  Target %%%%%%%%%%%%%%%%%
varspeed=varspeed+rand*2*speedchange-speedchange;
speed=sin(varspeed)*maxspeed ; %vary speed
speed=speed* (.5+((sin(rep*2)+1)/4)); %add stride
if motive==1 %go to ball
    ydif=ball(1)-art(1,1);xdif=ball(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    bounce=fix(sin(rep/20)+2);
elseif motive==2; %get bedding
    ydif=stuffing(1)+5-art(1,1);xdif=stuffing(2)+5-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    if sqrt(ydif^2+xdif^2)<5
    gnaw=gnaw+1;
    if gnaw==20
        gnaw=0; motive=3;numbed=numbed+1;
        bedyxr(:,numbed)=[art(1,1),art(1,2),mouser];
        [bedding(:,:,numbed)]=makebed();
    end
    end
elseif motive==3;
    busy=1;
    ydif=nest(1)-art(1,1);xdif=nest(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
     bedyxr(:,numbed)=[art(1,1),art(1,2),mouser];
    if sqrt(ydif^2+xdif^2)<5
     motive=4;busy=1;
     dropd=15+rand*5;
     dropr=rand*2*pi;
     drop(1)=nest(1)+sin(dropr)*dropd;drop(2)=nest(2)+cos(dropr)*dropd;
    end
elseif motive==4
    busy=1;
    ydif=drop(1)-art(1,1);xdif=drop(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
     bedyxr(:,numbed)=[art(1,1),art(1,2),mouser];
    if sqrt(ydif^2+xdif^2)<5
     motive=2;busy=0;
    end
end

mouser=mouser+rand*2*change-change; %jitter direction

%%move mouse
art(1,1)=art(1,1)+cos(mouser)*speed;
art(1,2)=art(1,2)+sin(mouser)*speed;
%%bounce ball
balldist=sqrt((art(1,1)-ball(1))^2+(art(1,2)-ball(2))^2);
if balldist<10*ball(5)
    ball(3)=mouser;ball(4)=speed*bounce;
end
%%move ball
ball(4)=ball(4)*friction;
ball(1)=ball(1)+cos(ball(3))*ball(4);
ball(2)=ball(2)+sin(ball(3))*ball(4);

%%wall
if art(1,1)>=fsize-buff,mouser=pi-mouser;varspeed=1;art(1,1)=fsize-buff;end
if art(1,1)<=buff,mouser=pi-mouser;varspeed=1;art(1,1)=buff;end
if art(1,2)>=fsize-buff,mouser=-mouser;varspeed=1;art(1,2)=fsize-buff;end
if art(1,2)<=buff,mouser=-mouser;varspeed=1;art(1,2)=buff;end
%% ball wall
bbuff=ball(5)*14+ball(4);
if ball(1)>=fsize-bbuff, ball(3)=pi-ball(3); ball(1)=fsize-bbuff-2;end
if ball(1)<=bbuff,ball(3)=pi-ball(3);ball(1)=bbuff;end
if ball(2)>=fsize-bbuff,ball(3)=-ball(3);ball(2)=fsize-bbuff;end
if ball(2)<=bbuff,ball(3)=-ball(3);ball(2)=bbuff;end


%%%%%%%%%%%%%%%%%%%%%%%% Articulation and Sprites %%%%%%%%%%%%%%%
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

%% run bedding
for b=1:numbed
clear showsprite 
[showsprite(:,:),color(:,9)]=transform(bedding(:,:,b),bedyxr(1:2,b),bedyxr(3,b),1); %transform bedding
for i=1:size(showsprite,1) % draw bedding
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,9);
    end
end %end draw bedding
end %numbed

%% run stuffing
clear showsprite 
[showsprite(:,:),color(:,8)]=transform(toy(:,:,2),stuffing,0,1); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,8);
    end
end %end draw sprite

for nums=1:6 %run sprites
    s=7-nums;
    clear showsprite
    [showsprite(:,:),color(:,s)]=transform(sprite(:,:,s),petyx(s,:),petr(s),petsize(s)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,s);
    end %end draw sprite
end %run sprites

%%run ball
clear showsprite 
[showsprite(:,:),color(:,7)]=transform(toy(:,:,1),ball(1:2),ball(3),ball(5)); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,7);
    end
end %end draw sprite
 


image(field)
pause (.01)
end %end reps
end
'stop'
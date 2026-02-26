'start'
%%notes
% multiple mice %paint nearest point%point to point maze navigation
colormap colorcube
clear spritep showsprite sprite color


%% User variables
fsize=200;

%% System variables
numsprites=7;
numtoys=5;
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
maxspeed=10;
change=maxspeed/10;
speedchange=pi/10;
buff=fix(maxspeed)+1;
stiffness=.3; %conduction of angle
cstiffness=stiffness;%current stiffness
varspeed=0;
ball=[fsize/3; fsize/3; 0; 3;  .8]; %Balls y,x,r,speed
friction=.99;
motive=1; %define mouse start motive
chaseballt=.2; % threshold below which mouse chases ball. 
chaseball=pi; %start chase mood. 
bounce=2;
stuffing=[buff,buff];
bottle=[buff+3,fsize/2];
cbottle=bottle;
food=[buff*2 fsize-buff*2 0];
motivate=zeros(20,1);
busy=0; %busy doing something
numbed=0;gnaw=0; %number of bedding materials
nest=[fsize*4/5 fsize/5]; %place nest
bedmap=0; %map new bed if 1
rest=0;resting=0; %zero resting
needrest=0;
lay=30;laying=0; %set laying down up
mapbed=0;
picsource=[fsize/2 fsize-buff];
draw=1; %draw a picture
bunch=200;
cycle=.01; %rate at which motivate changes
play=0;playing=0; %sue up playin
painting=0;eating=0;drinking=0; doing=0;%delays
motive=2;

field=zeros(fsize)+57; % Clear field
bedfield=field;
image(field);pause(.01);
imagefield=field;

%%get image
drawme=uint16(imread('drawme.tif'));
drawme=drawme(:,:,1);
drawme=uint8(drawme*25/256+39);
[imagesizey, imagesizex]=size(drawme);
for y=1:imagesizey,for x=1:imagesizex
        imagefield(fsize/2-fix(imagesizey/2)+y,fsize/2-fix(imagesizex/2)+x)=drawme(y,x);
end,end        
image(imagefield)
drawfield=field*0; %current drawn field
pause(.21)

mouser=0;
art(1,:)=[fsize/2 fsize/2];
for a=2:7
    art(a,1)=art(a-1,1)-cos(mouser)*seg;
    art(a,2)=art(a-1,2)-sin(mouser)*seg;
end %make art

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
while 1==1 %rep=1:reps
for rep=1:reps
needrest=needrest+1;

    %%draw field
    field=zeros(fsize)+57; % Clear field
    field(drawfield~=0)=drawfield(drawfield~=0); %add image
    field(bedfield~=57)=bedfield(bedfield~=57); %add bedmap
field(1:buff,:)=60;field(fsize-buff:fsize,:)=60;
field(:,1:buff)=60;
field(:,fsize-buff:fsize)=60;

%%%%%%%%%%%%%%%%%%%%%%  Motive  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%5
%cycle 1(ball) 2(bed),5(laydown),7(draw),10(drink),11(eat
if numbed>20
if busy==0
motivate(1)=motivate(1)+rand*cycle; %want to play
motivate(2)=motivate(2)+rand*cycle/3;
motivate(5)=motivate(5)+rand*cycle; %lay down
motivate(7)=motivate(7)+rand*cycle*3; %draw
motivate(10)=motivate(10)+rand*cycle; %drink
motivate(11)=motivate(11)+rand*cycle; %eat
motivate(20)=motivate(20)+rand*cycle;
motive=find(motivate==max(motivate)); %find motive
end %if busy
end

%%%%%%%%%%%%%%%  Target %%%%%%%%%%%%%%%%%
varspeed=varspeed+rand*2*speedchange-speedchange;
speed=sin(varspeed)*maxspeed ; %vary speed
speed=speed* (.5+((sin(rep*2)+1)/4)); %add stride
if motive==1 %go to ball
    busy=1;
    if playing==0;play=rand*100;end
    playing=playing+1;
    ydif=ball(1)-art(1,1);xdif=ball(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    bounce=fix(sin(rep/20)+2);
    if playing>play;busy=0;playing=0;motivate(1)=0;end %reset
elseif motive==2; %get bedding
    busy=1;
    ydif=stuffing(1)+5-art(1,1);xdif=stuffing(2)+5-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    if sqrt(ydif^2+xdif^2)<5
    gnaw=gnaw+1;
    if gnaw>20
        gnaw=0;motivate(2)=0; motive=3;numbed=numbed+1;
        bedyxr(:,numbed)=[art(1,1),art(1,2),mouser];
        [bedding(:,:,numbed)]=makebed();
    end
    end
elseif motive==3; %move bedding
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
    mapbed=1;
elseif motive==4 %drop bedding
    busy=1;
    ydif=drop(1)-art(1,1);xdif=drop(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
     bedyxr(:,numbed)=[art(1,1),art(1,2),mouser];
    if sqrt(ydif^2+xdif^2)<5
        mapbed=2;motivate(2)=0;
     motive=2;busy=0;
    end
elseif motive==5 %go to bed
    busy=1;
    ydif=nest(1)-art(1,1);xdif=nest(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    if sqrt(ydif^2+xdif^2)<5
        motive=6
    end
elseif motive==6 %lay down
    busy=1;
    if rest==0,rest=fix(rand*200);end
    resting=resting+1;
    if laying<lay
      laying=laying+1;
      mouser=mouser+.2;  
      speed=.8;
    else speed=0;cstiffness=.01;end
    if resting>rest
    busy=0;resting=0;motive=1;rest=0;laying=0;
    cstiffness=stiffness;needrest=0;motivate(5)=0;
    end
elseif motive==7 %find image difference
    clear maxdif
     busy=1;
    subfield=imagefield-drawfield;
    drawdif=max(max(subfield(imagefield~=57)));
    subfield(imagefield==57)=-100;
    [maxdif(:,1),maxdif(:,2)]=find(subfield==drawdif);
    dmaxdif=sqrt((maxdif(:,1)-art(1,1)).^2+(maxdif(:,2)-art(1,2)).^2);
    fdif=find(dmaxdif==min(dmaxdif));
    tdif=[maxdif(fdif(1),1) maxdif(fdif(1),2)];
    %sdif=size(maxdif,1);tdif=maxdif(1+fix(rand*sdif),:);
    motive=9;
    bunch=bunch+1;
    if bunch>50;motive=8;end
    if painting==0;paint=rand*500;end
    painting=painting+1;
    if painting>paint|drawdif<1;bunch=0;motive=5;motivate(7)=0;busy=0;painting=0; end %reset want to draw
elseif motive==8 %get color
    busy=1;
    ydif=picsource(1)-art(1,1);xdif=picsource(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=maxspeed;
    if sqrt(ydif^2+xdif^2)<5
        motive=9;bunch=0;
    end 
elseif motive==9   %place colors
    busy=1;
    ydif=tdif(1)-art(1,1);xdif=tdif(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=maxspeed;
    if sqrt(ydif^2+xdif^2)<5
        drawfield(tdif(1),tdif(2))=drawfield(tdif(1),tdif(2))+fix(drawdif/3)+1;
        motive=7;
    end
elseif motive==10 %get water
    busy=1;
    if drinking==0,drink=rand*50+50;end
    drinking=drinking+1;
    ydif=bottle(1)+10-art(1,1);xdif=bottle(2)+2-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    if sqrt(ydif^2+xdif^2)<3
    speed=1;
    cbottle(1)=rand*1-.5+bottle(1);
    if drinking>drink
        drinking=0; busy=0;motivate(10)=0;
    end
    end
elseif motive==11 %get food
    busy=1;
    if eating==0,eat=rand*50+50;end
    eating=eating+1;
    ydif=food(1)-art(1,1);xdif=food(2)-art(1,2);
    mouser=atan2(xdif,ydif);
    speed=abs(speed);
    if sqrt(ydif^2+xdif^2)<5
    gnaw=gnaw+1;speed=2;food(3)=food(3)+rand*1-.5;
    if eating>eat
        eating=0; busy=0;motivate(11)=0;
    end
    end
elseif motive==20 %get food
    busy=1;
    if doing==0,do=rand*50+5;end
    doing=doing+1;
    if doing>do
        doing=0; busy=0;motivate(20)=0;
    end    
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  Moving   %%%%%%%%%%%%%%%%%%%%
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
%if rest==0; %if not resting
r(1)=mouser+pi;
for a=2:7 %position articulation points
    ydif=art(a,1)-art(a-1,1);
	xdif=art(a,2)-art(a-1,2); 
    r(a)=atan2(xdif,ydif);
    pully=cos(r(a))*seg; 
    pullx=sin(r(a))*seg;   
    pushy=cos((r(a-1)))*seg; 
    pushx=sin((r(a-1)))*seg;
    stiff=a/10*cstiffness;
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
%end %if not resting


for a=2:7 %position sprites
    ydif=art(a-1,1)-art(a,1);xdif=art(a-1,2)-art(a,2); 
    petr(a-1)=atan2(xdif,ydif);
    petyx(a-1,1)=art(a,1)+ydif/2; petyx(a-1,2)=art(a,2)+xdif/2;
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Draw Scene %%%%%%%%%%%%
%% run source
clear showsprite 
[showsprite(:,:),color(:,8)]=transform(toy(:,:,4),picsource,0,1); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,8);
    end
end %end draw sprite

%% run bedding
if mapbed>0
    if numbed>0
clear showsprite 
[showsprite(:,:),color(:,9)]=transform(bedding(:,:,numbed),bedyxr(1:2,numbed),bedyxr(3,numbed),1); %transform bedding
for i=1:size(showsprite,1) % draw bedding
    if showsprite(i,1)>1 & showsprite(i,2)>1
        if mapbed==1
        field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,9);
        else,bedfield(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,9);end
    end
end %end draw bedding
bedmap=0;
    end,end %if bedmap

%% run stuffing
clear showsprite 
[showsprite(:,:),color(:,8)]=transform(toy(:,:,2),stuffing,0,1); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,8);
    end
end %end draw sprite

%% run food
clear showsprite 
[showsprite(:,:),color(:,8)]=transform(toy(:,:,5),food(1:2),food(3),1); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,8);
    end
end %end draw food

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
 
%% run waterbottle
clear showsprite 
[showsprite(:,:),color(:,8)]=transform(toy(:,:,3),cbottle,0,1); %transform sprite
for i=1:size(showsprite,1) % draw sprite
    if showsprite(i,1)>1 & showsprite(i,2)>1
       field(round(showsprite(i,1)),round(showsprite(i,2)))=color(i,8);
    end
end %end draw water bottle

%subplot(2,1,1)
%image(imagefield)
%subplot(2,1,2)
image(field)
pause (.01)
end %end reps
end
'stop'
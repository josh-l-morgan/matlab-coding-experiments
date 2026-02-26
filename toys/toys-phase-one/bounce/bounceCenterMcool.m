 'start'
while 1==1


xmax=500;
ymax=1000;
bsize=xmax/200;
dis=zeros(xmax,ymax);
sdis=0;
colormap hot

x=rand*xmax;
y=rand*ymax;
xv=(rand*3)+1;
yv=(rand*3)+1;
g=rand*10;
down=rand*0; %gravity
damp=0; %ratio of energy returned when bounced off a wall
mode=0;  %mode=1 prints each move
modeA=1; %random attractors
cluster=1 % amount of screen (screen/cluster) in which attractors are distributed
stop=1 % pauses each image

if modeA==1
    %make attracters
    atr=1+round(rand*2)
    for q=1:atr
        xc(q)=rand*(xmax/cluster)+(xmax-xmax/cluster)/2;
        yc(q)=rand*(ymax/cluster)+(ymax-ymax/cluster)/2;
        g(q)=rand*10
    end
    
  else
    xc(1,1)=xmax/3;
    yc(1,1)=ymax/2;
    xc(2,1)=2*xmax/3;
    yc(2,1)=ymax/2;
end

for tick=1:100000
      
   %down
   yv=yv+down;
   
   for i=1:atr
    [xv,yv]=circ(x,y,xc(i),yc(i),xv,yv,g(i));
   end
    
 %move  
 x=x+xv;
 y=y+yv;
 
 %bounce borders
    if x>xmax
        x=x-xv;
        xv=(0-abs(xv))*damp;
    end
    if y>ymax
        y=y-yv;
        yv=(0-abs(yv))*damp;
    end
    if x<1
        x=x-xv;
        xv=abs(xv)*damp;
    end
    if y<1
        y=y-yv;
        yv=abs(yv)*damp;
    end
   
    sdis=dis(round(x),round(y));
    dis(round(x),round(y))=200;
   
    if mode==1
    image(dis.')
    pause(.0001)
    end
    dis(round(x),round(y))=sdis+1+(10/(sdis+1));

end

image(dis.')
pause(3)
 
end
'stop'
    
    
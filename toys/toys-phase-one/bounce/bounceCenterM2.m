'start'
while 1==1


xmax=500;
ymax=500;
bsize=xmax/200;
dis=zeros(xmax,ymax);
sdis=0;
colormap hot

x=rand*xmax;
y=rand*ymax;
xv=(rand*3)+1;
yv=(rand*3)+1;
g=rand*10;
down=rand*0;
damp=.1;
mode=0;  %mode=1 prints each move
modeA=1; %random attractors


if modeA==1
    %make attracters
    atr=1+round(rand*4)
    for q=1:atr
        xc(q)=rand*(xmax);
        yc(q)=rand*(ymax);
    end
    %}
  else
    xc(1,1)=xmax/3;
    yc(1,1)=ymax/2;
    xc(2,1)=2*xmax/3;
    yc(2,1)=ymax/2;
end

for tick=1:50000
      
   %down
   yv=yv+down;
   
    
   for i=1:atr
    [xv,yv]=circ(x,y,xc(i),yc(i),xv,yv,g);
   end
   
 
   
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
    %bang
    %{
    if x<(xmax/20) & y >ymax-(ymax/20)
        xv=(rand*3)+1;
        yv=0-((rand*10)+1);
    end
    if x>xmax-(xmax/20) & y >ymax-(ymax/20)
        xv=0-((rand)*3)+1;
        yv=0-((rand)*(ymax/30))+1;
    end
    %}

    sdis=dis(round(x),round(y));
    dis(round(x),round(y))=200;
   
    if mode==1
    image(dis.')
    pause(.0001)
    end
    dis(round(x),round(y))=sdis+1+(10/(sdis+1));

end
'image'
%add attractors
for i=1:atr
    dis(round(xc(i)),round(yc(i)))=200;
end %adding attractors

image(dis.')
pause(.00001)
 'done'
end
'stop'
    
    
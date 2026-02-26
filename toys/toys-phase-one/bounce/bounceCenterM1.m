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

xc1=xmax/3;
yc1=ymax/2;
xc2=2*xmax/3;
yc2=ymax/2;
for tick=1:100000
      
   %down
   yv=yv+down;
   
    %circleing 1
   [xv,yv]=circ(x,y,xc1,yc1,xv,yv,g);
   
 %circleing 2
   [xv,yv]=circ(x,y,xc2,yc2,xv,yv,g);
    %end circiling
   
 
   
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
image(dis.')
pause(.00001)
 'done'
end
'stop'
    
    
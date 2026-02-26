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
g=rand*10
down=rand*0
damp=.1
mode=0

for tick=1:100000
      
   %down
   yv=yv+down;
   
    %circleing 1
   xd=x-2*xmax/3;
   yd=y-ymax/2;
   h=sqrt(xd^2+yd^2);
   g=100/((h+1));
   xg=sqrt(abs(g^2/(1+(yd/xd)^2)));
   yg=sqrt(abs(g^2-xg^2));
   if xd<0
        xv=xv+xg;
   else
       xv=xv-xg;
   end
   if yd<0
       yv=yv+yg;
   else
       yv=yv-yg;
   end
 %end circiling1
  
   
    %circleing 2
   xd=x-xmax/3;
   yd=y-ymax/2;
   h=sqrt(xd^2+yd^2);
   g=100/((h+1));
   xg=sqrt(abs(g^2/(1+(yd/xd)^2)));
   yg=sqrt(abs(g^2-xg^2));
   if xd<0
        xv=xv+xg;
   else
       xv=xv-xg;
   end
   if yd<0
       yv=yv+yg;
   else
       yv=yv-yg;
   end
 %end circiling 2
 
   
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

image(dis.')
pause(1) 
end
'stop'
    
    
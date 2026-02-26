xmax=500;
ymax=500;
bsize=xmax/200;
dis=zeros(xmax,ymax);
sdis=0
colormap hot

x=rand*xmax;
y=rand*ymax;
xv=(rand*3)+1;
yv=(rand*3)+1;

bumper=zeros(xmax,ymax);
for xx=1:2
    for yy=ymax-2:ymax
        bumper(xx,yy)=55;
    end
end
while 1==1
    yv=yv+0.1;
    x=x+xv;
    y=y+yv;
    %bounce borders
    if x>xmax
        x=x-xv;
        xv=(0-abs(xv))*0.9;
    end
    if y>ymax
        y=y-yv;
        yv=(0-abs(yv))*0.9;
    end
    if x<1
        x=x-xv;
        xv=abs(xv)*0.9;
    end
    if y<1
        y=y-yv;
        yv=abs(yv)*0.9;
    end
    %bang
    if x<10 & y >ymax-10
        xv=(rand*3)+1;
        yv=0-((rand*10)+1);
    end
    if x>xmax-10 & y >ymax-10
        xv=0-((rand)*3)+1;
        yv=0-((rand)*10)+1;
    end

    sdis=dis(round(x),round(y));
    dis(round(x),round(y))=200;
   
    image(dis.')
    pause(.01)
    dis(round(x),round(y))=sdis+1;

end

    
    
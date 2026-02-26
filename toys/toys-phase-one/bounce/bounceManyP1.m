'start'
while 1==1


xmax=500;
ymax=500;
bsize=xmax/200;
dis=zeros(xmax,ymax);
sdis=0;
colormap hot
numpoints=rand*10+1

    x=zeros(numpoints,1);
    y=zeros(numpoints,1);
    xv=zeros(numpoints,1);
    yv=zeros(numpoints,1);
    gP=zeros(numpoints,1);

for P=1:numpoints
    x(P)=rand*xmax
    y(P)=rand*ymax 
    xv(P)=(rand*3)+1
    yv(P)=(rand*3)+1
    gP(P)=(rand*1)
end

g=rand*10;
damp=.1;
mode=0;  %mode=1 prints each move
cluster=10 % amount of screen (screen/cluster) in which attractors are distributed



    %make attracters
    atr=1%+round(rand*2)
    for q=1:atr
        xc(q)=rand*(xmax/cluster)+(xmax-xmax/cluster)/2;
        yc(q)=rand*(ymax/cluster)+(ymax-ymax/cluster)/2;
        g(q)=rand*10;
    end
 

for tick=1:50000
  for P=1:numpoints
   
	%change velocity for attractors
   for i=1:atr
    [xv(P),yv(P)]=circ(x(P),y(P),xc(i),yc(i),xv(P),yv(P),g(i));
   end
   
	%change velocity for Points
   for np=1:numpoints
       if P~=np
    [xv(P),yv(P)]=circ(x(P),y(P),x(np),y(np),xv(P),yv(P),gP(np));
       end
   end
 
 %move point  
 x(P)=x(P)+xv(P);
 y(P)=y(P)+yv(P);
 
 %bounce borders
    if x(P)>xmax
        x(P)=x(P)-xv(P);
        xv(P)=(0-abs(xv(P)))*damp;
    end
    if y(P)>ymax
        y(P)=y(P)-yv(P);
        yv(P)=(0-abs(yv(P)))*damp;
    end
    if x(P)<1
        x(P)=x(P)-xv(P);
        xv(P)=abs(xv(P))*damp;
    end
    if y(P)<1
        y(P)=y(P)-yv(P);
        yv(P)=abs(yv(P))*damp;
    end %bounce boarders

    sdis=dis(round(x(P)),round(y(P))); %store value
    dis(round(x(P)),round(y(P)))=200; %Point disploay
   
    if mode==1
    image(dis.')
    pause(.0001)
    end
    dis(round(x(P)),round(y(P)))=sdis+1+(10/(sdis+1));
  end %P
end %move once
'image'
%{
%add attractors to image
for i=1:atr
     dis(round(xc(i)),round(yc(i)))=200;
end %adding attractors
%}
image(dis.')
pause(2)
 'done'
end
'stop'
    
    
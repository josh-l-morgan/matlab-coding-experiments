'start'
reps=25;
for rep=1:reps

xmax=500;
ymax=500;
bsize=xmax/200;
dis=zeros(xmax,ymax);
sdis=0;
colormap hot
numpoints=rand*10+1
attractors=dis;
Point=dis;
Store=zeros(xmax,ymax,reps);

for P=1:numpoints
    x(P)=rand*(xmax-16) +8;
    y(P)=rand*(ymax-16)+8; 
    xv(P)=(rand*3)+1;
    yv(P)=(rand*3)+1;
    for xx=x(P)-5:x(P)+5
            for yy=y(P)-5:y(P)+5
                Point(round(xx-xv(P)),round(yy-yv(P)))=20;
                Point(round(xx),round(yy))=200;
                
            end
        end
    
end
subplot(2,3,1)
image(Point)
pause(.001)

g=rand*10;
damp=0;
mode=1;  %mode=1 prints each move
cluster=1.1 % amount of screen (screen/cluster) in which attractors are distributed



    %make attracters
    atr=1+round(rand*4)
    xc=zeros(atr,1);
    yc=zeros(atr,1);
    for q=1:atr
        xc(q)=rand*(xmax/cluster)+(xmax-xmax/cluster)/2;
        yc(q)=rand*(ymax/cluster)+(ymax-ymax/cluster)/2;
        g(q)=rand*10;
        for xx=xc(q)-5:xc(q)+5
            for yy=yc(q)-5:yc(q)+5
                attractors(round(xx),round(yy))=g(q)*6;
            end
        end
    end
    %plot attractors.
    subplot(2,3,4)
    image(attractors.')
    pause(.01)

for tick=1:10000
  for P=1:numpoints
    for i=1:atr
    [xv(P),yv(P)]=circ(x(P),y(P),xc(i),yc(i),xv(P),yv(P),g(i));
   end
   
 
   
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
    end

    
    sdis(P)=dis(round(x(P)),round(y(P)));
    dis(round(x(P)),round(y(P)))=200;
  end %P
   
  %change modes  
  if tick<300
      subplot(1,3,2:3) 
      image(dis.')
       pause(.0001)
  end
  
    
    for P=1:numpoints %mark path for all points
    dis(round(x(P)),round(y(P)))=sdis(P)+1+(10/(sdis(P)+1));
    end

end %move once
'image'
%{
%add attractors to image
for i=1:atr
     dis(round(xc(i)),round(yc(i)))=200;
end %adding attractors
%}
subplot(1,3,2:3)
image(dis.')
pause(4)
 'done'
Storage(:,:,rep)=dis;
end
for rep =1:reps
    subplot(sqrt(reps),sqrt(reps),rep)
    image(Storage(:,:,rep))
    pause(.01)
end
while 1==1
for rep =1:reps
    subplot(1,1,1)
    image(Storage(:,:,rep))
    pause(2)
end
end
'stop'
    
    

%Distance between two points in two dimensions is
%    sqrt((y1-y2)^2+(x1-x2)^2)

for dick = 1:100
size=200
dis=zeros(size)+57;


Px=rand*(size-1)+1
Py=rand*(size-1)+1
Endx=rand*(size-1)+1
Endy=rand*(size-1)+1
Pull1x=rand*(size-1)+1
Pull1y=rand*(size-1)+1
Pull1f=1
velocity=0

for fun = 1:200                             
    %find pull
    dif1x=Endx-Pull1x;
    dif1y=Endy-Pull1y;
    pull1x=Pull1f*dif1x/(abs(dif1x)+abs(dif1y)); %finds force in y direction, sign preserving
    pull1y=Pull1f*dif1y/(abs(dif1x)+abs(dif1y));%finds force in x direction
    
    
    %find path
    difPx=(Endx-Px);
    difPy=(Endy-Py);
      
	forcex=pull1x*(abs(difPy)/(abs(difPx)+abs(difPy))) ;
    forcey=pull1y*(abs(difPx)/(abs(difPx)+abs(difPy)));
    forcexy=sqrt(forcex^2+forcey^2)
    forcexy=forcexy*(difPx*difPy)/abs(difPx*difPy)
    velocity=velocity+forcexy
    
    
	Dirx=velocity*(difPy)/(abs(difPx)+abs(difPy)); %finds force in y direction
    Diry=velocity*(difPx)/(abs(difPx)+abs(difPy)); %finds force in x direction
    
      
    Endx=Endx+Dirx; %*Forcex  %applies force in x
    Endy=Endy-Diry; %*Forcey   %applies force in y
    
    
    dis(fix(Py),fix(Px))=100;
    if Endy>0 & Endx>0 & Endy<=size & Endx<=size
        dis(fix(Endy),fix(Endx))=44;
    end
    dis(fix(Pull1y),fix(Pull1x))=50;
    colormap colorcube
    image(dis)
    pause(.001)

end %fun

end %dick




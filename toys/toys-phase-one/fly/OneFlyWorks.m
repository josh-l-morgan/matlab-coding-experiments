%fly flight
'start'
colormap gray
clf

fsize=500;
field=zeros(fsize,fsize);
path=field;

x=fsize; %starting y position
y=fsize; %starting x position
r=pi; %angle in radians
v=3; %velocity
change=pi/6; %max change in direction 
size=1; %size of fly


for i=1:10000
   
	%new position
   r=r+rand*2* change-change; %new radian radian
   xc=cos(r)*v; yc=sin(r)*v; %find jump
   x=x+xc; y=y+yc;  %jump

	%wall
    if x<=1+size |x>fsize-size | y<=1+size | y>fsize-size
        pause(1), r=r-pi; %stop and turn around
           xc=cos(r)*v; yc=sin(r)*v; %find jump
           x=x+xc; y=y+yc;  %jump
    end %if wall

%print
path(fix(y)-1:fix(y)+1,fix(x)-1:fix(x)+1)=path(fix(y)-1:fix(y)+1,fix(x)-1:fix(x)+1)+10;
field=field*0;
field(fix(y)-1:fix(y)+1,fix(x)-1:fix(x)+1)=100;
field=field+path;
image(field);
pause(.001)

end




'stop'
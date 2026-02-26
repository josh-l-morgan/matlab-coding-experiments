%make a bug that is attracted to light
%bug can tell wheather light is comming from front or back and will turn
%accordingly.  Bug will also accelerate or decellerate depending on
%whether it is facing towards or away from target.
'start'
colormap bone

%user variables
fields=100;
time=500;
bounce=.1; % amount of energy kept when bouncing
grav=.01; %set gravity 
power=0.1; %set rocket power
rspin=pi/8;
drag=.01;
xlight=fields/2;
ylight=10;
viewangle=pi/6;
search=.3; %rate at which bug turns when searching (in radians/time)

%system variables
field=zeros(fields);
x=(fields/2);
y=(fields/2);
xv=0;yv=0;
dir=12*pi/8; %direction bug is facing

for t=1:time

%find angle to light
 anglel=atan((ylight-y)/(xlight-x+.00001));
if xlight-x <0, anglel=pi+anglel;end

%determine which field light is in
anglev=anglel-dir; %Finds angle relative to bug direction
anglev=mod(abs(anglev),pi*2)*anglev/abs(anglev)


if anglev>0
%%rocket1
dir=dir+rspin; %add spin
elseif anglev<0
%%rocket2
dir=dir-rspin; %add spin
else
   dir=dir+search; %spin to search
end
accel=((pi/2-abs(anglev))/(pi/2)); %push forward, pull back

xv=xv+cos(dir)*accel;
yv=yv+sin(dir)*accel;

yv=yv+grav; %add gravity
yv=yv-yv*drag;
xv=xv-xv*drag;
y=y+yv; %move x
x=x+xv; %move y
yy=y-yv; %move trail
xx=x-xv;

%Walls
if x<1 | x>fields,x=x-xv;xv=-xv*bounce;end
if y<1 | y>fields,y=y-yv;yv=-yv*bounce;end

field(fix(yy),fix(xx))=40; %trail
field(fix(y),fix(x))=100; %draw

image(field)
field=zeros(fields);
pause(.1)
end
'stop'
%make a bug that is attracted to light
%bug can tell wheather light is comming from front or back and will turn
%accordingly.  Bug will also accelerate or decellerate depending on
%whether it is facing towards or away from target.
'start'
colormap bone
clear xlight ylight
%user variables
fields=100;
time=500;
bounce=.1; % amount of energy kept when bouncing
grav=.01; %set gravity 
power=1; %set rocket power
rspin=pi/18; %amount bug can spin to face target
drag=.01; %water resistance, determines terminal velocity
xlight(1)=fields/2;
ylight(1)=20;
viewangle=pi/6;
search=.3; %rate at which bug turns when searching (in radians/time)
slowdown=20; %distance at which light intensity slows it down.
brakes=.5; %portion of velocity removed when target is near.

%system variables
field=zeros(fields);
x=(fields/2);
y=(fields/2);
xv=0;yv=0;
dir=12*pi/8; %direction bug is facing
dirv=0;
bug=[0 0 100 0 0; 0 0 100 0 0; 0 100 100 100 0;0 100 100 100 0;100 100 100 100 100];


while 1==1
for t=1:time
    if isempty(xlight(1)),break,end

%find angle to light
 anglel=atan((ylight(1)-y)/(xlight(1)-x+.00001));
if xlight(1)-x <0, anglel=pi+anglel;end

%determine which field light is in
anglev=anglel-dir; %Finds angle relative to bug direction
anglev=mod(abs(anglev),pi*2)*anglev/abs(anglev);


if anglev>0
%%rocket1
dirv=dirv+rspin; %add spin
elseif anglev<0
%%rocket2
dirv=dirv-rspin; %add spin
else
   dirv=dirv+search; %spin to search
end
dir=dir+dirv; %Add spin

accel=((pi/2-abs(anglev))/(pi/2)); %push forward, pull back
accel=accel*power;

%determine distance from target
dist=sqrt((xlight(1)-x)^2+(ylight(1)-y)^2); %find distance
overshoot=sqrt(yv^2+xv^2)/dist; 
if dist<slowdown, xv=xv-power*(abs(xv)/xv)*(1-dist/slowdown);
    yv=yv-power*(abs(yv)/yv)*(1-dist/slowdown);  end


%Change velocity with swimming
xv=xv+cos(dir)*accel;
yv=yv+sin(dir)*accel;

yv=yv+grav; %add gravity
%yv=yv-yv*drag;  %shit
%xv=xv-xv*drag;
y=y+yv; %move x
x=x+xv; %move y
yy=y-yv; %move trail
xx=x-xv;

%Walls
if x<5 | x>fields-5,x=x-xv;xv=-xv*bounce;end
if y<5 | y>fields-5,y=y-yv;yv=-yv*bounce;end


%%Draw bug and field
field(fix(ylight(1)),fix(xlight(1)))=50; %target
%field(fix(yy),fix(xx))=40; %trail
for u=1:5;    field(fix(y+sin(dir)*(1-u)),fix(x+cos(dir)*(1-u)))=20*(6-u);
end %draw tail
field(fix(y),fix(x))=100; %draw

image(field)
field=zeros(fields);
pause(.1)

if dist<1,break,end
end
xlight=rand*(fields-20)+10;
ylight=rand*(fields-20)+10;
end
'stop'

%% Notes
%{
Create target velocity and target angular velocity
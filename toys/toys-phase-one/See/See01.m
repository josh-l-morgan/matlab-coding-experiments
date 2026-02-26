%make a bug that is attracted to light
colormap bone

%user variables
fields=100;
time=300;
bounce=.5; % amount of energy kept when bouncing
grav=.0; %set gravity 
rpower=0.1; %set rocket power
rspin=pi/20;
drag=.001;
xlight=fields/2;
ylight=1;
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
 anglel=atan((ylight-y)/(xlight-x+.00001))
if xlight-x <0, anglel=pi+anglel,end

%determine which field light is in
anglev=anglel-dir %Finds angle relative to bug
dir
anglev=mod(anglev,2*pi)*anglev/abs(anglev)
pause

if abs(anglev)<viewangle & anglev>0
%%rocket1
'r1'
r1dir=dir-pi/6;
xv=xv+cos(r1dir)*rpower;
yv=yv+sin(r1dir)*rpower;
dir=dir-rspin; %add spin
elseif abs(anglev)<viewangle & anglev<0
%%rocket2
'r2'
r2dir=dir+pi/6;
xv=xv+cos(r2dir)*rpower;
yv=yv+sin(r2dir)*rpower;
dir=dir+rspin; %add spin
else
   dir=dir+search; %spin to search
end

yv=yv+grav; %add gravity
yv=yv-yv*drag;
xv=xv-xv*drag;
y=y+yv; %move x
x=x+xv; %move y

%Walls
if x<1 | x>fields,x=x-xv;xv=-xv*bounce;end
if y<1 | y>fields,y=y-yv;yv=-yv*bounce;end

field(fix(y),fix(x))=100;
image(field)
field=zeros(fields);
pause(.1)
end

%fly flight
'start'
colormap gray
clf

fsize=500;
field=zeros(fsize,fsize);
path=field;

flys=2; %= number of flys
x=ones(flys,1)*10; %starting y position
y=ones(flys,1)*fsize-1; %starting x position
x(1,1)=fsize-1; %starting y position
y(1,1)=10; %starting x position
r=ones(flys,1)*pi; %angle in radians
v=ones(flys,1)*3; %velocity
change=pi/8; %max change in direction 
size=1; %size of fly
satisfied(1)=1000000;
satisfied(2)=0;
manuver=pi/20;  %extent to which flight path can be changed.

%system variables                   
seek=zeros(2,1);


for i=1:100000
   for f=1:flys
       seek(f)=seek(f)+1; % get less satisfied
       
	%new position
   r(f)=r(f)+rand*2* change-change; %new radian radian
   xc=cos(r(f))*v(f); yc=sin(r(f))*v(f); %find jump
   x(f)=x(f)+xc; 
   y(f)=y(f)+yc;  %jump

	%wall
    if x(f)<=1+size |x(f)>fsize-size | y(f)<=1+size | y(f)>fsize-size
         r(f)=r(f)-pi; %stop and turn around
           xc=cos(r(f))*v(f); yc=sin(r(f))*v(f); %find jump
           x(f)=x(f)+xc; y(f)=y(f)+yc;  %jump
    end %if wall

    
 %paint
path(fix(y(f))-1:fix(y(f))+1,fix(x(f))-1:fix(x(f))+1)=path(fix(y(f))-1:fix(y(f))+1,fix(x(f))-1:fix(x(f))+1)+5;
field(fix(y(f))-1:fix(y(f))+1,fix(x(f))-1:fix(x(f))+1)=100;
field=field+path;
 
%seek
   end %flys
for f=1:flys %seek
    if seek(f)>satisfied(f) % if time to seek
[sy,sx]=find(field>90) ;
sy2=sy(abs(sy-y(f))>size*2& abs(sx-x(f))>size*2);
sx2=sx(abs(sx-x(f))>size*2& abs(sy-y(f))>size*2 );
if isnan(sy2)==0 & isnan(sx2)==0,  %not overlapping
sy2=mean(sy2);
sx2=mean(sx2);   
diffx=sx2-x(f);diffy=sy2-y(f); %find difference
seekangle=atan(diffy/diffx)+(diffx/abs(diffx))*pi/2-pi/2; %find desired angle
if sqrt(diffx^2 +diffy^2)<5, seekangle=seekangle+pi;end %keeps a safe distance
diffangle=seekangle-r(f); %difference angle
if diffangle<pi, r(f)=r(f)+min(abs(diffangle),abs(manuver))*diffangle/(abs(diffangle));
else r(f)=min(abs(2*pi+diffangle),abs(manuver))*(diffangle/abs(diffangle)); 
end %go the right direction
else seek(f)=0
end % if a number
    end %if satisfied
    
end %flys
%print
image(field);
field=field*0;
pause(.001)


end




'stop'
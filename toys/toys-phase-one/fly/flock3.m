%fly flight
'start'
colormap gray
clf
clear d x y r

fsize=200;
field=zeros(fsize,fsize);                 
path=field;

flys=3; %= number of flys
for f=1:flys;
x(f,1)=rand*(fsize-20)+10; %starting y position
y(f,1)=rand*(fsize-20)+10; %starting x position
r(f,1)=rand*2*pi; %angle in radians
v=ones(flys,1)*2; %velocity
end %make flys
change=pi/40; %max change in direction 
size=1; %size of fly
satisfied(flys)=0;
manuver=pi/20;  %extent to which flight path can be changed.
follow=20;  %distance at which chasing changes to matching

for i=1:100000

   for f=1:flys %seek

    d=sqrt((x-x(f)).^2+(y-y(f)).^2); %make distance vector
close=mean(d);
if close > follow
   
    sx=mean(x(:));sy=mean(y(:));
    sy2=sy;%
    sx2=sx;%
    if isnan(sy2)==0 & isnan(sx2)==0,  %not overlapping
        
        diffx=sx2-x(f);diffy=sy2-y(f); %find difference
        seekangle=atan(diffy/diffx)+(diffx/abs(diffx))*pi/2-pi/2; %find desired angle
         diffangle=seekangle-r(f); %difference angle
         diffangle=mod(diffangle,2*pi);
        if diffangle<pi, r(f)=r(f)+min(abs(diffangle),abs(manuver))*diffangle/(abs(diffangle));
            else r(f)=min(abs(2*pi+diffangle),abs(manuver))*(diffangle/abs(diffangle)); 
         end %go the right direction   
         
        %r(f)=seekangle;
    end % if a number
%}

    else
    target=find(d==min(d(d>0))); %who is the closest
    %r(f)=r(target);
  
    diffangle=mod(r(target)-r(f),2*pi);
    if abs(diffangle)>0
        if diffangle>0 && diffangle < pi
            r(f)=r(f)-diffangle;%(min(manuver,abs(diffangle)));
        else r(f)=r(f)+diffangle;%(min(manuver,abs(diffangle)));
        end
    end
%}

end %if close
     

	%wall
    if x(f)<=1+size | x(f)>fsize-size | y(f)<=1+size | y(f)>fsize-size
    if x(f)<=1+size, r(f)=pi,x(f)=1;end 
    if x(f)>fsize-size, r(f)=-pi;end  
    if y(f)<=1+size ,r(f)=pi/2;end
    if y(f)>fsize-size,r(f)=-1*pi/2;end
        xc=cos(r(f))*v(f); yc=sin(r(f))*v(f); %find jump
        x(f)=x(f)+xc; y(f)=y(f)+yc;  %jump
    else %if wall
    %new position
   r(f)=r(f)+rand*2*change-change; %add random change to radian
   xc=cos(r(f))*v(f); yc=sin(r(f))*v(f); %find jump
   x(f)=x(f)+xc; 
   y(f)=y(f)+yc;  %jump
    end

 %paint
field(fix(y(f)),fix(x(f)))=100;
%pause(.1)

end %flys

r=mod(r,2*pi); %mod out radians

%print
image(field);
field=field*0;
pause(.001)

%}
end




'stop'
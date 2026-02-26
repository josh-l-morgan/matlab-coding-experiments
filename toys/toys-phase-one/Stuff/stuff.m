%% Do some stuff
'play'
colormap gray

fsize=100;

bx=fsize/2; by=fsize/2; %positions
bxv=2; byv=1;  %velocities

p1x=fsize/10;
p2x=fsize-fsize/10;
p1y=fsize/2;
p2y=fsize/2;
pl=10; %Paddle Length
p1v=0;
p2v=0;
points=[0 0];

while 1==1

%%Accelerate ball
bxv=bxv+ .001*(bxv/abs(bxv));
    
    
%% Move Paddles

if by>p1y+pl/2
    p1v=p1v+.1;
else
    p1v=p1v-.1;
end

if by>p2y+pl/2
    p2v=p2v+.1;
else
    p2v=p2v-.1;
end

p1y=p1y+p1v;
p2y=p2y+p2v;

%p1y=by-pl/2;
%p2y=by-pl/2;


%% Bounce Paddles

%%Bounce P1
if bx>=p1x & (bx+bxv)<p1x
    pint=abs(((p1x-bx)/bxv))*byv + by; %find hight where ball intersects paddle
    if pint> p1y & pint< p1y+pl
        bx=p1x+(p1x-bx); bxv=abs(bxv); 
    end %end if crossing y
end %end if crossing x
   
%%Bounce P1
if bx<=p2x & (bx+bxv)>p2x
    pint=abs(((p2x-bx)/bxv))*byv + by; %find hight where ball intersects paddle
    if pint> p2y & pint< p2y+pl
        bx=p2x+(p2x-bx); bxv=-abs(bxv); 
    end %end if crossing y
end %end if crossing x
       
%%Paddle hits walls
if p1y>(fsize-pl), p1y=fsize-pl; p1v=0; end
if p1y<0, p1y=0; p1v=0; end
if p2y>(fsize-pl), p2y=fsize-pl; p2v=0; end
if p2y<0, p2y=0; p2v=0; end

%% Walls

%%Bounce x
if bx+bxv<1, bx=fsize/2; dr=rand-.5; bxv=dr/abs(dr); points(2)=points(2)+1
    p1y=fsize/2-pl/2; p2y=fsize/2-pl/2; pause(1)
elseif bx+bxv>fsize-1 , bx=fsize/2; dr=rand-.5; bxv=dr/abs(dr); points(1)=points(1)+1
    p1y=fsize/2-pl/2; p2y=fsize/2-pl/2; pause(1)
end

%%Bounce y
if by+byv<1, by=1+(1-by); byv=abs(byv); 
elseif by+byv>fsize-1 , byv=-abs(byv);
end


%% Move Ball
bx=bx+bxv;
by=by+byv;

%% Gravity
%byv=byv+.1;

%% Draw Field

field=zeros(fsize);

%%Draw dot
if round(by)<=fsize & round(by)>0 &  round(bx)<=fsize & round(bx)>0
    field(round(by),round(bx))=1;
end

%%Draw Paddles
for i=1:pl
    if round(p1y+i)<=fsize & round(p1y+i)>0 &  round(p1x)<=fsize & round(p1x)>0
        field(round(p1y+i),round(p1x))=1;
    end
    if round(p2y+i)<=fsize & round(p2y+i)>0 &  round(p2x)<=fsize & round(p2x)>0
        field(round(p2y+i),round(p2x))=1;
    end
end %end i


image(field*300),pause(.01)


bx2=bx; by2=by; %backup points
end %loop ball
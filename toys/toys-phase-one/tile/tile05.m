%%very simple tiling program.  
colormap colorcube
'start'

fsize=500;
l=10; %process length
buf=10; %buffer size (homophobic)
field=zeros(fsize)+57;
num=25; %cell number
reps=3000;

%% Draw boarders
field(1:buf,:)=62;
field(fsize-buf:fsize,:)=62;
field(:,fsize-buf:fsize)=62;
field(:,1:buf)=62;

for i = 1:num %seed dots
    ii=i-1
    col(i)=mod(i,38);%fix(rand*37)+1;
    div=sqrt(num);
    row=mod(ii,div);
    co=fix(ii/div);
    seg=(fsize-20)/div;
    field(row*seg+20,co*seg+20+round(mod(row,2)*seg/2))=col(i);    
    %field(fix(rand*(fsize-20))+11,fix(rand*(fsize-20))+11)=col(i);
end

for i=1:reps  % grow

    for cell=1:num
    
%find random length of process process    
[y,x]=find(field==col(cell));
n=size(y,1);
ns=fix(rand*n)+1;
c=field(y(ns),x(ns));

r=rand*2*pi; %find random angle. 
repel=0; %reset repel process
for xs=0:.4:2*buf %check buffer
    for ys=buf:.2:l+buf
        xs2=xs-buf;
        ro=atan2(ys,xs2); %find angle relative to origin
        rN=ro+r; %find new angle
        h=sqrt(xs2^2+ys^2);
        xN=sin(rN)*h;yN=cos(rN)*h;
        if field(round(y(ns)+yN),round(x(ns)+xN))~=57,repel=1;break,end;        
    end
end

if repel==0 %draw process
    for ys=0:.4:l
        xs2=0;
        ro=atan2(ys,xs2); %find angle relative to origin
        rN=ro+r; %find new angle
        h=sqrt(xs2^2+ys^2); 
        xN=sin(rN)*h;yN=cos(rN)*h;
        field(round(y(ns)+yN),round(x(ns)+xN))=c;        
    end
end
    end %run cells


subplot(1,1,1)
%{
if i<5,subplot(2,3,1)
elseif i<20,subplot(2,3,2)
elseif i<60,subplot(2,3,3)    
elseif i<100,subplot(2,3,4)    
elseif i<300,subplot(2,3,5)    
elseif i<3000,subplot(2,3,6)
end
%}
image(field)
pause(.001)
end



'stop'
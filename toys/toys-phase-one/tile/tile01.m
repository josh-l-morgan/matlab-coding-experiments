%%Draw mosaics from fixed cell bodies. 
colormap colorcube
'start'

fsize=200;
l=10; %process length
buf=5; %buffer size (homophobic)
field=zeros(fsize);

%% Draw boarders
field(1:buf,:)=50;
field(fsize-buf:fsize,:)=50;
field(:,fsize-buf:fsize)=50;
field(:,1:buf)=50;

for i = 1:1 %seed dots
    field(fix(rand*(fsize-20))+11,fix(rand*(fsize-20))+11)=100;
end

for i=1:30000  % grow
    
%find random length of process process    
[y,x]=find(field==100);
n=size(y,1);
ns=fix(rand*n)+1;

r=rand*2*pi; %find random angle. 
repel=0; %reset repel process
for xs=0:.4:2*buf
    for ys=buf:.2:l+buf
        xs2=xs-buf;
        ro=atan2(ys,xs2); %find angle relative to origin
        rN=ro+r; %find new angle
        h=sqrt(xs2^2+ys^2);
        xN=sin(rN)*h;yN=cos(rN)*h;
        if field(round(y(ns)+yN),round(x(ns)+xN))>0,repel=1;break,end;        
    end
end

if repel==0
    for ys=0:.4:l
        xs2=0;
        ro=atan2(ys,xs2); %find angle relative to origin
        rN=ro+r; %find new angle
        h=sqrt(xs2^2+ys^2);
        xN=sin(rN)*h;yN=cos(rN)*h;
        field(round(y(ns)+yN),round(x(ns)+xN))=100;        
    end
end


image(field)
pause(.001)
end



'stop'
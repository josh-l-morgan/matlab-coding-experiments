'start'
colormap gray(255)

%make field
fsize=10;
field=zeros(fsize); field2=field;
for x=1:fsize for y=1:fsize
        field(y,x)=1;
end,end

%make dir
dir=zeros(fsize,fsize,2);
for x=1:fsize for y=1:fsize
        dir(y,x,1)=fix(rand*3)-1;dir(y,x,2)=fix(rand*3)-1; %make (-1,-1):(1,1)
end,end

%make weight
weight=zeros(fsize);
for x=1:fsize for y=1:fsize
        weight(y,x)=fix(rand*2)*2-1; %make 1 or -1
end,end

for i=1:10000
    
for y=2:fsize-1,for x=2:fsize-1
        field2(y,x)=field(y,x)+(field(y+dir(y,x,1),x+dir(y,x,2)))*weight(y,x);
    if field2(y,x)>1,field2(y,x)=1;end
    if field2(y,x)<0,field2(y,x)=0;end
end,end


field=field2;
fields(1:fsize,1:fsize,i)=field;
fieldsp(i)=sum(field(:));
for ii=1:i %check for repetition
    if fields(ii)==field,break,end
end


subplot(2,1,1)
image(field*200),
subplot(2,1,2)
plot(fieldsp)
pause(1)
i
end

'stop'
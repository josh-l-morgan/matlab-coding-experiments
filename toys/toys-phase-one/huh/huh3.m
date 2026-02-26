'start'
colormap gray(200)
clear all
rep=0; %registers repetition
cy=0;

%make field
fsize=21;
field=zeros(fsize); field2=field; fields=field;
for x=1:fsize for y=1:fsize
        field(y,x)=rand;
end,end
field(round(fsize/2),round(fsize/2))=100;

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

i=0;
while 1==1
i=i+1;
    
for y=2:fsize-1,for x=2:fsize-1
        field2(y,x)=field(y,x)+(field(y+dir(y,x,1),x+dir(y,x,2)))*weight(y,x);
        %field2(y,x)=field2(y,x)+(field(y-dir(y,x,1),x-dir(y,x,2)))*weight(y,x);
        if abs(field2(y,x)) > 100,  field2(y,x)=100*field2(y,x)/abs(field2(y,x)); end
end,end








%record values
field=field2;
%fields(1:fsize,1:fsize,i)=field>0;
fieldsp(i)=sum(field(:)>0);
fieldm=max(field(:));
fieldh=hist(field(:),-fieldm:(fieldm/100):fieldm);

%{
for ii=1:i-1 %check for repetition
    dif=(fields(:,:,ii)>0)-(field>0);
    if sum(abs(dif(:)))==0,rep=rep+1,break,end
end
if rep==10, cy=cy+1; end %count cycle
%if rep==50, CycleLength=cy, break, end %end program
%}

subplot(2,1,1)
stats=sort(field(:));
range=std(field(:));
image(field+100),
subplot(4,1,4)
plot(fieldsp(i-min(i-1,100):i))
subplot(4,2,6)
plot(fieldh)
subplot(4,2,5)
plot(fieldsp)
pause(.01)
end

'stop'


%{
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%NOTES
cycles come in harmonics of eight



%}





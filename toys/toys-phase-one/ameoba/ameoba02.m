%%ameoba
%simulate cytoplasmic flow for movement
'start'
colormap colorcube



%%Set up variables
reps=5000;
numnodes=20; %number of nodes per blob
fsize=200;
field=zeros(fsize)+57;
blob1f=field*0;
numcon=5; %number of times to repeat convolution
dsize=4; %size of disk for convolution filter.

disk=zeros(dsize);
for x=1:dsize,for y=1:dsize
    %if sqrt((x-(dsize+1)/2)^2+(y-(dsize+1)/2)^2)<(dsize+1)/2;   disk(y,x)=1;
    disk(y,x)=(dsize/2-sqrt((x-(dsize+1)/2)^2+(y-(dsize+1)/2)^2))/(dsize/2);
    disk(disk<0)=0;
end,end
image(disk*40)

%%initiate blob
blob1=rand(numnodes,5);
blob1(:,1:2)=blob1(:,1:2).*10+fsize/2-5;

%%initiate food
food=round(rand(2,1)*(fsize-80)+40);  %pick position for food

%% run reps
for rep=1:reps
    blob1f=blob1f*0;
    rblob=rand(numnodes,3)-.5;
    blob1(:,3:5)=rblob;
    cent1(1)=mean(blob1(:,1));cent1(2)=mean(blob1(:,2));
for n=1:numnodes
    %look
    yd=cent1(1)-blob1(n,1); %y difference to center
    xd=cent1(2)-blob1(n,2); %x difference to center
    distc=sqrt(yd^2+xd^2);
    if distc>rand*100
        blob1(n,3)=abs(yd)/(abs(yd)+abs(xd))*(yd/abs(yd)); %magnitude times direction in y
        blob1(n,4)=abs(xd)/(abs(yd)+abs(xd))*(xd/abs(xd)); %magnitude times direction in x
    elseif  rand>.80, 
            yd=food(1)-blob1(n,1); %y difference to center
            xd=food(2)-blob1(n,2); %x difference to center
            distc=sqrt(yd^2+xd^2);
            blob1(n,3)=abs(yd)/(abs(yd)+abs(xd))*(yd/abs(yd)); %magnitude times direction in y
            blob1(n,4)=abs(xd)/(abs(yd)+abs(xd))*(xd/abs(xd)); %magnitude times direction in 
            if distc<1,food=round(rand(2,1)*(fsize-80)+40); end %pick position for food
    end
    
    %move node
    blob1(n,1)=blob1(n,1)+blob1(n,3);%*blob1(n,5); %scale by sin later
    blob1(n,2)=blob1(n,2)+blob1(n,4);%*blob1(n,5);
    blob1f(round(blob1(n,1)),round(blob1(n,2)))=1; %color blob field
end %run nodes

%draw on field
field=field*0+57;
blob1fd=blob1f;
for con=1:numcon
    blob1fd=conv2(blob1fd,disk,'same');
end
field(food(1),food(2))=100; %draw food
field(blob1fd>1)=blob1fd(blob1fd>1)+40;
image(field), pause(.001)
end %run reps

'stop'

%{
%%notes%%
%%%%%%%%%
use limited number of nodes and then close them to 
turn into blob

blob: 1=y 2=x 3=yc 4=xc 5=s(speed) 



%}
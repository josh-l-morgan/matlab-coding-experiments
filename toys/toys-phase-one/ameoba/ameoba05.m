%%ameoba
%simulate cytoplasmic flow for movement
'start'
colormap colorcube
c=1; %arbitrary counter


%%Set up variables
reps=5000;
numnodes=20; %number of nodes per blob
fsize=200;
field=zeros(fsize)+57;
blob1f=field*0;
numcon=5; %number of times to repeat convolution
dsize=4; %size of disk for convolution filter.
foodnum=10; %number of food dots
ameobasize=50; %number determining distance from center at which nodes return to center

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
food=round(rand(foodnum,2)*(fsize-80)+40);  %pick position for food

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
    if distc>rand*ameobasize
        blob1(n,3)=abs(yd)/(abs(yd)+abs(xd))*(yd/abs(yd)); %magnitude times direction in y
        blob1(n,4)=abs(xd)/(abs(yd)+abs(xd))*(xd/abs(xd)); %magnitude times direction in x
    elseif  rand>.90, %food time
            ydf=food(:,1)-blob1(n,1); %y difference to center
            xdf=food(:,2)-blob1(n,2); %x difference to center
            distcf=sqrt(ydf.^2+xdf.^2); %find distances
            effect=(1./distcf).^2; %calculate effect as decreasing with square of distance
            dic(c)=mean(effect)*fsize^2;c=c+1; %track effects
            if rand<mean(effect)*fsize^2 %Close enought to move you
                meanfy=(sum(food(:,1).*effect))/sum(effect); %find weighted mean food position
                meanfx=(sum(food(:,2).*effect))/sum(effect);
                ydmf=meanfy-blob1(n,1); %find distance to weighted mean
                xdmf=meanfx-blob1(n,2);
                blob1(n,3)=abs(ydmf)/(abs(ydmf)+abs(xdmf))*(ydmf/abs(ydmf)); %magnitude times direction in y
                blob1(n,4)=abs(xdmf)/(abs(ydmf)+abs(xdmf))*(xdmf/abs(xdmf)); %magnitude times direction in 
            end
            if sum(distcf<1)>0,food(distcf<1,:)=round(rand(2,1)*(fsize-80)+40);  end%pick position for food
    
      end %food time
   
    %move node
    blob1(n,1)=blob1(n,1)+blob1(n,3)*3;%*blob1(n,5); %scale by sin later
    blob1(n,2)=blob1(n,2)+blob1(n,4)*3;%*blob1(n,5);
    blob1f(round(blob1(n,1)),round(blob1(n,2)))=1; %color blob field
end %run nodes

%draw on field
field=field*0+57;
blob1fd=blob1f;
for con=1:numcon
    blob1fd=conv2(blob1fd,disk,'same');
end
for f=1:foodnum,field(food(f,1),food(f,2))=100; end %draw food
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
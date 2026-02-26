%%ameoba
%simulate cytoplasmic flow for movement
'start'
colormap colorcube

%%Set up variables
reps=50;
numnodes=20; %number of nodes per blob
fsize=100;
field=zeros(fsize)+57;
blob1f=field*0;
numcon=5; %number of times to repeat convolution
dsize=3; %size of disk for convolution filter.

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

%% run reps
for rep=1:reps
    blob1f=single(blob1f*0);
for n=1:numnodes
    %move node
    blob1(n,1)=blob1(n,1)+blob1(n,3)*blob1(n,5); %scale by sin later
    blob1(n,2)=blob1(n,2)+blob1(n,4)*blob1(n,5);
    blob1f(round(blob1(n,1)),round(blob1(n,2)))=1; %color blob field
end %run nodes

%draw blob
field=field*0+57;
blob1fd=blob1f;
for con=1:numcon
    blob1fd=conv2(blob1fd,disk,'same');
end
field(blob1fd>0)=blob1fd(blob1fd>0)+40;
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
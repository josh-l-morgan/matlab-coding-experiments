'start'
colormap colorcube

%% set up variables
num=10;
fsize=100;
field=zeros(fsize);
dotp=zeros(num,2); %dot position
dotv=zeros(num,2); %dot velocity & speed
reps=2000000000;
buf=5;

%% set up dots
for i=1:num
    dotp(i,1)=rand*(fsize-(2*fsize/10))+fsize/10;
    dotp(i,2)=rand*(fsize-(2*fsize/10))+fsize/10;
    dotv(i,1)=rand;
    dotv(i,2)=rand*2*pi;
end

for rep=1:reps

for i=1:num
    % bounce balls
    dx=(dotp(:,2)-dotp(i,2)).^2;
    dy=(dotp(:,1)-dotp(i,1)).^2;
    d=sqrt(dx+dy);
    hit=find(d>0 & d<2);
    if isempty(hit)==0
    hit=hit(1); %later should do all hits
    xcomp=dx(hit)/(dx(hit)+dy(hit));ycomp=dy(hit)/(dx(hit)+dy(hit)); %find x y component of hit
    yc=cos(dotv(i,2))*dotv(i,1); %find change
    xc=sin(dotv(i,2))*dotv(i,1);
    yb=yc*ycomp;  % find bounce
    xb=xc*xcomp;
    yn=yc-yb; %find new vector for source dot
    xn=xc-xb;
    dotv(i,2)=atan2(xn,yn);   %right order?
    dotv(i,1)=sqrt(yn^2+xn^2); %find number 1 speed
    yc2=cos(dotv(hit,2))*dotv(hit,1); %find change of dot 2
    xc2=sin(dotv(hit,2))*dotv(hit,1);
    yn2=yc2+yb; %bounce second ball
    xn2=xc2+xb;
    dotv(hit,2)=atan2(xn2,yn2); %change number 2 direction
    dotv(hit,1)=sqrt(yn2^2+xn2^2); %find number 2 speed
    end

end
    
%% move dots
for i = 1: num
    % move
    yc=cos(dotv(i,2))*dotv(i,1);
    xc=sin(dotv(i,2))*dotv(i,1);
    dotp(i,1)=dotp(i,1)+yc;
    dotp(i,2)=dotp(i,2)+xc;
    
    % loop wall
    if dotp(i,1)>fsize-buf,dotp(i,1)=buf; end
    if dotp(i,1)<buf,dotp(i,1)=fsize-buf; end
    if dotp(i,2)>fsize-buf,dotp(i,2)=buf; end
    if dotp(i,2)<buf,dotp(i,2)=fsize-buf; end  
    
end


%% display
field=ones(fsize)*57;
for i=1:num
    field(round(dotp(i,1)-1):round(dotp(i,1)+1),round(dotp(i,2)-1):round(dotp(i,2)+1))=i;
end
image(field)
pause(.01)

end %reps

'stop'
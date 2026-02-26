%% try flocking again
'start'
colormap 'gray'
clear fly

% user variables
size=200; %size of field
flys=200; %define number of flys
reps=1000000; %defines number of repeates
swarmsize=30; %define swarm size
friendsize=5;
maxturn=pi/20; %maximum turning 
rchange=.1; %defines random change of flight path
flock=2; %1=nearest neighbor, 2=region, 3=mean

% program variables
field=zeros(size,size); %make field
fly=zeros(flys,3);  %make fly matrix

for f=1:flys %make flys
fly(f,1)=10+rand*(size-20); %random y position
fly(f,2)=10+rand*(size-20); %random x position
fly(f,3)=rand*2*pi;  %random direction
end

while 1==1

field=field*0;
% find center of mass
avey=mean(fly(:,1)); avex=mean(fly(:,2));
for f=1:flys %run flys
   
    fly(f,3)=atan2(sin(fly(f,3)),cos(fly(f,3))); %standard angle
    %find distance to mean
    aved=sqrt((fly(f,1)-avey)^2+(fly(f,2)-avex)^2); 
    %change direction
    if aved>swarmsize
        dify=avey-fly(f,1);difx=avex-fly(f,2);
        target=atan2(difx,dify);
    else 
        flyd=sqrt((fly(:,1)-fly(f,1)).^2+(fly(:,2)-fly(f,2)).^2);
        if flock ==1 %flock to mean
            target=mean(fly(:,3));
        elseif flock==2 %flock to region
            if sum(flyd<friendsize)>1,
            nflyd=fly(flyd(flyd(flyd>0)<friendsize),3);
            target=mean(nflyd);
            end
        else %flock to nearest
        nearby=find(flyd==min(flyd(flyd>0)));
        target=fly(nearby,3);
        end
    end %if outside swarm
        change=target-fly(f,3);
            if abs(change)>maxturn %if use maxturn
            if abs(change)<pi  %normal
                turn=maxturn *(change/abs(change));
            else  %invert
                turn=maxturn *(change/abs(change))*-1;
            end %if invert
        else %if really close
            turn=change;
        end % change> maxturn -----how far to turn
        fly(f,3)=fly(f,3)+turn(1,1);

    
    
    %random change of direction
    fly(f,3)=fly(f,3)+rand*rchange-rchange/2;
    
    %move fly
    fly(f,1)=fly(f,1)+cos(fly(f,3));
    fly(f,2)=fly(f,2)+sin(fly(f,3));
    %walls
    if fly(f,1)<=1,fly(f,3)=0;fly(f,1)=1;end
    if fly(f,1)>=size,fly(f,3)=2*pi/2;fly(f,1)=size;end
    if fly(f,2)<=1,fly(f,3)=pi/2;fly(f,2)=1;end
    if fly(f,2)>=size,fly(f,3)=3*pi/2;fly(f,2)=size;end
    
    
    field(fix(fly(f,1)),fix(fly(f,2)))=100; %print fly
       
end %end flys

image(field);
pause(.001)
end %do forever






'stop'
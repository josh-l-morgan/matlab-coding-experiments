%% make crawling bugs
'start'
colormap colorcube

%% Bug info
% 1=ypos, 2=xpo

%user variables
numbugs=3;
fsize=100;
reps=100000000;
speed=1; %standard speed
growfood=.2; %rate at which food grows
maxenergy=[1000,500,200]; %max[health, capacity, energy]
daylength=100; %day length
burn=100; %percent of energy burnt
foodvalue=30;
transfer=.1; %normal energy transfer rate
rest=10; %multiplyer for energy transfer while resting
cansee=20; %how far can they see
curve=1; %search variablity


%system variables
bugs=zeros(numbugs,3);
field=zeros(100)+57;
motive=zeros(numbugs,3)

%make bugs
for i=1:numbugs
    xpos(i)=rand*(fsize-2)+1;
    ypos(i)=rand*(fsize-2)+1;
    energy(i,:)=[500;100;100];  %[health, capacity, energy]
    xhome(i)=rand*(fsize-2)+1;
    yhome(i)=rand*(fsize-2)+1;
    motive(i,:)=[3;0;.5];
    goangle(i)=0; %direction to go
end

%paint walls
field(1,1:fsize)=60; field(fsize,1:fsize)=60;
field(1:fsize,1)=60; field(1:fsize,fsize)=60;


for rep=1:reps
    [yfood,xfood]=find(field==50);
    for i=1:numbugs
        go=0; trans=transfer;
        if energy(i,1)>0 %if alive
            
            %% motivate
            motive(i,2)=(maxenergy(2)-energy(i,2))/maxenergy(2); %how hungry
            motive(i,3)=(maxenergy(3)-energy(i,3))/maxenergy(3); %how tired
            motive(i,1)=find(motive(i,:)==max(motive(i,2:3)),1,'first'); %find state
            
            
        if motive(i,1)==2 %find food
            if sum(sum(field==50))>0; %if theres food
            dfood=sqrt((yfood(:)-ypos(i)).^2+(xfood(:)-xpos(i)).^2); % distance to food
            if min(dfood)<cansee
            closest=find(dfood==min(dfood));%nearest food
            closest=closest(1,1);
            xdif=xfood(closest)-xpos(i);ydif=yfood(closest)-ypos(i);
            go=min(speed,min(dfood));
            goangle(i)=atan2(xdif,ydif);
            else
                goangle(i)=goangle(i)+rand*2*curve-curve;
                go=speed;
            end %if can see food
            end % end if theres food
        elseif motive(i,1)==3 %% Go Home
            if field(round(ypos(i)),round(xpos(i)))==56;
                trans=trans*rest;end %increase inergy transfer
            xdif=xhome(i)-xpos(i);ydif=yhome(i)-ypos(i);
            dhome=sqrt(xdif^2+ydif^2);
            go=min(speed,dhome);
            goangle(i)=atan2(xdif,ydif);
        end %end motive
        
                
        %manage energy
        energy(i,2)=min(energy(i,2),maxenergy(2)); %cap capacity
        if energy(i,2)>0, energy(i,2)=energy(i,2)-trans;energy(i,1)=energy(i,1)+trans;end
        if energy(i,3)<maxenergy(3), energy(i,1)=energy(i,1)-trans;energy(i,3)=energy(i,3)+trans;end
        energy(i,1)=min(energy(i,1),maxenergy(1)); %cap health
        
        
        
        %move  
        if energy(i,3)>0
        field(round(ypos(i)),round(xpos(i)))=57;
        xpos(i)=xpos(i)+sin(goangle(i))*go;
        ypos(i)=ypos(i)+cos(goangle(i))*go;
        if field(round(ypos(i)),round(xpos(i)))==50,
            energy(i,2)=energy(i,2)+foodvalue;end %eat 
        if field(round(ypos(i)),round(xpos(i)))==60,
                    xpos(i)=xpos(i)+sin(goangle(i))*-go;
                    ypos(i)=ypos(i)+cos(goangle(i))*-go; 
                    goangle(i)=goangle(i)+pi;
        end %hit wall
        field(round(ypos(i)),round(xpos(i)))=100;
        energy(i,3)=energy(i,3)-abs(go)*burn/100;
        end %if you have energy
        
        end %if alive
        end %run numbugs

for i=1:numbugs %draw homes
field(round(yhome(i)),round(xhome(i)))=56;
end %draw homes  
 

%% grow food
if rand*1/growfood<sin(rep*2*pi/daylength) %make food
    xfood=round(rand*(fsize/5)+fsize*2/5);
    yfood=round(rand*(fsize/5)+fsize*2/5);
    if field(xfood,yfood)==57,field(xfood,yfood)=50;end
end %make food

energy   
motivate
image(field)
pause(.001)
end %reps




'stop'
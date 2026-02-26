%% make crawling bugs
'start'
colormap colorcube
clear motivate motive energy yhome xpos ypos xhome speed goangle pop growth
%% write new homes, hunter, evolve, hibernation stasis

%user variables
numbugs=3;
fsize=100;
reps=100000000;
maxspeed=1; %standard speed
growfood=2; %rate at which food grows
maxfood=300; %amount of food grown
maxenergy=[1000,300,300]; %max[health, capacity, energy]
daylength=10; %day length
burn=1; %percent of energy burnt
foodvalue=50;
transfer=.5; %normal energy transfer rate
rest=5; %multiplyer for energy transfer while resting
cansee=20; %how far can they see
curve=1; %search variablity
tolerance=.01; %difference needed to change motivational states
breed=2/3; % health level at which you breed
invest=2/10; %proportion of max health invested in kids
sap=maxenergy(1)/10000; %
crowd=3;  %number of bugs triggering new home


%system variables
bugs=zeros(numbugs,3);
field=zeros(100)+57;

%make bugs
for i=1:numbugs
    xpos(i)=rand*(fsize-2)+1;
    ypos(i)=rand*(fsize-2)+1;
    energy(i,:)=[100;100;100];  %[health, capacity, energy]
    xhome(i)=rand*(fsize-40)+20;
    yhome(i)=rand*(fsize-40)+20;
    motivate(i,:)=[0;0;0];
    motive(i)=1;
    goangle(i)=0; %direction to go
    speed(i)=maxspeed;
    age(i)=0;
end

%paint walls
field(1:3,1:fsize)=60; field(fsize-3:fsize,1:fsize)=60;
field(1:fsize,1:3)=60; field(1:fsize,fsize-3:fsize)=60;


for rep=1:reps
    [yfood,xfood]=find(field==50);
    for i=1:numbugs
        go=0; trans=transfer;
        if energy(i,1)>0 %if alive
            age(i)=age(i)+1; %age
            
            %% stimulus motivate
            closefood=2*fsize;
            if sum(sum(field==50))>0; %if theres food
            dfood=sqrt((yfood(:)-ypos(i)).^2+(xfood(:)-xpos(i)).^2); % distance to food
            if min(dfood)<cansee
            closefood=min(dfood);%nearest food
            end,end %if theres food
            dhome=sqrt((xpos(i)-xhome(i))^2+(ypos(i)-yhome(i))^2); %distance to home
            if closefood>cansee,closefood=2*cansee;end; %if cant see food
            dhome=min(dhome,cansee);% if home is far away
            %% internal motivate
            motivate(i,1)=(maxenergy(2)-energy(i,2))/maxenergy(2); %how hungry
            motivate(i,2)=(maxenergy(3)-energy(i,3))/maxenergy(3); %how tired
            motivate(i,1)=motivate(i,1)-closefood/cansee; %factor in stimuli
            motivate(i,2)=motivate(i,2);  %factor in stimuli
            %% evaluate motivational state
            motive(i)=find(motivate(i,:)==max(motivate(i,:)),1,'first'); %find state
                    
            if energy(i,1)>breed*maxenergy(1),
            motive(i)=3;end %breed
            if motive(i)==3,
            xshared=find(xhome(energy(:,1)>0)==xhome(i));
            yshared=find(yhome(energy(:,1)>0)==yhome(i));
            shared=0;
            for s=1:size(xshared,2), if sum(yshared(yshared==xshared(s)))>0,shared(s)=xshared(s);end,end
            if sum(shared>0)>=crowd;motive(i)=4;end;
            end %motive ==3
            
            if energy(i,2)<0,motive(i)=1;end %if bely empty
            if energy(i,1)<maxenergy(1)/10,motive(i)=1;end %find food if dying
             
            
        if motive(i)==1 %find food
            move=1; %move
            if sum(sum(field==50))>0; %if theres food
            dfood=sqrt((yfood(:)-ypos(i)).^2+(xfood(:)-xpos(i)).^2); % distance to food
            if min(dfood)<cansee
            closest=find(dfood==min(dfood));%nearest food
            closest=closest(1,1);
            xdif=xfood(closest)-xpos(i);ydif=yfood(closest)-ypos(i);
            go=min(speed(i),min(dfood));
            goangle(i)=atan2(xdif,ydif);
            else
                goangle(i)=goangle(i)+rand*2*curve-curve;
                go=speed(i);
            end %if can see food
            end % end if theres food
        elseif motive(i)==2 %% Go Home
            move=1; %dont move
            if field(round(ypos(i)),round(xpos(i)))==56;
                trans=trans*rest;move=0;energy(i)=energy(i)+sap/2;
            end %increase inergy transfer
            xdif=xhome(i)-xpos(i);ydif=yhome(i)-ypos(i);
            dhome=sqrt(xdif^2+ydif^2);
            go=min(speed(i),dhome);
            goangle(i)=atan2(xdif,ydif);
        elseif motive(i)==3 %% breed
            move=1; %dont move
            if sum(energy(:,1)<0)>0
            oldbug=find(energy(:,1)<0,1,'first');
            numbug=min(oldbug,numbug+1);
            else, numbugs=numbugs+1;numbug=numbugs;
            end %if empty
            xpos(numbug)=xpos(i);
            ypos(numbug)=ypos(i);
            energy(numbug,:)=[maxenergy(1)*invest/3;maxenergy(1)*invest/3;maxenergy(1)*invest/3];  %[health, capacity, energy]
            energy(i,1)=energy(i,1)-invest*maxenergy(1);
            xhome(numbug)=xhome(i);
            yhome(numbug)=yhome(i);
            motivate(numbug,:)=[1;0;0];
            motive(numbug)=2;
            motivate(i,3)=0;motive(i)=2;
            goangle(numbug)=0; %direction to go
            speed(numbug)=maxspeed;
            age(numbug)=0;
        elseif motive(i)==4 %%make new home
            move=1;
            if sqrt((xpos(i)-xhome(i))^2+(ypos(i)-yhome(i))^2)>fsize/4% if far away
                xhome(i)=xpos(i);yhome(i)=ypos(i); %make new home
                energy(i,1)=energy(i,1)-maxenergy(1)*invest
            else, 
                goangle(i)=goangle(i)+rand*2*curve-curve;
                go=speed(i);
            end %keep moving
        end %end motive
        
                
        %manage energy
        energy(i,2)=min(energy(i,2),maxenergy(2)); %cap capacity
        if energy(i,2)>0, 
            if energy(i,1)<maxenergy(1), energy(i,2)=energy(i,2)-trans;energy(i,1)=energy(i,1)+trans;end
            if energy(i,3)<maxenergy(3), energy(i,2)=energy(i,2)-trans;energy(i,3)=energy(i,3)+trans;end
            elseif energy(i,3)<maxenergy(3)/2, energy(i,1)=energy(i,1)-trans;energy(i,3)=energy(i,3)+trans;  
        end
        energy(i,:)=energy(i,:)-sap; %Constant energy sap. 
        
        %move  
        if energy(i,3)>0 && move==1;
        speed(i)=maxspeed/10+maxspeed*energy(i,3)/maxenergy(3);
        field(round(ypos(i)),round(xpos(i)))=57;
        xpos(i)=xpos(i)+sin(goangle(i))*go;
        ypos(i)=ypos(i)+cos(goangle(i))*go;
        if field(round(ypos(i)),round(xpos(i)))==60, %hit wall
                    xpos(i)=xpos(i)+sin(goangle(i))*-go;
                    ypos(i)=ypos(i)+cos(goangle(i))*-go; 
                    goangle(i)=goangle(i)+pi;
        end %hit wall
        if field(round(ypos(i)),round(xpos(i)))==50,
           energy(i,2)=energy(i,2)+foodvalue;end %eat 
        field(round(ypos(i)),round(xpos(i)))=100;
        energy(i,3)=energy(i,3)-abs(go)*burn/100;
        end %if you have energy
        
        
        end %if alive
        end %run numbugs

for i=1:numbugs %draw homes
field(round(yhome(i)),round(xhome(i)))=56;
end %draw homes  
 

%% grow food
for i=1:fix(growfood)
if rand*1/growfood<sin(rep*2*pi/daylength) %make food
    xfood=round(rand*(fsize-4)+2);
    yfood=round(rand*(fsize-4)+2);
    if field(xfood,yfood)==57,field(xfood,yfood)=50;end
end %make food
end
%% kill off some food
[yallfood,xallfood]=find(field==50);
if size(yallfood,1)/maxfood>rand*10   
    dieoff=fix(rand*(size(yallfood,1)))+1;
    field(yallfood(dieoff),xallfood(dieoff))=57;
end

pop(rep)=sum(energy(:,1)>0);
subplot(2,1,1)
image(field)
subplot(2,1,2)
plot(pop)
pause(.01)


if mod(rep,10)==0,
  energy
    pause(.01),
end
%}
end %reps




'stop'
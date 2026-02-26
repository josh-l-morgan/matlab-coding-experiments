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
maxcapacity=1000; %maximum energy allowed in temporary storage. 
maxenergy=300; %maximum allowable energy
daylength=100; %day length
burn=10; %percent of energy burnt
foodvalue=100;

%system variables
bugs=zeros(numbugs,3);
field=zeros(100)+57;
motive=zeros(numbugs,3)

%make bugs
for i=1:numbugs
    xpos(i)=rand*(fsize-2)+1;
    ypos(i)=rand*(fsize-2)+1;
    energy(i,:)=[500;500;500];  %[health, capacity, energy]
    xhome(i)=rand*(fsize-2)+1;
    yhome(i)=rand*(fsize-2)+1;
    motive(i,:)=[3;0;.5];
end



for rep=1:reps
    [yfood,xfood]=find(field==50);
    for i=1:numbugs
        go=0;
        if energy(i,1)>0 %if alive
            
            %% motivate
            motive(i,2)=(maxcapacity-energy(i,2))/maxcapacity; %how hungry
            motive(i,1)=find(motive(i,:)==max(motive(i,2:3)),1,'first'); %find state
            
            
        if motive(i,1)==2 %find food
            if sum(sum(field==50))>0; %if theres food
            dfood=sqrt((yfood(:)-ypos(i)).^2+(xfood(:)-xpos(i)).^2); % distance to food
            closest=find(dfood==min(dfood));%nearest food
            closest=closest(1,1);
            xdif=xfood(closest)-xpos(i);ydif=yfood(closest)-ypos(i);
            go=min(speed,min(dfood));
            goangle=atan2(xdif,ydif);
            end % end if theres food
        elseif motive(i,1)==3 %% Go Home
            xdif=xhome(i)-xpos(i);ydif=yhome(i)-ypos(i);
            dhome=sqrt(xdif^2+ydif^2);
            go=min(speed,dhome);
            goangle=atan2(xdif,ydif);
        end %end motive
        
                
        %manage energy
        energy(i,2)=min(energy(i,2),maxcapacity); %cap capacity
        if energy(i,2)>0, energy(i,2)=energy(i,2)-1;energy(i,1)=energy(i,1)+1;end
        if energy(i,3)<maxenergy, energy(i,1)=energy(i,1)-1;energy(i,3)=energy(i,3)+1;end
                
        %move  
        field(fix(ypos(i)),fix(xpos(i)))=57;
        xpos(i)=xpos(i)+sin(goangle)*go;
        ypos(i)=ypos(i)+cos(goangle)*go;
        if field(fix(ypos(i)),fix(xpos(i)))==50,
            energy(i,2)=energy(i,2)+foodvalue;end %eat 
        field(fix(ypos(i)),fix(xpos(i)))=100;
        energy(i,3)=energy(i,3)-abs(go)*burn/100;
        
        end %if alive
        end %run numbugs
    for i=1:numbugs %draw homes
field(fix(yhome(i)),fix(xhome(i)))=56;
end %draw homes  
 

%% grow food
if rand*1/growfood<sin(rep*2*pi/daylength) %make food
    xfood=fix(rand*(fsize/5)+fsize*2/5);
    yfood=fix(rand*(fsize/5)+fsize*2/5);
    if field(xfood,yfood)==57,field(xfood,yfood)=50;end
end %make food

energy        
image(field)
pause(.001)
end %reps




'stop'
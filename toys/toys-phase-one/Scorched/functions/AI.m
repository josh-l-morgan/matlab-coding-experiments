function[AIangle,AIpower,AIammo]=AI(Turn,TankPos,TankHealth,TankCash,Agra,Previous,field,TankAngle,Challenge)
%%Tank AI
%%Should concider Agra and health and proximity. 
%%Difficulty setting should randomize power
%%AI types should included novice (new memory),experienced(old memory), and calc


%%Motion Equasions
%{
x=xv*steps;
y=yv*steps-1/2*.1*steps^2
steps=x/xv;

y=(x*cos(a)*p)/(sin(a)*p-1/2*x^2/(sin(a)*p)^2


t=x/(sin(a)*p)

%}


AIammo=1;
g=.1;

Targets=find(1:size(TankPos,1)~=Turn);
Target=Targets(fix(rand*size(Targets,2))+1);
Field=Display(field,TankPos,TankAngle,TankHealth,Turn);



%% Find angle
Dif=TankPos(Target,:)-TankPos(Turn,:); %find difference to target
tangle=atan2(Dif(2),Dif(1)); %find starting angle;
Dir=tangle/abs(tangle); %positive or negative direction
if abs(tangle)>pi/2,
    tangle=(pi/2)*Dir;
end

%%Run angles
%for a=tangle:-Dir*.1:.1*Dir
y=Dif(1); x=Dif(2);
for a=pi/2*Dir:-Dir*.1:.1*Dir

    %% Find correct Power
    t=1:5000; %creat times
    px=x./(sin(a)*t);
    py=(y+.5*g*t.^2)./(cos(a)*t);
    pDif=abs(px-py);
    targ=find(pDif==min(pDif),1);
    p=(px(targ)+py(targ))/2;
    
    
    %% Test Ground
    hit=0;sumall=0;
    for xf=Dif(2)/abs(Dif(2)):Dif(2)/abs(Dif(2)):Dif(2)-3*Dif(2)/abs(Dif(2))
        h=(xf*cos(a)*p)/(sin(a)*p)-.5*g*(xf^2/(sin(a)*p)^2);
        h=h+TankPos(Turn,1);
        h=round(h);h=max(h,1); h=min(h,size(field,1));
        sumall=sumall+1;
        hit=hit+field(round(h),TankPos(Turn,2)+xf);
    end %run across x
    close=abs(Dif(1)-(x*cos(a)*p)/(sin(a)*p)-.5*g*(x^2/(sin(a)*p)^2));
    if hit==0  ,break,end
end

%%Test Stats
%p=sqrt(Dif(2)*grav/sin(2*a));
AIpower=p*70+round(randn*(50-(5*Challenge)));
AIpower=max(1,min(AIpower,1000));
AIangle=a*180/pi;



end
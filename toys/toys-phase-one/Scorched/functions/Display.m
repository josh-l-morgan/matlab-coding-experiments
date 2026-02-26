function[space]=Display(field,TankPos,TankAngle,TankHealth,Turn)

%% LandScape
space=field*0;
space(field==1)=0;
space(field==0)=10;

%% Draw Tanks

Tank = [    0 0 0 0 1 0 0 0 0 0 ;
            0 0 0 1 1 1 1 0 0 0 ;
            0 0 0 1 1 1 1 0 0 0 ;
            1 1 1 1 1 1 1 1 1 1 ;
            1 1 1 1 1 1 1 1 1 1 ;
            0 1 1 1 1 1 1 1 1 0 ; ];

Wreckage=[  0 0 0 0 0 0 0 0 0 0 ;
            0 0 0 0 0 0 0 0 0 0 ;
            0 0 0 0 0 0 0 0 0 0 ;
            0 0 0 0 0 0 0 0 0 0 ;
            0 0 1 0 0 1 0 0 0 0 ;
            0 1 1 1 1 1 0 1 1 0 ; ];

for i = 1: size(TankPos,1)
    if i==Turn, col=200;else, col=i+11; end % assign color
    if TankHealth(i)<=0, DTank=Wreckage;else DTank=Tank; end
    [y,x]=find(flipud(DTank));% vectorize
    y=round(y+TankPos(i,1)-size(DTank,1)/2); % move to position
    x=round(x+TankPos(i,2)-size(DTank,2)/2);
    yx=[y x]; % concatinate
    yx=yx(yx(:,1)>0,:); % exclude off map
    yx=yx(yx(:,2)>0,:);
    yx=yx(yx(:,1) <= size(field,1),:); % exclude off map
    yx=yx(yx(:,2) <= size(field,2),:);
    for t=1:size(yx,1) %stupid
            space(yx(t,1),yx(t,2))=col;
    end
    %%Draw Barrel
    if TankHealth(i)>0 %if alive
    for b=1:10
        by=round(TankPos(i,1)+cos(TankAngle(i)*pi/180)*b);
        bx=round(TankPos(i,2)+sin(TankAngle(i)*pi/180)*b);
        if by>0 && bx>0 && bx<=size(space,2) && by<=size(space,1)
            space(by,bx)=col;
        end
    end %run barrel
    end %draw barrel if alive
end


function[Tank,TankPos,TankHealth,TankAngle] = MakeTanks(field,TankNum)
%% Draw Tank


% Build tank design
Tank = [    0 0 0 0 1 0 0 0 0 0 ;
            0 0 0 1 1 1 1 0 0 0 ;
            0 0 0 1 1 1 1 0 0 0 ;
            1 1 1 1 1 1 1 1 1 1 ;
            1 1 1 1 1 1 1 1 1 1 ;
            0 1 1 1 1 1 1 1 1 0 ; ];
        
       
 TankAngle=zeros(TankNum,1)       
% Create tank position        
for i=1:TankNum
    TankPos(i,2)=round(rand*size(field,2)); %set x position
    TankPos(i,1)=max(find(field(:,TankPos(i,2)))); %set y position to top
    TankAngle(i)=(((size(field,2)/2-TankPos(i,2))>0)*2-1)*90;
end



% Create tank stats
TankHealth(1:TankNum)=100;  %create tank health



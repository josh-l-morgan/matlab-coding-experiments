function[field,TankPos]=Gravity(field,TankPos,TankAngle,TankHealth,Turn);

TankPos=round(TankPos);
Fall=1; grav=0;
while Fall==1
   grav=grav+1;
   Fall=0;
   %move dirt
   for x=1:size(field,2)
       y0=find(field(:,x)==0);
       y1=find(field(:,x)==1);
       if min(y0)<max(y1), % Look for column with grav violation
           Fall=1; %keep checking
           y1d=y1(y1>min(y0));
           Gap=sum(y0<min(y1d));
           field(y1d,x)=0; %clear floaters
           y1d=y1d-min(Gap,grav);
           field(y1d,x)=1; %redraw floaters
       end 
   end %run all xs
   %move tanks
   for t = 1:size(TankPos,1)
       if field(TankPos(t,1),TankPos(t,2))==0 && TankPos(t,1)>1
           Fall=1;
            highdirt=find(field(:,TankPos(t,2)));
            highdirt=max(highdirt(highdirt<=TankPos(t,1)));
            if isempty(highdirt), highdirt=1;end
            TankPos(t,1)=max(TankPos(t,1)-grav,highdirt);
       end %if tank floating
   end %move all tanks
   image(flipud(Display(field,TankPos,TankAngle,TankHealth,Turn))),pause(.01)
end
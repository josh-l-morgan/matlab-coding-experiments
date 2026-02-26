function[field,TankHealth,Bonus] = Shoot(field,Turn,TankPos,Tank,TankHealth,TankAngle,TankPower,Ammo)

%% ammo info
BlastR=[20 100 10 50]; %Blast Radius
Damage=[20 10 100 50]; %Max damage done
Bonus=0;


%% find flight info
a=(TankAngle(Turn)/180)*pi;
p=TankPower(Turn)/70;
vx=sin(a)*p;
vy=cos(a)*p;
y=round(TankPos(Turn,1)+cos(TankAngle(Turn)*pi/180)*10);
x=round(TankPos(Turn,2)+sin(TankAngle(Turn)*pi/180)*10);
        

Trace=field*0;
Field=Display(field,TankPos,TankAngle,TankHealth,Turn);


fly=1;
for fly=1:1000000
    
   vy=vy-.1;
   y=y+vy;
   x=x+vx;
  if round(x)<2 || round(x)>(size(field,2)-1), break,end
  if round(y)<2, Boom; break, end
   Trace=Trace*0;
 
  if round(y)<(size(field,1)-2) %If pass ceiling
    Trace(round(y-1:y+1),round(x-1:x+1))=1000;
    if Field(round(y),round(x))~=10 Boom; break, end
  else
    Trace(round(size(field,1))-1:size(field,1),round(x-1:x+1))=1000;
  end
    if mod(fly,5)==0
        image(flipud(Field+Trace)),pause(.01)
    end
end

function Boom 
    %%Destroy field
    blast=field*0;%rand(size(field,1),size(field,2));
    [yf xf]= find(blast+1);
    dist=sqrt((xf-x).^2+(yf-y).^2);
    xf=xf(dist<BlastR(Ammo)); yf=yf(dist<BlastR(Ammo));
    for i=1:size(xf,1)
        blast(yf(i),xf(i))=(rand>.5)*200;
    end
    field(blast>0)=0;
    Field=Display(field,TankPos,TankAngle,TankHealth,Turn);
    for f=1:3 %flash
        BF=Field;
        BF(blast>0)=(rand*20)+40;
        image(flipud(BF)),pause(.01)
        image(flipud(Field)),pause(.01)
    end
    %%Destroy Tank
    for i=1:size(TankPos,1)
        Bdist=sqrt((TankPos(i,2)-x)^2+(TankPos(i,1)-y)^2);
        if i~=Turn
            Bonus=Bonus+round((100-min(Bdist,100))/10); %calculate bonus
        end 
        %%Damage = half dam + directness of hit
        if Bdist<BlastR(Ammo), DamDone=Damage(Ammo) - Damage(Ammo)/2* Bdist/BlastR(Ammo);
        TankHealth(i)=TankHealth(i)-DamDone; end
    end %run all tanks
    
end


end

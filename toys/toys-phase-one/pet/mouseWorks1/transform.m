function[showsprite,color]=transform(sprite,petyx,petr,petsize)

[spritep(:,1),spritep(:,2)]=find(sprite>0);
sprites=size(sprite);
%color
for i=1:256
    if i<=size(spritep,1)
    color(i)=sprite(spritep(i,1),spritep(i,2));
    else, color(i)=0;end
end
%% transform
for i=1:size(spritep,1)
    ydif=spritep(i,1)-sprites(1)/2;
    xdif=spritep(i,2)-sprites(2)/2;
    rs=atan2(xdif,ydif);
    rs=rs+petr;
    h=sqrt(xdif^2+ydif^2);
    spritenp(i,1)=cos(rs)*h*petsize;
    spritenp(i,2)=sin(rs)*h*petsize;
    end %end rotate sprite
showsprite(:,1)=spritenp(:,1)+petyx(1);;
showsprite(:,2)=spritenp(:,2)+petyx(2);

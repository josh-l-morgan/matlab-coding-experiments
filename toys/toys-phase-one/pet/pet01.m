'start'
colormap colorcube
clear spritep showsprite sprite
numsprites=3;
fsize=200;
petr(1:numsprites)=.1;
reps=100;
petsize(1:numsprites)=.8;
for s=1:numsprites
[sprite(:,:,s)]=getsprite(s);;
petyx(numsprites,:)=[round(fsize/5)+20*s round(fsize/5)];
end

for rep=1:reps
field=zeros(fsize)+57; % Clear field

petr=petr+.1;

for s=1:numsprites %run sprites
    clear showsprite
    [showsprite(:,:)]=transform(sprite(:,:,s),petyx(s,:),petr(s),petsize(s)); %transform sprite
    for i=1:size(showsprite,1) % draw sprite
        field(round(showsprite(i,1)),round(showsprite(i,2)))=100;
    end %end draw sprite
end %run sprites

image(field)
pause (.01)
end
'stop'
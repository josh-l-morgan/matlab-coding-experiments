'start'
colormap gray

fsize=300;
field=zeros(fsize,fsize,fsize);

diam=20;
pos=[fsize/2,fsize/2,fsize/2];

for y =pos(1)-diam:pos(1)+diam, for x=pos(2)-diam:pos(2)+diam, for z=pos(3)-diam:pos(3)+diam
            if sqrt((y-pos(1))^2+(x-pos(2))^2+(z-pos(3))^2)<diam
                field(y,x,z)=100;
            end
end,end,end %end yxz

mfield=max(field);
mfield=shiftdim(mfield,1);
image(mfield);
'stop'
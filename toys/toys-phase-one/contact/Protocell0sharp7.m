%sculpter

'start'
colormap gray
clear field mfield

fsize=100;
field=(zeros(fsize,fsize,fsize));
sharpen=ones(7,7,7)*-1;
sharpen(3,3,3)=7^3;

rad=49;
pos=[fsize/2,fsize/2,fsize/2];

for y =pos(1)-rad:pos(1)+rad, for x=pos(2)-rad:pos(2)+rad, for z=pos(3)-rad:pos(3)+rad
            if sqrt((y-pos(1))^2+(x-pos(2))^2+(z-pos(3))^2)<rad
                field(y,x,z)=max(1,45/rad);
            end
end,end,end %end yxz

%{
%%run sharp filter
sharps=7; %size of sharpen
mid=fix(sharp/2)+1;
sharp=(zeros(fsize,fsize,fsize));
for y=1:fsize-sharps,for x=1:fsize-sharps,for z=1:fsize-sharps,
    sharp(y+mid,x+mid,z+mid)=sum(sum(sum(field(y:y+6,x:x+6,z:z+6).*sharpen)));
end,end,end
%}
sharp=imfilter(field,sharpen);


subplot(1,3,1)
mfield=sum(field);
mfield=shiftdim(mfield,1);
image(70*mfield/max(max(mfield)));
subplot(1,3,2)
image(10*sharp(:,:,fsize/2))
subplot(1,3,3)
msharp=sum(sharp);
msharp=shiftdim(msharp,1);
image(70*msharp/max(max((msharp))));



'stop'
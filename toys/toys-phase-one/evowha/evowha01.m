'start'

c=255;
colormap hot(255)

xs=fix(sqrt(c))+1; ys=fix(sqrt(c))+1;
box=zeros(ys,xs);

for y =1:xs, for x=1:ys
    box(y,x)=((y-1)*xs)+x;
end,end

image(box),pause(.01)

'stop'
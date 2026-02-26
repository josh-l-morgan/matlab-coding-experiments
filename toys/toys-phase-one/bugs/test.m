colormap bone
range=3
bug=[5 0 0 0 0 0  2; 5 0 0 0 0 0 0]
dis=zeros(10);

for range=1:bug(1,7) % expanding ring of looking
for xd = 1:(2*range+1)
    for yd =1:2
        x=bug(1,1)-range+xd
        y=bug(2,1)-range+(yd-1)*2*range
        dis(x,y)=50;
        image(dis.') 
        pause(1)
    end
end
for yd = 1:(2*range-1)
    for xd =1:2
        x=bug(1,1)-range+(xd-1)*2*range+1
        y=bug(2,1)-range+yd
        dis(x,y)=100;
        subplot(1,1,1)
        image(dis.')
    end
end
subplot(1,1,1)
image(dis.') 
pause(1)
end
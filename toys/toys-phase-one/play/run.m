'start'

for dick=1:10000
size=50;
dis=zeros(size)+57;

for play = 1: 150
   for x=1:2:1
      y=cos((x-1)*pi)
      dis(fix(y*10+size/2),size/2+(x-1)*10)=44;
    
    
    colormap hsv
    subplot(2,1,1)
    plot(x,y)
    subplot(2,1,2)
    image(dis)
    pause(.00001)
   end
end %play
pause
end %dick

'stop'
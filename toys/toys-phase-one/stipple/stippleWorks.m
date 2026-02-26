'start'
colormap 'gray'
mag=10;
raw=imread('three.tif');
image(raw)
[a,b]=size(raw);
pause(1)

dot=ones(a*mag,b*mag)*255;
for y=1:a, for x=1:b
        for yy=1:mag,for xx=1:mag,
        if rand*255>raw(y,x),dot(y*mag+yy-1,x*mag+xx-1)=1;end
            end,end %end yy, end xx
end,end %end y, x
image(dot)
dot=uint8(dot);
imwrite(dot,'stipple.tif')


'stop'
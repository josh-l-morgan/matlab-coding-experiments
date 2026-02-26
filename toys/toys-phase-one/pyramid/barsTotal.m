'start'
colormap(gray(255))
%noisy=imread('noisy.jpg');
noisy=imread('noisy.jpg');
g0=int16(noisy(:,:,1));

g1=resample(g0,3);
L1=g0-g1;
L1=filter(g0,g1,L1,20);
f0=g1+L1;  


g1=uint8(g1);
%imwrite(g1,'noisym.tif','tif')
f0=uint8(f0);
%imwrite(f0,'noisyf.tif','tif')


%% make bars
width=12;
[a,b]=size(f0);
fbar=zeros(a*width,b*width);
for x=1:b-width
for y=1:a
    weight=double(f0(y,x));
    wide=fix((weight/255)*width/2);
    fbar(y*width+width/2-wide:y*width+width/2+wide,x*width+width/2-wide:x*width+width/2+wide)=200;%f0(y,x);%+width/2-wide:x*width+width/2+wide)=200;
    end
end
subplot(1,1,1),image(fbar)
imwrite(fbar,'barlady.tif','tif')

'stop'
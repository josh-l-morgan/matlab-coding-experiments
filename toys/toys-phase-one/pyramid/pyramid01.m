'start'
colormap(gray(255))
%noisy=imread('noisy.jpg');
noisy=imread('noisy.jpg');
g0=int16(noisy(:,:,1));

g1=resample(g0,3);
L1=g0-g1;
L1=filter(g0,g1,L1,20);
f0=g1+L1;  

subplot(2,2,1),image(g0)
subplot(2,2,2),image(g1)
subplot(2,2,3),image(L1+100)
subplot(2,2,4),image(f0)


g1=uint8(g1);
imwrite(g1,'noisym.tif','tif')
f0=uint8(f0);
imwrite(f0,'noisyf.tif','tif')
'stop'
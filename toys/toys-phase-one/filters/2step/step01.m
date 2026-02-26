'start'
colormap(gray(255))
noisy=imread('noisy.jpg');
gnoisy=noisy(:,:,1);
image(gnoisy),pause(1)

median(gnoisy)

'stop'
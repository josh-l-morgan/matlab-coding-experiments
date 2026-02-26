clear all
colormap gray(100)

subplot(2,3,1)
field = zeros(21,21);
field(11,11) = 100;
field(11,11) = 100;
image(field)

subplot(2,3,2)
filt1=imfilter(field,fspecial('gaussian',20,1.5));
filt1 = filt1* 100/max(filt1(:));


image(filt1)

filt2 = medfilt2(filt1, [5 5])

subplot(2,3,3)
image(filt2)

subplot(2,1,2)
plot(field(11,:),'r')
hold on
plot(filt1(11,:),'g')
plot(filt2(11,:),'b')


hold off
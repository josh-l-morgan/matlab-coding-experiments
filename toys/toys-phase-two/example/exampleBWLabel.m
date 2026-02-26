%% Example bwlabel
colormap gray(256)

I = rand(200);  % make random image
I = imfilter(I,fspecial('disk',5)); %smooth noise
subplot(2,2,1)
image(I * 256),pause(.01) %show smooth

Ithresh = I > (mean(I(:))+std(I(:))); %threshold some objects
subplot(2,2,2)
image(Ithresh * 256),pause(.01) %show some objects

Ilab = bwlabel(Ithresh,4); %label objects defined by '4' connectivity
colormap colorcube(256); % lots of colors
subplot(2,2,3)
image(mod(Ilab,256)),pause(.01) % show labels (without saturating)

%Get properties of labeled objects
props = regionprops(Ilab,'centroid','Area','Eccentricity',...
    'PixelIdxList','ConvexArea');

%% Filter
big = [props.Area] > 50; %find big
round = [props.Eccentricity] < .7; %find round
use = find(big & round); %use big and round objects

Ifound = I * 0;
for i = 1:length(use)
    Ifound(props(use(i)).PixelIdxList) = mod(i * 10 ,255)+1;  %use pixel Ids to paint objects
end
subplot(2,2,4)
image(Ifound ),pause(.01)





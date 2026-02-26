colormap  gray(256)
fsize = 100;
reps = 10;
filtSizeS = fsize/5;
filterWith = fspecial('disk',filtSizeS);

dome = fspecial('gaussian',fsize*2,fsize);
dome = dome/max(dome(:));
dome = dome - mean(dome(:));
image(dome*200/max(dome(:)))

SE = strel('disk',5);

ffield = zeros(fsize * 2, fsize * 2);
sfield = ffield;

while 1
    
    rfield = rand(2 * fsize, fsize)-.5;
    rfield = [rfield fliplr(rfield)];
    rfield = imfilter(rfield,filterWith,'same');
    %rfield = imfilter(rfield,filterWith,'same');
    
    ffield = ffield * .99 + rfield  ;

    sfield = sfield * .9;
    sfield =  sfield + ((ffield + dome/3) >.05);
    image(255 - (sfield * 255/max(sfield(:)))),pause(.01)


end
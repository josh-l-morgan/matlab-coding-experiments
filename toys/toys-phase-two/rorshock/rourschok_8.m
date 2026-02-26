colormap  gray(256)
fsize = 200;
reps = 10;
filtSizeS = fsize/5;

dField = ones(fsize*2,fsize);
[y x] = find(dField);
dists = sqrt((y-fsize).^2 + (x-fsize).^2);
dField(:) = dists;

SE = strel('disk',5);

ffield = zeros(fsize * 2, fsize * 2);




while 1
    rfield = rand(2 * fsize, fsize)-.5;
    rfield(dField>(.95*fsize)) = rfield(dField>(.95 * fsize)) * .5 ;
    rfield = [rfield fliplr(rfield)];

    
    filtSize = filtSizeS/2+ filtSizeS * rand;
    filterWith = fspecial('disk',filtSizeS);
    rfield = imfilter(rfield,filterWith,'same');

    ffield = ffield + rfield ;

    image(~(ffield>0)*300/max(ffield(:))),pause(.01)



end
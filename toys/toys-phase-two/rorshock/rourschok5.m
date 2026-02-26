colormap  gray(256)
fsize = 200;
reps = 1;
filtSizeS = 15;
filterWith = fspecial('disk',filtSize);

dField = ones(fsize*2,fsize);
[y x] = find(dField);
dists = dist([y x],[fsize fsize]);
dField(:) = dists; 

SE = strel('disk',3);

while 1
    reps = fix(rand*3)+1;
    rfield = rand(2 * fsize, fsize);
    rfield(dField>fsize) = rfield(dField>fsize) * .95;
    rfield = [rfield fliplr(rfield)];
    sfield = zeros(fsize * 2, fsize * 2,reps);
    for i = 1 : reps
        filtSize = filtSizeS/2+ filtSizeS * rand;
        filterWith = fspecial('disk',filtSize);
        rfield = imfilter(rfield,filterWith,'same');
        rfield = rfield > .5;
        %image(~(rfield>.5)*255/max(rfield(:))),pause(.01)
    end
    rfield = rfield>.5;
    %rfield = imclose(rfield,SE);
    image(~rfield * 250)
    pause(3)
    
end
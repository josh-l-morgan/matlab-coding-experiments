colormap  gray(256)
fsize = 200;
reps = 10;
filtSizeS = 20;
filterWith = fspecial('disk',filtSize);

dField = ones(fsize*2,fsize);
[y x] = find(dField);
dists = dist([y x],[fsize fsize]);
dField(:) = dists; 

SE = strel('disk',3);

while 1
    %reps = fix(rand*3)+1;
    ffield = zeros(fsize*2,fsize*2)+.5;
    for i = 1 : reps
        rfield = rand(2 * fsize, fsize);
        if i == 1
            rfield(dField>fsize) = rfield(dField>fsize) * .95;
        end
        rfield = [rfield fliplr(rfield)];
        
        ffield = (ffield + rfield)/2;
        filtSize = filtSizeS/2+ filtSizeS * rand;
        filterWith = fspecial('disk',filtSize);
        ffield = imfilter(ffield,filterWith,'same');
        image(~(ffield>.5)*255/max(rfield(:))),pause(1)
    end
   
    
end
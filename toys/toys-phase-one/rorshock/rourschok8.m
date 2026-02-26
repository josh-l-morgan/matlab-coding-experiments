colormap  gray(256)
fsize = 200;
reps = 10;
filtSizeS = 20;
new = .01;
old = 1-new;
filterWith = fspecial('disk',filtSizeS);

dField = ones(fsize*2,fsize);
[y x] = find(dField);
dists = dist([y x],[fsize fsize]);
dField(:) = dists; 


SE = strel('disk',3);

while 1
    %reps = fix(rand*3)+1;
    ffield = zeros(fsize*2,fsize*2);
    for i = 1 : reps
        rfield = rand(2 * fsize, fsize)-.5;
        rfield(dField>(fsize*.95)) = rfield(dField > (fsize * 0.95)) *.98;
        
        rfield = [rfield fliplr(rfield)];
        
        ffield = ffield * ( 1/max(ffield(:)));        
        %ffield = ffield * ( 1/var(ffield(:)));
        ffield = (ffield * old + rfield * new);
        
        filtSize = filtSizeS/2+ filtSizeS * rand;
        filterWith = fspecial('disk',filtSize);
        ffield = imfilter(ffield,filterWith,'same');
        image(~(ffield> 0 )*255/max(rfield(:))),pause(1)
    end
   
    
end
colormap  gray(256)
fsize =100;
reps =5;
filtSize = fix(fsize/15);
filterWith = fspecial('disk',filtSize);

dField = ones(fsize*2,fsize);
[y x] = find(dField);
dists = dist([y x],[fsize fsize]);
dField(:) = dists;

while 1
    rfield = rand(2 * fsize, fsize);
    rfield(dField>fsize) = 0;
    rfield = [rfield fliplr(rfield)];
    rfield = ~(rfield > .5);
    SE = strel('disk',filtSize);
    %sfield = zeros(fsize * 2, fsize * 2,reps);
    for i = 1 : reps
        %rfield = imfilter(rfield,filterWith,'same');
        
        rfield = imclose(rfield,SE);
        image(~(rfield > .5)*300) ;
        pause
        
        %sfield(:,:,i) = ~(rfield > .5);% * rand * 2;
        %sumfield = max(sfield,[],3);        
       %image(sumfield*255/max(sumfield(:))),pause(.01)
    end
end
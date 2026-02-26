colormap  gray(256)
fsize = 200;
reps = 3;
filtSize = 20;
filterWith = fspecial('disk',filtSize);

%dfield = find(ones(fsize * 2,


while 1
    rfield = rand(2 * fsize, fsize);
    rfield = [rfield fliplr(rfield)];
    sfield = zeros(fsize * 2, fsize * 2,reps);
    for i = 1 : reps
        rfield = imfilter(rfield,filterWith,'same');
        sfield(:,:,i) = ~(rfield > .5);% * rand * 2;
        sumfield = max(sfield,[],3);
        image(sumfield *255) ;
        pause(.01)
        %image(~(rfield >.5)*256),pause(.01)
    end
    pause(3)
    
end
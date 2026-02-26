%%joshm's Rorschach morph.
%%with help from adam and julie. 
%%with the right filter, even noise is pretty. 

colormap  gray(256) 

%%define variables
fsize = 100;
filtSizeS = fsize * .2; % Define filter size
changeNum = 20;  % how many changes between displaying.
minPause = 5;
offSet = 5; % color offset

%%Vignette
dome = fspecial('gaussian',fsize*2,fsize *1.5);
dome = dome/max(dome(:));
dome = dome - mean(dome(:));
image(dome*200/max(dome(:))),pause(.1)

%%Set up matricies
ffield = zeros(fsize * 2, fsize * 2,3);
sfield = ffield;
collectFields = zeros(fsize * 2, fsize * 2, changeNum);
filterWith = fspecial('disk',filtSizeS);
tic
'Please to be patient'
while 1 % go forever
    for c = 1 : 3
    for i = 1:changeNum  %Create images
             
            cPos = mod(i + c * offSet, changeNum)+1;
            rfield = rand(2 * fsize, fsize)-.5; %% Generate random field
            rfield = [rfield fliplr(rfield)];  %% reflect
            rfield = imfilter(rfield,filterWith,'same');  %% filter
            ffield(:,:,c) = ffield(:,:,c) * .99 + rfield + mean(ffield,3);  %% add to previous (supress old)

            sfield(:,:,c) = sfield(:,:,c) * .9 ;  %% shade old
            sfield(:,:,c) =  sfield(:,:,c) + ((ffield(:,:,c) + dome/3) >.05);  % add weighted threshold
           
            collectFields(:,:,i,c) = sfield(:,:,c); % collect images for later display
    end
        
    
    
    end %end filtering
    
    processTime = toc;
    pause(max(1,minPause - processTime))
    for i = 1:changeNum %display images
        cfield = squeeze(collectFields(:,:,i,:)); % grab display image.
        image(uint8(cfield * 255/max(cfield(:)))),pause(.1)  % display
    end %end display
    tic
end








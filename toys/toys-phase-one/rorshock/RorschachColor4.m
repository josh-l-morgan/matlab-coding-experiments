%%joshm's Rorschach morph.
%%with help from adam and julie. 
%%with the right filter, even noise is pretty. 

colormap  gray(256) 

%%define variables
fsize = 200;
filtSizeS = fsize * .2; % Define filter size
changeNum = 10;  % how many changes between displaying.
minPause = 5;

%%Vignette
dome = fspecial('gaussian',fsize*2,fsize *1.5);
dome = dome/max(dome(:));
dome = dome - mean(dome(:));
image(dome*200/max(dome(:))),pause(.1)

%%Set up matricies
ffield = zeros(fsize * 2, fsize * 2);
sfield = ffield;
collectFields = zeros(fsize * 2, fsize * 2, changeNum,3);
filterWith = fspecial('disk',filtSizeS);
tic
'Please to be patient'
while 1 % go forever
   for i = 1:changeNum  %Create images
        
          
            rfield = rand(2 * fsize, fsize)-.5; %% Generate random field
            rfield = [rfield fliplr(rfield)];  %% reflect
            rfield = imfilter(rfield,filterWith,'same');  %% filter
            ffield = ffield * .99 + rfield;  %% add to previous (supress old)

            sfield = sfield * .9;  %% shade old
            sfield =  sfield + ((ffield + dome/3) >.05);  % add weighted threshold
           
            collectFields(:,:,i,1) = sfield; % collect images for later display
    
        
    
    
    end %end filtering
    
    processTime = toc;
    pause(max(1,minPause - processTime))
    for i = 1:changeNum %display images
        cfield = squeeze(collectFields(:,:,i,:)); % grab display image.
        image(uint8(cfield * 255/max(cfield(:)))),pause(.1)  % display
    end %end display
    tic
    
    collectFields(:,:,:,3) = collectFields(:,:,:,2);
    collectFields(:,:,:,2) = collectFields(:,:,:,1);
    
end








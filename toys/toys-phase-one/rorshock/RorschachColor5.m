%%joshm's Rorschach morph.
%%with help from adam and julie. 
%%with the right filter, even noise is pretty. 

colormap  gray(256) 

%%define variables
fsize = 200;
filtSizeS = fsize * .2; % Define filter size
changeNum = 20;  % how many changes between displaying.
minPause = 5;
offset = 5;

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
           
            collectFields(:,:,i) = sfield; % collect images for later display
            
   for c = 1:3
            colorPos = mod(i-1-offset * (c-1),changeNum)+1
            colorFields(:,:,colorPos,c) = collectFields(:,:,i);
   end
    
    
    end %end filtering
    
    processTime = toc;
    pause(max(1,minPause - processTime))
    
    for i = 1:changeNum %display images
        cfield = squeeze(colorFields(:,:,i,:)); % grab display image.
        image(uint8(colorFields(:,:,i,3)*30)),pause(.1);
        %image(uint8(cfield * 255/max(cfield(:)))),pause(.1)  % display
    end %end display
    tic
    
end








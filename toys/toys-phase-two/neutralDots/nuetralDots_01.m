
clear all
[TFN TPN] = GetMyFile;
look = 10;

writeDir = 'C:\Users\joshm\Pictures\matPics\';


I = imread([TPN TFN]);
xs = size(I,2);
I = imresize(I,2000/xs);
image(I),pause(.012)

Isum = sum(I,3);
In = double(I)./repmat(Isum,[1 1 3]) * 255;
image(uint8(In)),pause(.01)

%%
[ys xs zs] = size(I);
Imax = max(I,[],3);
Y = []; X = [];
[yc xc] = find(fspecial('disk',1+ look ));
yc = yc - look-1;
xc = xc - look -1; 
c = 0;
while sum(Imax(:))
    c = c+1;
    [y x] = find(Imax == max(Imax(:)),1);
    shifty = yc+y;
    shiftx = xc + x;
    useShift = ((shifty>=1)& (shifty<= ys) & (shiftx>=1) ...
        & (shiftx<= xs));
    blankInd = sub2ind(size(Imax),shifty(useShift),shiftx(useShift));
    vals = In([blankInd blankInd + xs * ys blankInd + xs * ys * 2]);
    A(c) = length(blankInd);
    C(c,:) = mean(vals,1);
    Y(c) = y;
    X(c) = x;
    Imax(blankInd) = 0;
    %image(Imax),pause(.01)
end

%% 
Id = I * 0+127;
for i = 1:length(Y)
    
    
rad = max(1,round(sqrt(A(i)/pi))*.4);
[yc xc] = find(fspecial('disk',1+ rad ));
yc = yc - look-1;
xc = xc - look -1; 

    shifty = yc+Y(i);
    shiftx = xc + X(i);
    
    useShift = ((shifty>=1)& (shifty<= ys) & (shiftx>=1) & (shiftx<= xs));
    colInd = sub2ind(size(Imax),shifty(useShift),shiftx(useShift));
    for c = 1:3
        Icol = Id(:,:,c);
        Icol(colInd) = C(i,c);
        Id(:,:,c) = Icol;
    end
end
       image(uint8(Id)),pause(.01)
 
 %%
 Ig = double(Id)/255 - .5;
 Ig = double(Id)/double(max(Id(:)))* 255;
 
 image(uint8(Ig))
 
imwrite(uint8(In),[writeDir TFN])   






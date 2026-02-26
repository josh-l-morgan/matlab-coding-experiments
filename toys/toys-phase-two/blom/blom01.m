%%
fsize = 200;
colormap gray(256)
field = zeros(fsize);
field(round(fsize/2),round(fsize/2)) = 255;
gKern = gaus3d([255 255 1],13);
gKern = gKern /max(gKern(:));
for r = 1: 1000
    field =  (rand(fsize)>.9) * 255;
    showF = fastCon(field,gKern);
    image(255-showF ), pause(.01)
end


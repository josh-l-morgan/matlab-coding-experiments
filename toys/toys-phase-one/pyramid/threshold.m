function[image]=threshold(image,threshold)
%% sets a maximum deviation from the median.  values greater 
%% then the max are set to zero (median)

[y,x]=size(image);
for yy=1:y,for xx=1:x
        if abs(image(yy,xx))>threshold,image(yy,xx)=0;
        end
    end,end
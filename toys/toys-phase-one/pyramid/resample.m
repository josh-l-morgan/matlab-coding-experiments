function[sampled]=resample(image,sample)
%my median sucks

sampled=(image);

[y,x]=size(image);
buffer=sample-fix(sample/2);
for yy=buffer:y-buffer
    for xx=buffer:x-buffer
        for yyy=yy-fix(sample/2):yy+fix(sample/2),for xxx=xx-fix(sample/2):xx+fix(sample/2)
                raster((yy-yyy+fix(sample/2))*sample+xxx-xx+2)=image(yyy,xxx); %thats pretty funny
            end,end
        newpix=median(raster);
        sampled(yy,xx)=newpix;
    end
end

       
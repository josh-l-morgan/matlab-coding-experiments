function[sampled]=resample(image,sample)
%my median sucks

sampled=int16(image);

[y,x]=size(image);
for yy=sample:sample:y
    for xx=sample:sample:x;
        for yyy=yy-sample+1:yy,for xxx=xx-sample+1:xx
                raster((yy-yyy+1)*sample+xxx-xx)=image(yyy,xxx); %thats pretty funny
            end,end
        newpix=median(raster);
        sampled(yy-sample+1:yy,xx-sample+1:xx)=newpix;
    end
end

       
function[bedding]=makebed()
bsize=10;
bedding=zeros(bsize);
fuzsize=rand*7+3;
for y=1:bsize,for x=1:bsize
        if sqrt((bsize/2-y)^2+(bsize/2-x)^2)<rand*fuzsize
            col=rand;
            if col<.2,bedding(y,x)=9;
            elseif col<.4, bedding(y,x)=8;
            elseif col<.6 bedding(y,x)=60;
            else bedding(y,x)=57;end
        end,end,end
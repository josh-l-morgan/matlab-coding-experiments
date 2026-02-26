

function[nfield]=circ(field,cent,rad);
nfield=field*0;
res=rad*8;
for i=0:(1/res):(2*pi)
    x=round(cent(2)+rad*sin(i));
    y=round(cent(1)+rad*cos(i));
    if x>=1 & x<= size(field,2) & y>=1 & y<= size(field,1)
        nfield(y,x)=nfield(y,x)+1;
    end
end

nfield=nfield>0;





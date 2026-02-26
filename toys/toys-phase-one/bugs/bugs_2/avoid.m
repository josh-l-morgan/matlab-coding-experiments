function[bug]=avoid(bug,dis)

xnext=bug(1,1,1)+bug(1,1,2);
ynext=bug(1,2,1)+bug(1,2,2);

[xs,ys]=size(dis);

if xnext>0 & xnext<xs & ynext>0 & ynext<ys %check for in bounds
if dis(xnext,ynext)==44
    bug(1,1,2)=0-bug(1,1,2);
    bug(1,2,2)=0-bug(1,2,2);
end
end
colormap gray
fsize = 2000;
field = ones(fsize);
[y x] = find(field);
dists = sqrt((fsize/2-y).^2 + (fsize/2-x).^2);
fDists=field;
fDists(:) = dists;

p = [1 1];
pos = 1;

for i = 1: 100
pos = abs(pos-3);
p(pos) = sum(p);

field = field * 0;
field(fDists<=fsize*.5)=1;
field(fDists<=(fsize * .5 * min(p)/max(p)))=0;
image(field*1000),pause(.1)
    
end   
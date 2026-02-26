



nlGlob.fSize = 300;

%%Make distance field
D = zeros(fSize);
[y x] = find(D+1);
dists = sqrt((y-c).^2+(x-c).^2);
D(:) = dists;
nlGlob.filters.D = D;




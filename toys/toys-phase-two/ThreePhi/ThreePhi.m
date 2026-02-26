colormap gray
Rad = 100;
numCirc= 3;


%% Get Phi
p = [1 1];
pos = 1;
for i = 1:100
    pos = 3-pos;
    p(pos) = sum(p);
end
phi = max(p)/min(p);
recPhi = 1/phi;

%% make fields
field = ones(Rad * 2);
[y x] = find(field);
fDists = field;
Cent = [Rad Rad];

%%Make circles
for r = 0 : (numCirc - 1)
    dists = sqrt((y - Cent(1)).^2 + (x - Cent(2)).^2);
    fDists(:) = dists;
    field(fDists <= Rad * recPhi ^ (r*2)) = 0;
    field(fDists <= Rad * recPhi ^ (r*2 + 1)) = 1;
    image(field * 1000), pause(.01);
    turnit = (1-2*mod(r,2));
    Cent(2) = Cent(2) + Rad * recPhi ^ (r * 2 + 1) * turnit;
end





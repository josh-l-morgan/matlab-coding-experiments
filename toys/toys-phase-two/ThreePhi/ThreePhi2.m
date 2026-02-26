colormap gray
Rad = 1000;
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
Cent = [Rad 0];

%%Make circles
newRad = Rad * phi;
for i = 1: numCirc
    
    newRad = newRad * recPhi;
    turnit = 1 - 2 * mod(i+1,2);
    Cent(2) = Cent(2) + newRad * turnit;
    dists = sqrt((y - Cent(1)).^2 + (x - Cent(2)).^2);
    fDists(:) = dists;
    field(fDists <= newRad) = 0;
    newRad = newRad * recPhi;
    field(fDists <= newRad) = 1;
end

%% Add boarders
buffRat = .4;
buff = fix(Rad*buffRat/2);
newField = ones(Rad * 2 + buff * 2);
newField(buff + 1: Rad * 2 + buff, buff + 1 : Rad * 2 + buff) = field;
image(newField * 1000)





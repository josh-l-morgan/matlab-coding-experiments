colormap gray
Rad = 2000;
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
newRad = Rad;
for i = 1: numCirc
    turnit = 1 - 2 * mod( i + 1 , 2 );
    Cent(2) = Cent(2) + newRad * turnit;    
    newRad = newRad * recPhi;
    dists = sqrt((y - Cent(1)).^2 + (x - Cent(2)).^2);
    fDists(:) = dists;
    field(fDists <= newRad) = 0;
    newRad = newRad * recPhi;
    field(fDists <= newRad) = 1;
end

image(field * 1000), pause(.01)

%% Play 

iMed = imfilter(field,fspecial('gaussian',fix(Rad/20),fix(Rad/60)),'same',-1);
iMedDif = field - iMed ;

image(abs(iMedDif) * 100);
TPN = GetMyDir;
%imwrite(field,[TPN 'Phi5.tif'],'Compression','none')


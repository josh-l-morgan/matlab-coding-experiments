clear all
colormap gray

%% Set up field
Rad1 = 100;
field = ones(Rad1*2);
[y x] = find(field);
fDists=field;
fDists(:) = dists;


%% Find Phi
p = double([1 1]);
pos = 1;
for i = 1: 100
pos = abs(pos-3);
p(pos) = sum(p);  
end
recPhi = min(p)/max(p);

r = 0;
Cent = [ Rad1 Rad1 * recPhi^r ];
dists=sqrt((Cent(1)-y).^2 + (Cent(2)-x).^2);
fDists(:) = dists;
field(fDists<=Rad1*recPhi^r+1)=0;
image(field*1000),pause(1);
field(fDists<=Rad1*recPhi^r+2) = 1;
image(field*1000),pause(1);






%% Draw first ring
dists = sqrt((Rad1-y).^2 + (Rad1-x).^2);
fDists=field;
fDists(:) = dists;

image(field*1000) , pause(1)
field(fDists<=Rad1)=0;
image(field*1000),pause(1)
field(fDists<=Rad1*recPhi)=1;
image(field*1000),pause(1)

%% Draw Second ring
Cent=[Rad1,Rad1+Rad1*recPhi];
dists=sqrt((Cent(1)-y).^2 + (Cent(2)-x).^2);
fDists(:) = dists;
field(fDists<=Rad1*recPhi^2)=0;
image(field*1000),pause(1);
field(fDists<=Rad1*recPhi^3) = 1;
image(field*1000),pause(1);

%% Draw third ring
Cent=[Rad1,Rad1+Rad1*recPhi-Rad1 * recPhi^3];
dists=sqrt((Cent(1)-y).^2 + (Cent(2)-x).^2);
fDists(:) = dists;
field(fDists<=Rad1*recPhi^4)=0;
image(field*1000),pause(1)
field(fDists<=Rad1*recPhi^5)=1;
image(field*1000),pause(1)





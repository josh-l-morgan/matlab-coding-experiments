fsize=200;
reps = 1000;



field = zeros(fsize,'uint8');
siz = [fsize fsize];
cmap=gray(256);
colormap(cmap)

%% Set up variables
x=fsize/2; y = fsize/2; %position
r=pi/2; %direction
v=1; %velocity
m = 1; %mass
c= 1; %color 
b = 100; %brightness

for rep = 1 : reps;

%% Move
yc= sin(r) * v;
xc= cos(r) * v;
y = y+yc;
x = x + xc;

%%Display

yu=round(y);
xu=round(x);
ipos=sub2ind(siz,yu,xu);
field(ipos)=b;

image(flipud(field));,pause(.1);

end


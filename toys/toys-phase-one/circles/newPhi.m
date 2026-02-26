colormap gray

rep = 3;
rad = 100;
field = ones(rad*2);

start = [1 1];
for i = 1:1000;
    start(mod(i,2)+1) = sum(start);
end
phi = max(start)/min(start);

cent = [rad rad];
for i = 1: rep
    [y x] = find(field +1);
    dists = sqrt((y-cent(1)).^2 + (x - cent(2)).^2);
    field(dists<rad) = 0;
    rad = rad/phi;
    field(dists<rad) = 1;
    cent(2) = cent(2) - rad * ((mod(i,2)-.5)*2);
    image(field*1000), pause(.01)
    rad = rad/phi;
end



%% Turn


cent = [ Rad Rad ];
[y x] = find(field +1);
dists = sqrt((y-cent(1)).^2 + ( x - cent(2)).^2);
ang = atan2(y-cent(1),x-cent(2));


newAng = ang + .1;
newY = dists .* sin(newAng);
newX = dists .* cos(newAng);

newY = round(newY);
newX = round(newX);

in





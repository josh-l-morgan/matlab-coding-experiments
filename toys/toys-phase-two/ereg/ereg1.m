%%atan chaser

%% Set up field
fsize = 100;
field = zeros(fsize);
mycol = [0 0 0;1 0 0; 0 1 0; 0 0 1;...
    .3 .3 .3];
colormap(mycol)

%% Set up bugs
x = 10;
y = 10;
s = 1;
field(y,x) = 4;

%% Set up target
targ = [60 10];
tr = 1; ts = 3;
field(targ(1),targ(2)) = 1000;


%% Run chase
for i = 1:20000000
   %%wipe
   field(round(y),round(x)) = 5;
   field(round(targ(1)),round(targ(2))) = 1;
   
   %%move Target
   tr = tr + randn;
   targ(1) = targ(1) + sin(tr) * ts;
   targ(2) = targ(2) + cos(tr) * ts;
   targ = wall(targ,size(field));
   
   %%Move bug
   r = atan2(targ(1)-y,targ(2) - x); 
   
   mx = cos(r) * s;
   my = sin(r) * s;
   x = x+ mx;
   y = y+my;
   yx = wall([y x],size(field));
   y = yx(1); x = yx(2);
   
   %%draw
   field(round(targ(1)),round(targ(2))) = 3;
   field(round(y),round(x)) = 2;
   image(field)
   pause(.01)
   
end


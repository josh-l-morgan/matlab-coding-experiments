%%atan chaser
%%learn to overturn

%% Set up field
clear all
fsize = 200;
field = zeros(fsize,fsize);
path = ones(fsize);

mycol = [0 0 0;1 0 0; 0 1 0; 0 0 1;...
    .1 .1 .1];
%mycol =  jet(256);
%mycol(1,:) = 0;
colormap(mycol);

%% Set up bugs
bNum = 2;
x = fix(rand(bNum,1) * fsize)+1; %position
y = fix(rand(bNum,1) * fsize)+1; 
s = ones(bNum,1); %speedtops = 3;
a = .1; %acceleration capacity
r = ones(bNum,1); %move direction
p = r; %push direction
pp = ones(bNum,1) * .2; % push power
field(sub2ind(size(field),y,x)) = 4;

%% Set up target
targ = [fsize/2 fsize/2];
tr = 1; ts = 1;
field(targ(1),targ(2)) = 1000;


%% Run chase
while 1
   %%wipe
   path(sub2ind(size(path),round(y),round(x))) = path(sub2ind(size(path),round(y),round(x)))+1;
   field(sub2ind(size(path),round(y),round(x))) = 5;
   field(round(targ(1)),round(targ(2))) = 1;
   
   %move Target
   tr = tr + randn;
   targ(1) = targ(1) + sin(tr) * ts;
   targ(2) = targ(2) + cos(tr) * ts;
   targ = wall(targ,[fsize fsize]);
   
   %%turn and push
   
   newr = atan2(targ(1)-y,targ(2) - x);
   dif = newr - r;
   difs = [dif,dif - 2 * pi * sign(dif)];
   turnf = abs(difs(:,1)) - min(abs(difs),[],2)==0;
   turn(turnf) = difs(turnf,1);
   turn(~turnf) = difs(~turnf,2);
   p = r + turn' * 1.1;  %Turn plus compensation
   my = sin(p) .* pp + sin(r) .* s; %Add push to momentum
   mx = cos(p) .* pp + cos(r) .* s;
   
   r = atan2(my, mx);
   s = sqrt(my.^2 + mx.^2);
   
   %s = max(0,s + a * sign(turn));
   %s = s * .9;
   %s = min(s,tops);
   
   
   %move
   x = x+ mx;
   y = y+ my;
   yx = wall([y x],[fsize fsize]);
   y = yx(:,1); x = yx(:,2);
   
   %%draw
   field(round(targ(1)),round(targ(2))) = 3;
   field(round(y),round(x)) = 2;
   image(field)
   pause(.01)
   
end


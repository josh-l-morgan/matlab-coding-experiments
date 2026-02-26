%%atan chaser
%%learn to overturn

%% Set up field
clear all
fsize = 400;
field = zeros(fsize,fsize);
path = ones(fsize);
chasers = zeros(fsize);

mycol = [0 0 0;1 0 0; 0 1 0; 0 0 1;...
    .1 .1 .1];
%mycol =  jet(256);
%mycol(1,:) = 0;
colormap(mycol);
colormap gray(256)
%% Set up bugs
bNum = 10000;
x = fix(rand(bNum,1) * fsize)+1; %position
y = fix(rand(bNum,1) * fsize)+1; 
s = ones(bNum,1); %speedtops = 3;
a = .1; %acceleration capacity
r = ones(bNum,1); %move direction
p = r; %push direction
pp = ones(bNum,1) * .03; % push power
field(sub2ind(size(field),y,x)) = 4;
   showyx = [y x];
%% Set up target
tNum = 2;
targ = fix(rand(tNum,2) * fsize) + 1;
tr = ones(tNum,1); 
ts = ones(tNum,1) * 3;
field(sub2ind([fsize fsize],targ(:,1),targ(:,2))) = 1000;


%% Run chase
while 1
   %%wipe
   path(sub2ind(size(path),round(y),round(x))) = path(sub2ind(size(path),round(y),round(x)))+1;
   field(sub2ind(size(path),showyx(:,1),showyx(:,2))) = 0;
   field(sub2ind([fsize fsize],round(targ(:,1)),round(targ(:,2)))) = 1;
   
   %move Target
   tr = tr + randn(length(tr),1);
   targ(:,1) = targ(:,1) + sin(tr) .* ts;
   targ(:,2) = targ(:,2) + cos(tr) .* ts;
   targ = wall(targ,[fsize fsize]);
   
   %%turn and push
   for t = 1: size(targ,1)
   newr = atan2(targ(t,1)-y,targ(t,2) - x);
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
   
   end
   %%draw
   field(sub2ind([fsize fsize],round(targ(:,1)),round(targ(:,2)))) = 2;
   showyx = [y x];
   showyx = round(wall(showyx, [fsize fsize]));
   showID = sub2ind(size(path),showyx(:,1),showyx(:,2));
  
   h = hist(showID,1:1:max(showID));
   uid = unique(showID);
   chasers(uid) = h(uid);
   image(chasers * 300000/bNum)
   chasers = chasers * 0;
%    field(sub2ind(size(path),showyx(:,1),showyx(:,2))) = 3;
%    image(field)
   pause(.01)
   
end


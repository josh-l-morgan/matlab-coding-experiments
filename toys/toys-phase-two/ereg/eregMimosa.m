%%atan chaser
%%learn to overturn
%% Set up field
clear all
fsize = 300;
field = zeros(fsize,fsize);
path = ones(fsize);
chasers = zeros(fsize);
past1 = chasers;
past2 = chasers;
targets = chasers;

mycol = [0 0 0;1 0 0; 0 1 0; 0 0 1;...
    .1 .1 .1];
%mycol =  jet(256);
%mycol(1,:) = 0;
mycol = gray(256);
mycol = mycol.^1; %gamma
colormap(mycol);
subplot(1,1,1)


%% Set up target
tNum = 3;
targ = fix(rand(tNum,2) * fsize) + 1;
tr = ones(tNum,1); 
ts = ones(tNum,1) * 7;

%% Set up bugs
bNum = 1000;
x = fix(rand(bNum,1) * fsize)+1; %position
y = fix(rand(bNum,1) * fsize)+1; 
s = rand(bNum,1); %speedtops = 3;
a = .1; %acceleration capacity
r = ones(bNum,1); %move direction
p = r; %push direction
totalPush = .05;
pp = ones(bNum,1) * totalPush / tNum; % push power
   showyx = [y x];

%% Run chase
while 1
   %move Target
   tr = tr + randn(length(tr),1);
   targ(:,1) = targ(:,1) + sin(tr) .* ts;
   targ(:,2) = targ(:,2) + cos(tr) .* ts;
   targ(targ<1) = 1;
   targ(targ>fsize) = fsize;
   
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
   y(y<1) = 1; y(y>fsize) = fsize;
   x(x<1) = 1; x(x>fsize) = fsize;
%    yx = wall([y x],[fsize fsize]);
%    y = yx(:,1); x = yx(:,2);
%    
   end
   %%draw
   
   %%draw chasers
   showyx = round([y x]);
   showyx(showyx<1) = 1;
   showyx(showyx>fsize) = fsize;
   showID = sub2ind(size(path),showyx(:,1),showyx(:,2));
   uid = unique(showID);
   h = hist(showID,uid);
   chasers(uid) = h;
   chasers = (chasers * fsize^2 / bNum);
   past1 = (past1  + chasers * .4) * .95;
    past2 = (past2  + chasers * .06) * .99;
    
%    %%draw targets
%    showtarg = round(wall(targ,[fsize fsize]));
%    targID = sub2ind([fsize fsize],showtarg(:,1),showtarg(:,2));
%    targets(targID) = 100;
   
   showCol = uint8(cat(3,chasers * 2, past2, chasers));
   image(showCol)
   axis off
   chasers = chasers * 0;
   targets = targets * 0;
   
%    field(sub2ind(size(path),showyx(:,1),showyx(:,2))) = 3;
%    image(field)
   pause(.01)
   
end

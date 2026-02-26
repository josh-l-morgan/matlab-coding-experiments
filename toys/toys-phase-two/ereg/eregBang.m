%%atan chaser
%%learn to overturn
clear all

%% Chose Variables
fsize = 300; %[300] size of image
tNum = 3; %[3] pick number of targets
targetSpeed = 5; %[0 6] pick speed of targets
bNum = 30000; %[10000] pick number of chasers
totalPush = .1; %[.1] pick chaser thrust
criticalMass = 200;%[200] at what size does it explode

%% Set up field

chasers = ones(fsize);  %map for chasers
trace = chasers; %set up map for tracing
targets = chasers;  %set up map to diesplay targets
chasers = bwperim(chasers); %get Edges for deletion
edges = find(chasers); % edge indicies
freq = 8000;
%% Set up target
targ = fix(rand(tNum,2) * fsize) + 1; %positions
tr = ones(tNum,1); % direction
ts = ones(tNum,1) * targetSpeed; % speed

%% Set up bugs

x = fix(rand(bNum,1) * fsize)+1; %position
y = fix(rand(bNum,1) * fsize)+1;
r = rand(bNum,1)* 2 * pi - pi;
s = rand(bNum,1) * totalPush / 10;
pp = ones(bNum,1) * totalPush / tNum; % push power
showyx = [y x];

%% Make colormaps
baseMap = (1:bNum+1)*10 +50; 
baseMap(1) = 0;
peakMap = ((1:bNum+1).^1.1 );
peakMap(1) = 0;
%% Run chase
c = 0;
while 1
    c = c+1;
    tic
    %move Target
    tr = tr + randn(length(tr),1);
    targ(:,1) = targ(:,1) + sin(tr) .* ts;
    targ(:,2) = targ(:,2) + cos(tr) .* ts;
    targ(targ<(fsize/5)) = fsize/5; % wall in targets
    targ(targ>(fsize-fsize/5)) = fsize-fsize/5;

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

        %move
        x = x+ mx;
        y = y+ my;
        %    y(y<1) = 1; y(y>fsize) = fsize; %wall
        %    x(x<1) = 1; x(x>fsize) = fsize;
    end

    %%draw chasers
    %sound(.5)
    showyx = round([y x]);
    showyx(showyx<1) = 1;
    showyx(showyx>fsize) = fsize;
    showID = sub2ind([fsize fsize],showyx(:,1),showyx(:,2));
    uid = unique(showID);
    if length(uid)>1
        h = hist(showID,uid);
        chasers(uid) = h;
    end
    chasers(edges) = 0;
    trace = (trace  + chasers * .08) * .995;

    if ~mod(c,1)  %how ofen to image
    %%draw targets
    showtarg = round(wall(targ,[fsize fsize]));
    targID = sub2ind([fsize fsize],showtarg(:,1),showtarg(:,2));
    targets(targID) = 100;
    
    %%draw color
    scaleTrace = trace * 300/max(100,max(trace(:)));
    showCol = uint8(cat(3,baseMap(chasers+1), scaleTrace, peakMap(chasers+1) * 2));
    image(showCol+uint8(cat(3,targets,targets,targets)))
    axis off
    chasers = chasers * 0;
    targets = targets * 0;
    pause(.001)
    if length(uid)<criticalMass  %% Explode at critical density
        'bang'
        r = rand(length(r),1)* 2 * pi - pi;
        s = rand(length(s),1)* 15 * totalPush;
        targ = fix(rand(tNum,2) * fsize) + 1; %positions
        ts = ones(tNum,1) * targetSpeed; % speed
    end
    end
end

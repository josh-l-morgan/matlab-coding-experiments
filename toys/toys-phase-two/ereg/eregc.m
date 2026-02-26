0%%atan chaser
%%learn to overturn
clear all

%% Choose Variables
fsize = 300; %[300] size of image
tNum = 3; %[3] pick number of targets
targetSpeed = 6; %[0 5] pick speed of targets
bNum = 10000; %[10000] pick number of chasers
totalPush = .1; %[.1] pick chaser thrust
drag = 5; %[1-10] speed = speed * (1-drag/1000)
criticalMass = 200;%[200] at what size does it explode
runSpeed =3; %why isnt it linear?


%% Run speed
targetSpeed = targetSpeed * runSpeed;
totalPush = totalPush * runSpeed;
drag = drag*runSpeed;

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
% y = ones(bNum,1) * fsize/2;
% x = ones(bNum,1) * fsize/2;
r = rand(bNum,1)* 2 * pi - pi;
r = round(r*10)/10;
s = rand(bNum,1) * totalPush * 60 *0;
pp = ones(bNum,1) * totalPush / tNum; % push power
showyx = [y x];

%% Prepare boom
cm = criticalMass;
lastBoom = 1;
%% Make colormaps
baseMap = (1:bNum+1)*10 +70;
baseMap(1) = 0;
peakMap = ((1:bNum+1).^1.2 )*3;
peakMap(1) = 0;
%% Run chase
c = 0;
while 1
    c = c+1;
    tic
    %move Target
    %tr = tr + randn(length(tr),1);
        tr = rand(length(tr),1) * 2 * pi - pi;
    targ(:,1) = targ(:,1) + sin(tr) .* ts;
    targ(:,2) = targ(:,2) + cos(tr) .* ts;
    targ(targ<(fsize/5)) = fsize/5; % wall in targets
    targ(targ>(fsize-fsize/5)) = fsize-fsize/5;

    %%push
    for t = 1: size(targ,1)
        newr = atan2(targ(t,1)-y,targ(t,2) - x);
        my(:,t) = sin(newr); %Add push to momentum
        mx(:,t) = cos(newr);
    end
    smy=sum(my,2); smx = sum(mx,2);

    cy = smy .* pp + sin(r) .* s; %Add push to momentum
    cx = smx .* pp + cos(r) .* s;

    r = atan2(cy, cx);
    s = sqrt(cy.^2 + cx.^2) * (1-drag/1000);
    x = x+ cx;
    y = y+ cy;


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
        scaleTrace = trace * 400/max(100,max(trace(:)));
        showCol = uint8(cat(3,baseMap(chasers+1), scaleTrace, peakMap(chasers+1) * 2));
        image(showCol+uint8(cat(3,targets,targets,targets)))
        axis off
        chasers = chasers * 0;
        targets = targets * 0;
        pause(.001)
        if (length(uid)<criticalMass) & (c >100) %% Explode at critical density
            'bang'
            c = 0;
            sing = 0;
            r = rand(length(r),1)* 2 * pi - pi;
            s = rand(length(s),1) * totalPush * drag * 5;
            if ts<1
                targ = fix(rand(tNum,2) * fsize) + 1; %positions
            end
            boomType = fix(rand*4) + 1;
            
            switch boomType
                case 2 %ribbons
                    numS = rand/max(s) * 10;
                    s = round(s * numS + 1)/numS;
                    sing = 1;
                case 3 %spokes
                    numR = rand * 10;
                    r = round(r*numR+1)/numR;
                    sing = 1;
                case 4 %dots
                    numS = rand/max(s)  * 10;
                    s = round(s * numS +1 )/numS;
                    numR = rand * 10;
                    r = round(r*numR)/numR;
                    sing = 1;
            end

            if sing 
                x = mean(x) * x./x;
                y = mean(y) * y./y;
            end
            lastBoom = boomType;

        end
    end
end

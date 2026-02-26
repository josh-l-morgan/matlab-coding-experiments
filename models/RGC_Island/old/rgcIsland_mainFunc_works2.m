function[] = rgcIsland_mainFunc()


%% Define experiment (ex) variables
%%TCRs
ex.tcr.num = 10;
ex.tcr.cb.distribution = 'even';
ex.tcr.step = .5;
ex.tcr.growSteps = 50; % initiate intrisic size
ex.tcr.branchFrequency = 0.2;
ex.tcr.maxSteps = 25
ex.tcr.branchDeviation = .1; % 0 = no deviation -  1 = random vector

%%RGCs
ex.rgc.num = 3;
ex.rgc.cb.distribution = 'even';
ex.rgc.numTypes = 1;
ex.rgc.step = .5;
ex.rgc.growSteps = 30; % initiate intrisic size
ex.rgc.branchFrequency = 0.8;
ex.rgc.maxSteps = 100;
ex.rgc.branchDeviation = .7; % 0 = no deviation -  1 = random vector



ex.reps = 100000;

ex.field.radius = 100;
ex.field.depth = 50;
ex.field.buf = 10;

ex.retina.radius = 100;

%% set up display
ex.display.contrast = 100;
try
    ex.display.fig = gcf;
catch err
    ex.display.fig = figure;
end
ex.display.axLGN = subplot(1,1,1);

%% make field
disp('making field')
fields = makeField(ex)

%% Make cells
disp('making rgcs')
rgcs = makeRGC(ex);

disp('making tcrs')
tcrs = makeTCR(ex);

fields = refreshFields(ex,fields,tcrs,rgcs)
showFields(ex,fields);

disp('growing initial TCR arbors')
tcrs = growTCR(ex,fields,tcrs,rgcs);

disp('growing RGCs')
rgcs = growRGC(ex,fields,tcrs,rgcs);

disp('refreshing fields')
fields = refreshFields(ex,fields,tcrs,rgcs)
showFields(ex,fields);


%% run model

showFields(ex,fields);
hold on

bD = ex.rgc.branchDeviation;
step = ex.rgc.step;

rgcs = reviveTips(ex,rgcs)

for r = 1:ex.reps

    for i = 1 : length(rgcs)
        cel = rgcs{i};
        newT = cel.skel.gro;


        %%Check stability
        cel.skel.stable = (cel.skel.children>1) | ( cel.skel.junc>0);
        cel.skel.stable(1) = 1;

        %%Get growth info
        L = length(cel.skel.p);
        oldT = newT;
        newT = [L+1:L+length(oldT)];
        cel.skel.vecs = cel.skel.vecs + randn(size(cel.skel.vecs)) * .1;

        if ~isempty(oldT)
            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + cel.skel.vecs(pick,:) * (1-bD);
                cel.skel.vecs(pick,:) =  normVec(changeVec,step);
                cel.skel.vecs(oldNumTips+1,:) = cel.skel.vecs(pick,:) - changeVec;

                cel.skel.stable(oldT(pick)) = 1; %% stabilize branch point
            end

            %%Grow
            for t = 1:length(oldT)
                cel.skel.pos(L+t,:) =  cel.skel.pos(oldT(t),:) + cel.skel.vecs(t,:);
                cel.skel.edge =  cat(1,cel.skel.edge,[oldT(t) newT(t)]);
                cel.skel.p(L+t,1) = oldT(t);
                cel.skel.steps(L+t,1) = cel.skel.steps(oldT(t)) + 1;
                cel.skel.stable(L+t,1) = 0;
                cel.skel.exists(L+t,1) = 1;
                cel.skel.children(oldT(t)) = cel.skel.children(oldT(t)) +1;
                cel.skel.children(L+t,1) = 0;
                cel.skel.junc(L+t,1) = 0;


                nPos = cel.skel.pos(L+t,:);
                nPos(1:2) = nPos(1:2) + fields.rShift;
                nPos(3) = nPos(3) + fields.dShift;
                nPos = round(nPos);
                fields.rgc(sub2ind(fields.size,nPos(1),nPos(2),nPos(3))) = i;

            end


            %%Stop growing
            dists = sqrt(sum(cel.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (cel.skel.pos(newT,3)<0) | (cel.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = cel.skel.steps(newT) > ex.rgc.maxSteps;

            stopGrowing = hitWall | tooLong;
            cel.skel.ret = cat(2,cel.skel.ret,newT(stopGrowing')); %if not growing, retract
            newT = newT(~stopGrowing);
            cel.skel.vecs = cel.skel.vecs(~hitWall,:);

            cel.skel.gro = newT;
        end

        %%Retract
        oldR = cel.skel.ret;
        newR = [];
        cel.skel.children(1) = 100;
        for t = 1:length(oldR)
            rNode = oldR(t); %get retracting node
            pNode = cel.skel.p(rNode); %get parent
            isStable = cel.skel.children(rNode)>1;
            
            if ~isStable %if retracting node is not stabilized

                newR = cat(2,newR,pNode);  %replace retracting node with parent node
                cel.skel.exists(rNode) = 0;
                cel.skel.children(pNode) = cel.skel.children(pNode) -1;
                % if sum(cel.skel.children<0)
                %     'bark'
                %     return
                % end

                %%Remove rNode from skeleton
                keepEdge = sum(cel.skel.edge == rNode,2) == 0;
                cel.skel.edge = cel.skel.edge(keepEdge,:);

                %%Remove rNode from rgc volume
                pos = round(cel.skel.pos(rNode,:));
                pos(1:2) = pos(1:2) + fields.rShift;
                pos(3) = pos(3) + fields.dShift;
                vInd = sub2ind(fields.size,pos(1),pos(2),pos(3));
                if fields.rgc(vInd) == i
                    fields.rgc(vInd) = 0;
                end
            end
        end
        cel.skel.ret = newR;



        rgcs{i} = cel;
    end


    showFields(ex,fields);
    plotCel(ex,fields,cel)
    title(ex.display.axLGN,sprintf('dLGN rep %d',r))
    drawnow


end

%%

end

function checkCel(cel)

liveParents = cel.skel.p(cel.skel.exists>0);
uP = unique(liveParents);
uP = setdiff(uP,0);
cP = hist(liveParents,uP);
trackedChildren = cel.skel.children(uP);
cDif = cP(:)-trackedChildren(:);


end

function rgcs = makeRGC(ex)

%% Make RGC cell bodies
if strcmp(ex.rgc.cb.distribution,'even')
    num = ex.rgc.num;
    [y x d] = dispersePoints(ex.retina.radius,1,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.retina.radius;
    for i = 1:num
        cel.cb.x = x(i);
        cel.cb.y = y(i);
        cel.cb.ang = ang(i);
        cel.cb.eccentricity = ecc(i);
        rgcs{i} = cel;
    end
end

%% Transfer CB to axon starting points
for i = 1:num
    cel = rgcs{i};
    ang = cel.cb.ang;
    ecc = cel.cb.eccentricity;
    aX = cos(ang) .* ecc * ex.field.radius;
    aY = sin(ang) .* ecc * ex.field.radius;
    cel.ax.start.ang = ang;
    cel.ax.start.eccentricity =  ecc;
    cel.ax.start.x = aX;
    cel.ax.start.y = aY;
    cel.ax.start.d = rand * ex.field.depth;
    rgcs{i} = cel;
end

%% Start skeleton
for i = 1:num
    cel = rgcs{i};
    cel.skel.pos = [-1 * ex.field.radius cel.ax.start.x cel.ax.start.d; cel.ax.start.y cel.ax.start.x cel.ax.start.d];
    cel.skel.edge = [1 2];
    cel.skel.steps = [0; 1];
    cel.skel.p = [0; 1];
    cel.skel.gro = 2;
    cel.skel.vecs = [1 0 0];
    cel.skel.ret = []; %retracting
    cel.skel.stable = [1;1]
    cel.skel.exists = 1;
    cel.skel.junc = 0;
    cel.skel.children = [1;0];

    rgcs{i} = cel;
end

end

function [tcrs] = makeTCR(ex)


%% Make TCR cell bodies
if strcmp(ex.tcr.cb.distribution,'even')
    num = ex.tcr.num;
    [y x d] = dispersePoints(ex.field.radius,ex.field.depth,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.field.radius;
    for i = 1:num
        cel.cb.x = x(i);
        cel.cb.y = y(i);
        cel.cb.d = d(i);
        cel.cb.ang = ang(i);
        cel.cb.eccentricity = ecc(i);
        tcrs{i} = cel;
    end
end

%% Transfer CB to axon starting points
for i = 1:num
    cel = tcrs{i};
    cel.dend.start.x = cel.cb.x;
    cel.dend.start.y = cel.cb.y;
    cel.dend.start.d = cel.cb.d;
    tcrs{i} = cel;
end

%% Start skeleton
for i = 1:num
    cel = tcrs{i};
    cel.skel.pos = [cel.dend.start.y cel.dend.start.x cel.dend.start.d];
    cel.skel.edge = [];
    cel.skel.p = [0];
    cel.skel.gro = [];
    cel.skel.ret = []; %retracting
    cel.skel.stable = [1]
    cel.skel.children = 0;
    cel.skel.exists = 1;
    cel.skel.junc = 0;
    cel.skel.steps = 0;
    tcrs{i} = cel;
end

end



function [y,x,d] =  dispersePoints(rad,depth,num,buf)

%%
buf = 10;

ang = rand(num,1) * 2 * pi;
dist = (1-rand(num,1).^2) * rad ;
y = sin(ang) .* dist;
x = cos(ang) .* dist;
d = rand(num,1).* depth;
y = round(y+rad+1+buf);
x = round(x+rad+1+buf);
d = round(d+1+buf);

vol = zeros(rad*2+buf*2,rad*2+buf*2,depth+buf*2);

%%Make walls
walls = vol;
[wy wx wz] = ind2sub(size(walls),find(walls*0+1));
wDist = sqrt((wy-rad-buf-1).^2 + (wx -rad-buf-1).^2);
wDist(wDist<rad) = 0;
walls(:) = wDist;
walls(:,:,1:buf) = rad;
walls(:,:,end-buf+1:end) = rad;

moveEach = ceil(num/3);
for r = 1:50

    vol = vol*0;
    inds = sub2ind(size(vol),round(y),round(x),round(d));
    uInds = unique(inds);
    if length(uInds)>1
        indC = hist(inds,uInds);
    else
        indC = 1;
    end
    vol(uInds) = indC;

    gVol1 = imgaussfilt3(vol,rad/30);
    gVol2 = imgaussfilt3(vol,rad/100);
    gVol = gVol1+gVol2*3;

    gVal = gVol(inds);

    [v idx] = sort(gVal,'descend');
    topCrowd = idx(1:moveEach);

    [Gx,Gy,Gz] = imgradientxyz(gVol+walls,'central');

    a = [ 0 0 0; 0 1 0; 0 0 0];
    [bx by bz] = imgradientxyz(a);

    vX = Gx(inds);
    vY = Gy(inds);
    vZ = Gz(inds);

    vXb = vX./abs(vX);
    vYb = vY./abs(vY);
    vZb = vZ./abs(vZ);
    vXb(isnan(vXb)) = 0;
    vYb(isnan(vYb)) = 0;
    vZb(isnan(vZb)) = 0;

    newX = round(x - vXb .* rand(num,1) * 3);
    newY = round(y - vYb .* rand(num,1) * 3);
    newZ = round(d - vZb .* rand(num,1) * 3);

    newInd = sub2ind(size(walls),newY,newX,newZ);
    notWall = walls(newInd)==0;

    %moveNow = topCrowd(notWall(topCrowd));
    moveNow = find(notWall);

    x(moveNow) = newX(moveNow);
    y(moveNow) = newY(moveNow);
    d(moveNow) = newZ(moveNow);

    if 0

        subplot(1,2,1)
        image(sum(gVol,3)*1000)
        subplot(1,2,2)
        scatter3(y,x,d)
        ylim([0 rad*2])
        xlim([0 rad*2])
        view(0,90)
        drawnow
    end

end

x = x-buf - 1 - rad;
y = y-buf - 1 - rad;
d = d-buf;

end



function [] = plotTissue(ex,rgcs,tcrs)

fig = ex.display.fig;
ax = ex.display.axLGN;
cla(ax)
hold on
for i = 1:length(tcrs)
    cel = tcrs{i};
    scatter3(ax, cel.cb.x, cel.cb.y,cel.cb.d,'o','b');
    scatter3(ax,cel.skel.pos(:,2),cel.skel.pos(:,1),cel.skel.pos(:,3),'.','b');

    % if size(cel.skel.pos,1)>1
    %     plotS1 = cel.skel.pos(cel.skel.edge(:,1),:);
    %     plotS2 = cel.skel.pos(cel.skel.edge(:,2),:);
    %     plot3([plotS1(:,2) plotS2(:,2)]', [plotS1(:,1) plotS2(:,1)]', [plotS1(:,3) plotS2(:,3)]','b')
    % end
end

for i = 1:length(rgcs)
    cel = rgcs{i};
    scatter3(ax,cel.skel.pos(:,2),cel.skel.pos(:,1),cel.skel.pos(:,3),'.','r');
    % plotS1 = cel.skel.pos(cel.skel.edge(:,1),:);
    % plotS2 = cel.skel.pos(cel.skel.edge(:,2),:);
    % plot3([plotS1(:,2) plotS2(:,2)]', [plotS1(:,1) plotS2(:,1)]', [plotS1(:,3) plotS2(:,3)]','r')

end

axis(ax,'equal')
xlim([ex.field.radius * -1 ex.field.radius]);
ylim([ex.field.radius * -1 ex.field.radius]);

drawnow
end



function [] = plotCel(ex,fields, cel,dim)

if ~exist('dim','var')
    dim = 2;
end

fig = ex.display.fig;
ax = ex.display.axLGN;



if dim == 3
    pos = cel.skel.pos;
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    
    scatter3(ax,pos(:,2),pos(:,1),pos(:,3),'.','r');

    % if size(cel.skel.pos,1)>1
    %     plotS1 = pos(cel.skel.edge(:,1),:);
    %     plotS2 = pos(cel.skel.edge(:,2),:);
    %     plot3([plotS1(:,2) plotS2(:,2)]', [plotS1(:,1) plotS2(:,1)]', [plotS1(:,3) plotS2(:,3)]','r')
    % end
else
    pos = cel.skel.pos(:,1:2);
    pos = pos + fields.rShift;
    alive = cel.skel.exists>0;
    c0 = cel.skel.children==0;
    c1 = cel.skel.children == 1;
    c2 = cel.skel.children > 1;
    scatter(ax,pos(alive & c0,2),pos(alive & c0,1),'.','markeredgecolor',[0 0 1]);
    scatter(ax,pos(alive & c1,2),pos(alive & c1,1),'.','markeredgecolor',[1 0 0]);
    scatter(ax,pos(alive & c2,2),pos(alive & c2,1),'.','markeredgecolor',[0 1 0]);

    %scatter(ax,pos(~alive,2),pos(~alive,1),'.','markeredgecolor',[.7 .7 .7]);

    % if size(cel.skel.pos,1)>1
    %     plotS1 = pos(cel.skel.edge(:,1),1:2);
    %     plotS2 = pos(cel.skel.edge(:,2),1:2);
    %     plot([plotS1(:,2) plotS2(:,2)]', [plotS1(:,1) plotS2(:,1)]','r')
    % end
end

%
% axis(ax,'equal')
% xlim([ex.field.radius * -1 ex.field.radius]);
% ylim([ex.field.radius * -1 ex.field.radius]);

end



function [tcrs] = growTCR(ex,fields,tcrs,rgcs)

numPrimaries = 3;
step = ex.tcr.step;
for i = 1:length(tcrs)

    cel = tcrs{i};

    %% Make primaries
    gro = [2:numPrimaries+1];
    oldT = ones(numPrimaries,1);
    vecs = normVec(randn(numPrimaries,3),step);

    cel.skel.gro = gro;
    cel.skel.vecs = vecs;
    L = 1;
    for t = 1:length(oldT)
        cel.skel.pos(L+t,:) =  cel.skel.pos(oldT(t),:) + cel.skel.vecs(t,:);
        cel.skel.edge =  cat(1,cel.skel.edge,[oldT(t) cel.skel.gro(t)]);
        cel.skel.p(L+t,1) = oldT(t);
        cel.skel.children(oldT(t)) = cel.skel.children(oldT(t)) +1;
        cel.skel.steps(L+t,1) = 1;
        cel.skel.stable(L+t,1) = 0;
        cel.skel.children(L+t,1) = 0;
        cel.skel.exists(L+t,1) = 1;
        cel.skel.junc(L+t,1) = 0;

    end


    %% Grow tips

    newT = cel.skel.gro;
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.tcr.growSteps

        if ~isempty(newT)
            L = length(cel.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            cel.skel.vecs = cel.skel.vecs + randn(size(cel.skel.vecs)) * .1;

            %%Branch
            if rand < ex.tcr.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + cel.skel.vecs(pick,:) * (1-bD);
                cel.skel.vecs(pick,:) =  normVec(changeVec,step);

                cel.skel.vecs(oldNumTips+1,:) = cel.skel.vecs(pick,:) - changeVec;
                cel.skel.stable(oldT(pick)) = 1;

            end

            %%Grow
            for t = 1:length(oldT)
                cel.skel.pos(L+t,:) =  cel.skel.pos(oldT(t),:) + cel.skel.vecs(t,:);
                cel.skel.edge =  cat(1,cel.skel.edge,[oldT(t) newT(t)]);
                cel.skel.p(L+t,1) = oldT(t);
                cel.skel.steps(L+t,1) = cel.skel.steps(oldT(t)) + 1;
                cel.skel.children(oldT(t)) = cel.skel.children(oldT(t)) +1;
                cel.skel.children(L+t,1) = 0;

            end

            %%Stop growing
            dists = sqrt(sum(cel.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (cel.skel.pos(newT,3)<0) | (cel.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = cel.skel.steps(newT) > ex.tcr.maxSteps * 1000;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            cel.skel.vecs = cel.skel.vecs(~hitWall,:);


        end

    end
    cel.skel.gro = newT;
    tcrs{i} = cel;

    fields = refreshFields(ex,fields,tcrs,rgcs)
    showFields(ex,fields);


end

end


function [vecs] = normVec(vecs,step);
%%Change vector lengths to step
dists = sqrt(sum(vecs.^2,2));
vecs = vecs./[dists dists dists] * step;
end


function [rgcs] = growRGC(ex,fields,tcrs,rgcs)

step = ex.rgc.step;
for i = 1:length(rgcs)

    cel = rgcs{i};


    %% Grow tips

    newT = cel.skel.gro;
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.rgc.growSteps

        if ~isempty(newT)
            L = length(cel.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            cel.skel.vecs = cel.skel.vecs + randn(size(cel.skel.vecs)) * .1;

            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + cel.skel.vecs(pick,:) * (1-bD);
                cel.skel.vecs(pick,:) =  normVec(changeVec,step);
                cel.skel.vecs(oldNumTips+1,:) = cel.skel.vecs(pick,:) - changeVec;
                cel.skel.stable(oldT(pick)) = 1;

            end

            %%Grow
            for t = 1:length(oldT)
                cel.skel.pos(L+t,:) =  cel.skel.pos(oldT(t),:) + cel.skel.vecs(t,:);
                cel.skel.edge =  cat(1,cel.skel.edge,[oldT(t) newT(t)]);
                cel.skel.p(L+t,1) = oldT(t);
                cel.skel.steps(L+t,1) = cel.skel.steps(oldT(t)) + 1;
                cel.skel.stable(L+t,1) = 0;
                cel.skel.exists(L+t,1) = 1;
                cel.skel.children(oldT(t)) = cel.skel.children(oldT(t)) +1;
                cel.skel.children(L+t,1) = 0;
                cel.skel.junc(L+t,1) = 0;
            end

            %%Stop growing
            dists = sqrt(sum(cel.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (cel.skel.pos(newT,3)<0) | (cel.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = cel.skel.steps(newT) > ex.rgc.maxSteps * 1000;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            cel.skel.vecs = cel.skel.vecs(~hitWall,:);


        end

    end

    cel.skel.gro = newT;
    rgcs{i} = cel;
    fields = refreshFields(ex,fields,tcrs,rgcs)
    showFields(ex,fields);


end


end

function [rgcs] = reviveTips(ex,rgcs)

for i = 1:length(rgcs)
    cel = rgcs{i};

    nodes = 1:length(cel.skel.p);
    tips = setdiff(nodes,cel.skel.p);
    vecs = cel.skel.pos(tips,:) - cel.skel.pos(cel.skel.p(tips),:);
    vecs = normVec(vecs,ex.rgc.step);
    cel.skel.gro = tips;
    cel.skel.vecs = vecs;

    rgcs{i} = cel;


end

end


function [fields] = makeField(ex)


%%
buf = ex.field.buf;
rad = ex.field.radius;
depth = ex.field.depth;

rShift = buf + rad + 1;

vol = zeros(rad*2+buf*2 +1,rad*2+buf*2+1,depth+buf*2 + 1);

%%Make walls
walls = vol;
[wy wx wz] = ind2sub(size(walls),find(walls*0+1));
wDist = sqrt((wy-rShift).^2 + (wx -rShift).^2);
walls(:) = wDist>rad;
walls(:,:,1:buf) = 1;
walls(:,:,end-buf+1:end) = 1;

fields.vol = vol;
fields.walls = walls
fields.buf = buf;
fields.rShift = rShift;
fields.dShift = buf + 1;



end



function [fields] = refreshFields(ex,fields,tcrs,rgcs)

fields.size = size(fields.vol);

fields.tcr = fields.vol;
for i = 1:length(tcrs);

    cel = tcrs{i};
    pos = cel.skel.pos;
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    pos = round(pos);
    inds = sub2ind(fields.size, pos(:,1),pos(:,2),pos(:,3));
    fields.tcr(inds) = i;

end

fields.rgc = fields.vol;
for i = 1:length(rgcs);

    cel = rgcs{i};
    pos = cel.skel.pos;
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    pos = round(pos);
    inds = sub2ind(fields.size, pos(:,1),pos(:,2),pos(:,3));
    fields.rgc(inds) = i;

end

end

function showFields(ex,fields)

sumTCR = sum(fields.tcr > 0,3);
sumRGC = sum(fields.rgc > 0,3);

tweakRGC = sumRGC;
tweakRGC = tweakRGC/ex.field.depth;
tweakRGC = tweakRGC.^.4;
tweakRGC = tweakRGC * 205;
maskRGC = (sumRGC>0)*50;
tweakRGC = tweakRGC + maskRGC;
%
% tweakTCR = sumTCR;
% tweakTCR = tweakTCR/ex.field.depth;
% tweakTCR = tweakTCR.^.2;
% tweakTCR = tweakTCR * ex.field.depth;
%

contrast = ex.display.contrast;
sumCol = cat(3,sumTCR * contrast, tweakRGC, sumTCR * contrast);

cla(ex.display.axLGN)
xlim([1 fields.size(2)])
ylim([1 fields.size(1)])
image(ex.display.axLGN,uint8(sumCol));

end








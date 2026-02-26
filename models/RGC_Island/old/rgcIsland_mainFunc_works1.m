function[] = rgcIsland_mainFunc()


%% Define experiment (ex) variables
%%TCRs
ex.tcr.num = 100;
ex.tcr.cb.distribution = 'even';
ex.tcr.step = .5;
ex.tcr.growSteps = 50; % initiate intrisic size
ex.tcr.branchFrequency = 0.2;
ex.tcr.maxSteps = 25
ex.tcr.branchDeviation = .1; % 0 = no deviation -  1 = random vector

%%RGCs
ex.rgc.num = 100;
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
bD = ex.rgc.branchDeviation;
step = ex.rgc.step;

rgcs = reviveTips(ex,rgcs)

for r = 1:ex.reps

    for i = 1 : length(rgcs)
    rgc = rgcs{i};
    newT = rgc.skel.tips;

        if ~isempty(newT)
            L = length(rgc.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            rgc.skel.vecs = rgc.skel.vecs + randn(size(rgc.skel.vecs)) * .1;

            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + rgc.skel.vecs(pick,:) * (1-bD);
                rgc.skel.vecs(pick,:) =  normVec(changeVec,step);
                rgc.skel.vecs(oldNumTips+1,:) = rgc.skel.vecs(pick,:) - changeVec;

            end

            %%Grow
            for t = 1:length(oldT)
                rgc.skel.pos(L+t,:) =  rgc.skel.pos(oldT(t),:) + rgc.skel.vecs(t,:);
                rgc.skel.edge =  cat(1,rgc.skel.edge,[oldT(t) newT(t)]);
                rgc.skel.p(L+t,1) = oldT(t);
                rgc.skel.steps(L+t,1) = rgc.skel.steps(oldT(t)) + 1;

                nPos = rgc.skel.pos(L+t,:);
                nPos(1:2) = nPos(1:2) + fields.rShift;
                nPos(3) = nPos(3) + fields.dShift;
                nPos = round(nPos);
                fields.rgc(sub2ind(fields.size,nPos(1),nPos(2),nPos(3))) = i;

            end

            %%Stop growing
            dists = sqrt(sum(rgc.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (rgc.skel.pos(newT,3)<0) | (rgc.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = rgc.skel.steps(newT) > ex.rgc.maxSteps;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            rgc.skel.vecs = rgc.skel.vecs(~hitWall,:);
            
            rgc.skel.tips = newT;

        end
        rgcs{i} = rgc;
    end

    
    showFields(ex,fields);
    title(ex.display.axLGN,sprintf('dLGN rep %d',r))


end



end


function rgcs = makeRGC(ex)

%% Make RGC cell bodies
if strcmp(ex.rgc.cb.distribution,'even')
    num = ex.rgc.num;
    [y x d] = dispersePoints(ex.retina.radius,1,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.retina.radius;
    for i = 1:num
        rgc.cb.x = x(i);
        rgc.cb.y = y(i);
        rgc.cb.ang = ang(i);
        rgc.cb.eccentricity = ecc(i);
        rgcs{i} = rgc;
    end
end

%% Transfer CB to axon starting points
for i = 1:num
    rgc = rgcs{i};
    ang = rgc.cb.ang;
    ecc = rgc.cb.eccentricity;
    aX = cos(ang) .* ecc * ex.field.radius;
    aY = sin(ang) .* ecc * ex.field.radius;
    rgc.ax.start.ang = ang;
    rgc.ax.start.eccentricity =  ecc;
    rgc.ax.start.x = aX;
    rgc.ax.start.y = aY;
    rgc.ax.start.d = rand * ex.field.depth;
    rgcs{i} = rgc;
end

%% Start skeleton
for i = 1:num
    rgc = rgcs{i};
    rgc.skel.pos = [-1 * ex.field.radius rgc.ax.start.x rgc.ax.start.d; rgc.ax.start.y rgc.ax.start.x rgc.ax.start.d];
    rgc.skel.edge = [1 2];
    rgc.skel.steps = [0; 1];
    rgc.skel.p = [0; 1];
    rgc.skel.tips = 2;
    rgc.skel.vecs = [1 0 0];
    rgc.skel.ret = []; %retracting
    rgc.skel.stable = [1;1]
    rgcs{i} = rgc;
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
        tcr.cb.x = x(i);
        tcr.cb.y = y(i);
        tcr.cb.d = d(i);
        tcr.cb.ang = ang(i);
        tcr.cb.eccentricity = ecc(i);
        tcrs{i} = tcr;
    end
end

%% Transfer CB to axon starting points
for i = 1:num
    tcr = tcrs{i};
    tcr.dend.start.x = tcr.cb.x;
    tcr.dend.start.y = tcr.cb.y;
    tcr.dend.start.d = tcr.cb.d;
    tcrs{i} = tcr;
end

%% Start skeleton
for i = 1:num
    tcr = tcrs{i};
    tcr.skel.pos = [tcr.dend.start.y tcr.dend.start.x tcr.dend.start.d];
    tcr.skel.edge = [];
    tcr.skel.p = [0];
    tcr.skel.tip = [];
    tcr.skel.ret = []; %retracting
    tcr.skel.stable = [1;1]
    tcr.skel.steps = 0;
    tcrs{i} = tcr;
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
    indC = hist(inds,uInds);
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


function [tcrs] = growTCR(ex,fields,tcrs,rgcs)

numPrimaries = 3;
step = ex.tcr.step;
for i = 1:length(tcrs)

    tcr = tcrs{i};

    %% Make primaries
    tips = [2:numPrimaries+1];
    oldT = ones(numPrimaries,1);
    vecs = normVec(randn(numPrimaries,3),step);

    tcr.skel.tips = tips;
    tcr.skel.vecs = vecs;
    L = 1;
    for t = 1:length(oldT)
        tcr.skel.pos(L+t,:) =  tcr.skel.pos(oldT(t),:) + tcr.skel.vecs(t,:);
        tcr.skel.edge =  cat(1,tcr.skel.edge,[oldT(t) tcr.skel.tips(t)]);
        tcr.skel.p(L+t,1) = oldT(t);
        tcr.skel.steps(L+t,1) = 1;
    end


    %% Grow tips

    newT = tcr.skel.tips;
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.tcr.growSteps

        if ~isempty(newT)
            L = length(tcr.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            tcr.skel.vecs = tcr.skel.vecs + randn(size(tcr.skel.vecs)) * .1;

            %%Branch
            if rand < ex.tcr.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + tcr.skel.vecs(pick,:) * (1-bD);
                tcr.skel.vecs(pick,:) =  normVec(changeVec,step);

                tcr.skel.vecs(oldNumTips+1,:) = tcr.skel.vecs(pick,:) - changeVec;

            end

            %%Grow
            for t = 1:length(oldT)
                tcr.skel.pos(L+t,:) =  tcr.skel.pos(oldT(t),:) + tcr.skel.vecs(t,:);
                tcr.skel.edge =  cat(1,tcr.skel.edge,[oldT(t) newT(t)]);
                tcr.skel.p(L+t,1) = oldT(t);
                tcr.skel.steps(L+t,1) = tcr.skel.steps(oldT(t)) + 1;

            end

            %%Stop growing
            dists = sqrt(sum(tcr.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (tcr.skel.pos(newT,3)<0) | (tcr.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = tcr.skel.steps(newT) > ex.tcr.maxSteps * 1000;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            tcr.skel.vecs = tcr.skel.vecs(~hitWall,:);


        end

    end
    tcr.skel.tips = newT;
    tcrs{i} = tcr;
       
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

    rgc = rgcs{i};


    %% Grow tips

    newT = rgc.skel.tips;
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.rgc.growSteps

        if ~isempty(newT)
            L = length(rgc.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            rgc.skel.vecs = rgc.skel.vecs + randn(size(rgc.skel.vecs)) * .1;

            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT(oldNumTips+1) = L+length(oldT);

                changeVec = normVec(randn(1,3),step) * bD + rgc.skel.vecs(pick,:) * (1-bD);
                rgc.skel.vecs(pick,:) =  normVec(changeVec,step);
                rgc.skel.vecs(oldNumTips+1,:) = rgc.skel.vecs(pick,:) - changeVec;

            end

            %%Grow
            for t = 1:length(oldT)
                rgc.skel.pos(L+t,:) =  rgc.skel.pos(oldT(t),:) + rgc.skel.vecs(t,:);
                rgc.skel.edge =  cat(1,rgc.skel.edge,[oldT(t) newT(t)]);
                rgc.skel.p(L+t,1) = oldT(t);
                rgc.skel.steps(L+t,1) = rgc.skel.steps(oldT(t)) + 1;

            end

            %%Stop growing
            dists = sqrt(sum(rgc.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (rgc.skel.pos(newT,3)<0) | (rgc.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = rgc.skel.steps(newT) > ex.rgc.maxSteps * 1000;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            rgc.skel.vecs = rgc.skel.vecs(~hitWall,:);


        end

    end

    rgc.skel.tips = newT;
    rgcs{i} = rgc;
   fields = refreshFields(ex,fields,tcrs,rgcs)
showFields(ex,fields);


end


end

function [rgcs] = reviveTips(ex,rgcs)

for i = 1:length(rgcs)
    rgc = rgcs{i};

    nodes = 1:length(rgc.skel.p);
    tips = setdiff(nodes,rgc.skel.p);
    vecs = rgc.skel.pos(tips,:) - rgc.skel.pos(rgc.skel.p(tips),:);
    vecs = normVec(vecs,ex.rgc.step);
    rgc.skel.tips = tips;
    rgc.skel.vecs = vecs;

    rgcs{i} = rgc;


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
    
    tcr = tcrs{i};
    pos = tcr.skel.pos;
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    pos = round(pos);
    inds = sub2ind(fields.size, pos(:,1),pos(:,2),pos(:,3));
    fields.tcr(inds) = i;

end

fields.rgc = fields.vol;
for i = 1:length(rgcs);
    
    rgc = rgcs{i};
    pos = rgc.skel.pos;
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

% 
% targCon = 500/mean(sumRGC(:));
% if targCon>ex.display.contrast
%     ex.display.contrast = ex.display.contrast + 5;
% else
%     ex.display.contrast = ex.display.contrast - 5;
% end


contrast = ex.display.contrast;
sumCol = cat(3,sumTCR * contrast, tweakRGC, sumTCR * contrast);

cla(ex.display.axLGN)
xlim([1 fields.size(2)])
ylim([1 fields.size(1)])
image(ex.display.axLGN,uint8(sumCol));
drawnow


end








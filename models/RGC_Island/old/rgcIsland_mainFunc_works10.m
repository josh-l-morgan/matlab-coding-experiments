function [] = rgcIsland_mainFunc()

%%Rules
%{

0) Cells grow as node-edge skeletons in a three dimensional space
0) The extension and retraction of branches reflects the frequency that
currently growing tips branch to form two tips, the frequency that new tips
are formed from non-tip branches, the frequency that growing tips stop
growing.
0) If a tip stops growing, it starts retracting.
0) Tips will retract until it reaches a stable node.
0) The stability of skeleton nodes depends on how many children it has
(children>1 = stable) and whether it has formed a junction.

0) Cells leave IDs in 3D voxel space that can serve as cell recognition identifiers for other cells
0) Only one cell ID of a given cell type is allowed in each voxel

0) When cells overlap in voxel space, they can form junctions in voxel space.
0) Only one junction is allowed in each voxel


0) The stability of junctions drifts each itteration
0) Junctions have some probability of forming synapses
0) Junctions with synapses are stable

%}

%% Define experiment (ex) variables

%%Display
ex.display.plotFrequency = 100; % display every X itterations
ex.display.contrast = 100;


%%Core experimental parameters
ex.tcr.num = 50; %300
ex.rgc.num = 50;

%%Morphology
%%---TCRs
ex.tcr.cb.distribution = 'even';
ex.tcr.step = .5;
ex.tcr.growSteps = 50; % itterations before giving up on tip
ex.tcr.branchFrequency = 0.1;
ex.tcr.maxSteps = 10; % 50 allowed steps from root
ex.tcr.branchDeviation = .05; % 0 = no deviation -  1 = random vector
ex.tcr.growDeviation = 0.05; % .02 = slow curve
ex.tcr.targetSize = 1000; % target number of nodes (~1000)
%%---RGCs
ex.rgc.cb.distribution = 'even';
ex.rgc.numTypes = 1;
ex.rgc.step = .5;
ex.rgc.growSteps = 30; % initiate intrisic size
ex.rgc.branchFrequency = 0.8; %Growing tip splits
ex.rgc.maxSteps = 100;
ex.rgc.branchDeviation = .7; % 0 = no deviation -  1 = random vector
ex.rgc.growDeviation = .1; % .1 = slow curve
ex.rgc.sproutFrequency = 0.5; %Extension from branch
ex.rgc.targetSize = 1000; % target number of nodes (~1000)

%%Synaptic Transmission
ex.tcr.fireThresh = 5; %threshold at wich to fire (1 = max synapse drive)

%%Synaptic remodelling
%%--Synapse Formation
ex.junc.r2t.convertToSyn = .1; %Frequency that junction 
ex.syn.r2t.growthRate = .01; % randn * growthrate
%%--Synapse elimination
ex.r2t.minAgeEliminate = 10;
ex.r2t.maxWeightElimiate = .01;
ex.r2t.probToEliminate = .5;
%%--RGC distribution of resources to synapses based on their success rate
ex.rgc.synGrowPerItt = .1; % How much resources are available to distribute to all synapses each itteration
ex.rgc.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.rgc.weightRank = 0.9; % fraction of resource distribution determined by success rank
ex.rgc.synSuccessFade = 0.9; % each itteration, previous successes fade

%%Ret activity
waveType = 2; %1 = custom; 2 = seems good, 3 = skinny, dense, pretty
waveProps = [50 100 30 20 100; 50 20 10 8 50; 100 20 10 5 100];
ex.ret.threshold = waveProps(waveType,1); %20
ex.ret.refractory = waveProps(waveType,2); %20
ex.ret.burstLength = waveProps(waveType,3); %5
ex.ret.spread = waveProps(waveType,4);
ex.ret.spreadMag = waveProps(waveType,5);

%%Juncs
ex.junc.maxDist = 2;
ex.junc.r2t.startStrength = 1;
ex.junc.r2t.strengthDrift = .01; % strength = randn * strength drift every itteration

%%Tissue Size
ex.field.radius = 100;
ex.field.depth = 50;
ex.field.buf = 10;
ex.retina.radius = 100;

%%Other
ex.reps = 100000;


%% Start defining other information

%%Track activity
oi.act.rgc = [];
oi.act.tcr = [];

%%Track display
try
    oi.display.fig = gcf;
catch err
    oi.display.fig = figure;
end
oi.display.axLGN = subplot(3,3,[5 6 8 9]);
oi.display.axRetina = subplot(3,3,1);
oi.display.axMapping = subplot(3,3,4);
oi.display.axLGN2 = subplot(3,3,7);
oi.display.dataBar1 = subplot(3,3,2);
oi.display.dataBar2 = subplot(3,3,3);

oi.display.jetMap = jet(255);
oi.display.jetMap(1,:) = [0 0 0];

colormap(oi.display.dataBar2,oi.display.jetMap);


%% experimental pre calculations

if 0 %debugging
    global ex rgcs tcrs juncs fields syn
end

%% make field
disp('making field')
fields = makeField(ex);


%% Make cells
disp('making rgcs')
rgcs = makeRGC(ex);

disp('making tcrs')
tcrs = makeTCR(ex);

juncs.r2t = [];
juncs.r2tStrength = [];

syn = makeSyn(ex);



fields = refreshFields(ex,fields,tcrs,rgcs);
showFields(ex, oi, fields,syn);

disp('growing initial TCR arbors')
tcrs = growTCR(ex,oi,fields,tcrs,rgcs);

disp('growing RGCs')
rgcs = growRGC(ex,oi,fields,tcrs,rgcs);

disp('refreshing fields')
fields = refreshFields(ex,fields,tcrs,rgcs);
showFields(ex, oi, fields,syn);


%% run model

showFields(ex, oi, fields,syn);
set(oi.display.axLGN,'nextplot','add')
set(oi.display.axLGN2,'nextplot','add')
set(oi.display.axMapping,'nextplot','add')


%%Asigning Retina position ID to rgcs
rgcCB = zeros(length(rgcs),2);
for i = 1:length(rgcs)
    rgcCB(i,2) = rgcs{i}.cb.x;
    rgcCB(i,1) = rgcs{i}.cb.y;
end
rgcCB = rgcCB + fields.rShift;
fields.ret.rgcInd = sub2ind(fields.size,rgcCB(:,1),rgcCB(:,2));

%%Simplify some variable names
bD = ex.rgc.branchDeviation;
step = ex.rgc.step;

%%Restart growth of RGC tips
rgcs = reviveTips(ex,rgcs);

for r = 1:ex.reps


    %%Eliminate synapse
    [juncs syn] = cleanJuncs(juncs,syn);
    syn.r2t.age = syn.r2t.age + 1;
    oldEnough = syn.r2t.age >= ex.r2t.minAgeEliminate;
    tooWeak = syn.r2t.weight <= ex.r2t.maxWeightElimiate;
    badLuck = rand(size(syn.r2t.weight)) < ex.r2t.probToEliminate;
    removeSyn = find(oldEnough & tooWeak & badLuck);
    syn.r2t.exist(removeSyn) = 0;
    [syn juncs] = cleanSyn(syn,juncs,ex);

    %%Wave retina
    [fields rgcs oi] = retWave(ex, oi, fields,rgcs);
    title(oi.display.axRetina,sprintf('retinal activity. time = %d',r));
    drawnow

    %%Drift synapse weight
    syn.r2t.weight = syn.r2t.weight + randn(length(syn.r2t.weight),1) * ex.syn.r2t.growthRate;
    syn.r2t.weight(syn.r2t.weight>1) = 1;
    syn.r2t.weight(syn.r2t.weight<0) = 0;

    %%Drift junction strength
    juncs.r2tStrength = randn(length(juncs.r2tStrength),1) * ex.junc.r2t.strengthDrift;
    juncs.r2tStrength(juncs.r2tStrength>1) = 1;
    juncs.r2tStrength(juncs.r2tStrength<0) = -1;
    juncs.r2tStrength(syn.r2t.juncID) = 1;

    for i = 1 : length(rgcs)
        cel = rgcs{i};

        %%Cell maintenance
        cel = cleanExistance(cel);

        %%Stabalize nodes
        cel.skel.stable = (cel.skel.children>1); %Stabalize branch points
        jNodes = find(cel.skel.junc>0); %% Stabalize strong junctions
        jIDs = cel.skel.junc(jNodes);
        juncStrength = juncs.r2tStrength(jIDs);
        juncStrength(juncStrength<0) = 0;
        cel.skel.stable(jNodes) = cel.skel.stable(jNodes) + juncStrength;
        %cel.skel.stable(jNodes) = 0; %%!!!! debug

        %%Slow global fixes
        if mod(r,100) == 0
            fields = refreshFields(ex,fields,tcrs,rgcs);
        end

        %%Grow synapses
        synIDs = find(syn.r2t.pre == cel.id);
        success = syn.r2t.success(synIDs,:);
        [sortSuc idxSuc] = sort(success,'ascend');
        scaleSuc = idxSuc/length(idxSuc); %ranks become zero to one
        scaleSuc = (ones(size(scaleSuc)) * (1 - ex.rgc.weightRank)) + ...
            (scaleSuc * ex.rgc.weightRank);
        scaleSuc = scaleSuc/sum(scaleSuc);% ranks sum to 1
        addWeight = scaleSuc * ex.rgc.synGrowPerItt;
        syn.r2t.weight(synIDs) = syn.r2t.weight(synIDs) + addWeight;

        %%Get growth info
        L = length(cel.skel.p);
        oldT = cel.skel.gro;
        newT = [L+1:L+length(oldT)];
        cel.skel.vecs = normVec(cel.skel.vecs + randn(size(cel.skel.vecs)) ...
            * ex.rgc.growDeviation,ex.rgc.step);

        %%Extension
        if rand < ex.rgc.sproutFrequency
            pick = ceil(rand * (L-1))+1;
            oldNumTips = length(oldT);

            oldT(oldNumTips+1) = pick;

            pos2 = cel.skel.pos(pick,:);
            pos1 = cel.skel.pos(cel.skel.p(pick),:);
            vec = pos2-pos1;

            changeVec = normVec(randn(1,3),step) * bD + vec * (1-bD);
            cel.skel.vecs(oldNumTips+1,:) = vec - changeVec;

            cel.skel.stable(pick) = 1; %% stabilize branch point

        end



        %%If growing tips
        if ~isempty(oldT)

            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);
                oldT(oldNumTips+1) = oldT(pick);
                changeVec = normVec(randn(1,3),step) * bD + cel.skel.vecs(pick,:) * (1-bD);
                cel.skel.vecs(pick,:) =  normVec(changeVec,step);
                cel.skel.vecs(oldNumTips+1,:) = cel.skel.vecs(pick,:) - changeVec;
                cel.skel.stable(oldT(pick)) = 1; %% stabilize branch point
            end

            %%Grow
            [cel freshT] = groCel(cel,oldT);

            %%Add growth to volume
            for t = 1:length(freshT)

                %%Add to field
                nPos = cel.skel.pos(freshT(t),:);
                nPos(1:2) = nPos(1:2) + fields.rShift;
                nPos(3) = nPos(3) + fields.dShift;
                nPos = round(nPos);
                nInd = sub2ind(fields.size,nPos(1),nPos(2),nPos(3));
                fields.rgc(nInd) = i;

                %%Form junction
                tcrFid = fields.tcr(nInd);
                if tcrFid>0
                    cNode = freshT(t);
                    other = tcrs{tcrFid};
                    [juncs cel fields] = formJunc(ex,juncs,cel,cNode,other,fields);
                end

            end


            %%Stop growing newT

            %%Stop at border
            dists = sqrt(sum(cel.skel.pos(freshT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (cel.skel.pos(freshT,3)<0) | (cel.skel.pos(freshT,3)> ex.field.depth) | hitSides;

            %%Stop because too many nodes from root node
            tooLong = cel.skel.steps(freshT) > ex.rgc.maxSteps;

            %%Stop because arbor too big
            skelSize = size(cel.skel.pos,1);
            skelScale = max(0,skelSize / ex.rgc.targetSize - 1); %normalize to 0 = target
            skelScale = min(skelScale * pi/2+pi/2,3/2*pi); %scale to pi/2 to 3/2 *pi
            retThresh = sin(skelScale)/2 + .5;
            tooBig = rand(length(freshT),1)>retThresh;

            stopGrowing = hitWall | tooLong | tooBig;

            cel.skel.vecs = cel.skel.vecs(~stopGrowing,:);
            cel.skel.gro = freshT(~stopGrowing);


        end

        %%Convert junc to syn
        jL = length(juncs.r2t);
        convert = find(rand(jL,1) < ex.junc.r2t.convertToSyn);
        if ~isempty(convert)
            for s = 1:length(convert)
                jID = convert(s);
                %[syn juncs] = addSyn(syn juncs jID);

                if ~juncs.r2t(jID).syn
                    juncs.r2t(jID).syn = 1;
                    sID = size(syn.r2t.weight,1)+1;
                    syn.r2t.pre(sID,1) = juncs.r2t(jID).cell1; %pre cell
                    syn.r2t.post(sID,1) = juncs.r2t(jID).cell2; %post cell
                    syn.r2t.weight(sID,1) = 0; %weight
                    syn.r2t.juncID(sID,1) = jID; %junction identifier
                    syn.r2t.conR(sID,length(tcrs)) = 0;
                    syn.r2t.cInd = sub2ind([sID length(tcrs)],[1:sID]',syn.r2t.post);
                    syn.r2t.exists(sID,1) = 1;
                    syn.r2t.vInd(sID,1) = juncs.r2t(jID).vInd;
                    syn.r2t.success(sID,1) = 0;
                    syn.r2t.age(sID,1) = 1;
                end
            end
        end




        %%Retract
        %Choose tips for retraction
        isTip = cel.skel.children == 0;
        ret = isTip & ~cel.skel.stable;
        ret(cel.skel.gro) = 0;
        cel.skel.ret = find(ret);


        oldR = cel.skel.ret;
        newR = [];
        cel.skel.children(1) = 100;
        for t = 1:length(oldR)
            rNode = oldR(t); %get retracting node
            pNode = cel.skel.p(rNode); %get parent
            isStable = cel.skel.stable(rNode);

            if ~isStable %if retracting node is not stabilized

                %%Remove junction
                jID = cel.skel.junc(rNode);
                if jID
                    juncs.r2t(jID).exists = 0;
                    fields.junc(juncs.r2t(jID).vInd) = 0;
                    if juncs.r2t(jID).syn; %% remove synapse
                        syn.r2t.exists(syn.r2t.juncID == jID) = 0;
                    end
                end

                %%Remove rNode from skeleton
                newR = cat(2,newR,pNode);  %replace retracting node with parent node
                cel.skel.exists(rNode) = 0;
                cel.skel.children(pNode) = cel.skel.children(pNode) - 1;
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



    %%Transmit
    fire = oi.act.rgc(syn.r2t.pre);
    release = fire .* syn.r2t.weight;
    syn.r2t.conR = syn.r2t.conR * 0;
    syn.r2t.conR(syn.r2t.cInd) = release;
    syn.r2t.driveT = sum(syn.r2t.conR,1);
    oi.act.tcr = syn.r2t.driveT > ex.tcr.fireThresh;


    %%Calculate success
    postActive = oi.act.tcr(syn.r2t.post)';
    miss = fire & ~postActive;
    hit = fire & postActive;
    syn.r2t.success = (syn.r2t.success * ex.rgc.synSuccessFade) + hit - miss;
    syn.r2t.weight(fire>0) = syn.r2t.weight(fire>0) * (1 - ex.rgc.synFireLoss); %loose weight every time you fire
    syn.r2t.weight(syn.r2t.weight<0) = 0;

    %%Make con graphs
    [syn] = makeCon(ex,oi,syn);
  
    if ~mod(r,ex.display.plotFrequency)
        %%Display model
        showFields(ex, oi, fields,syn);
        %plotCel(ex,fields,cel);
        plotMapping(ex,oi,rgcs,tcrs,syn);
        plotSynStrength(ex,oi,syn.r2t);
        showCon(ex,oi,syn);
        title(oi.display.dataBar1,sprintf('strength of %d synapses',length(syn.r2t.weight)))
        title(oi.display.axLGN,sprintf('dLGN (width x length) rep %d',r))
        title(oi.display.axLGN2,sprintf('dLGN (width x depth) rep %d',r))
        title(oi.display.axLGN2,sprintf('dLGN (width x depth) rep %d',r))
        drawnow
    end
        
end

%%

end

function [cel] = cleanExistance(cel)
keep = cel.skel.exists>0;
lookup = [1:length(cel.skel.exists)];
lookup(keep) = 1:sum(keep);
lookup = cat(2,0,lookup);
cel.skel.p(:) = lookup(cel.skel.p+1);
cel.skel.gro(:) = lookup(cel.skel.gro+1);
cel.skel.ret(:) = lookup(cel.skel.ret+1);
cel.skel.edge(:) = lookup(cel.skel.edge+1);


cel.skel.pos = cel.skel.pos(keep,:);
cel.skel.steps = cel.skel.steps(keep,1);
cel.skel.p = cel.skel.p(keep);
cel.skel.stable = cel.skel.stable(keep,1);
cel.skel.exists = cel.skel.exists(keep,1);
cel.skel.junc = cel.skel.junc(keep,1);
cel.skel.children = cel.skel.children(keep,1);


end

function [cel fixes] = checkCel(cel)

liveParents = cel.skel.p(cel.skel.exists>0);
uP = unique(liveParents);
uP = setdiff(uP,0);
if uP>1
    cP = hist(liveParents,uP);
else
    cP = length(liveParents);
end
trackedChildren = cel.skel.children(uP);
cDif = cP(:)-trackedChildren(:);
cel.skel.children(uP)=cP;
fixes.cDif = sum(cDif);

end

function rgcs = makeRGC(ex)

%% Make RGC cell bodies
if strcmp(ex.rgc.cb.distribution,'even')
    num = ex.rgc.num;
    [y x d] = dispersePoints(ex.retina.radius,1,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.retina.radius;
    for i = 1:num
        cel.id = i;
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
    cel.skel.stable = [1;1];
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
        cel.id = i;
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
if ~exist('buf','var');
    buf = 10;
end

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


shiftD = [-1 0 0; 1 0 0; 0 -1 0; 0 1 0; 0 0 -1; 0 0 1];



for r = 1:50

    vol = vol*0;

    %%Mark current location in volume
    inds = sub2ind(size(vol),round(y),round(x),round(d));
    uInds = unique(inds);
    if length(uInds)>1
        indC = hist(inds,uInds);
    else
        indC = 1;
    end
    vol(uInds) = indC;

    %%Filter volume with 3D gaussian
    gVol1 = imgaussfilt3(vol,rad/30);
    gVol2 = imgaussfilt3(vol,rad/100);
    gVol = gVol1+gVol2*3;

    %%get six nearby values
    vY = y + shiftD(:,1)';
    vX = x + shiftD(:,2)';
    vD = d + shiftD(:,3)';
    vInd = sub2ind(size(vol),vY,vX,vD);
    vG = gVol(vInd);
    vG = vG-rand(size(vG))/100000;
    G = gVol(inds);
    minVG = min(vG,[],2);
    isMin = vG==repmat(minVG,[1 6]);




    %%identify points in highest density
    gVal = gVol(inds);
    [v idx] = sort(gVal,'descend');
    topCrowd = idx(1:moveEach);

    %%Get gradients
    % [Gx,Gy,Gz] = imgradientxyz(gVol+walls,'central');
    % 
    % a = [ 0 0 0; 0 1 0; 0 0 0];
    % [bx by bz] = imgradientxyz(a);
    % vX = Gx(inds);
    % vY = Gy(inds);
    % vZ = Gz(inds);
    % vXb = vX./abs(vX);
    % vYb = vY./abs(vY);
    % vZb = vZ./abs(vZ);
    % vXb(isnan(vXb)) = 0;
    % vYb(isnan(vYb)) = 0;
    % vZb(isnan(vZb)) = 0;
    % 
    % newX = round(x - vXb .* rand(num,1) * 3);
    % newY = round(y - vYb .* rand(num,1) * 3);
    % newZ = round(d - vZb .* rand(num,1) * 3);

    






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

fig = oi.display.fig;
ax = oi.display.axLGN;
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



function [] = plotCel(ex,fields, cel)


%%Plot XY
ax = oi.display.axLGN;
pos = cel.skel.pos(:,1:2);
pos = pos + fields.rShift;
alive = cel.skel.exists>0;
c0 = cel.skel.children==0;
c1 = cel.skel.children == 1;
c2 = cel.skel.children > 1;
scatter(ax,pos(alive & c0,2),pos(alive & c0,1),'.','markeredgecolor',[0 0 1]);
scatter(ax,pos(alive & c1,2),pos(alive & c1,1),'.','markeredgecolor',[1 0 0]);
scatter(ax,pos(alive & c2,2),pos(alive & c2,1),'.','markeredgecolor',[0 1 0]);
scatter(ax,pos(alive & (cel.skel.junc>0),2),pos(alive & (cel.skel.junc>0),1),10,'o','markeredgecolor',[1 1 0]);

%%Plot XD
ax = oi.display.axLGN2;
pos = cel.skel.pos(:,[3 2]);
pos(:,2) = pos(:,2) + fields.rShift;
pos(:,1) = pos(:,1) + fields.dShift;
alive = cel.skel.exists>0;
c0 = cel.skel.children==0;
c1 = cel.skel.children == 1;
c2 = cel.skel.children > 1;
scatter(ax,pos(alive & c0,2),pos(alive & c0,1),'.','markeredgecolor',[0 0 1]);
scatter(ax,pos(alive & c1,2),pos(alive & c1,1),'.','markeredgecolor',[1 0 0]);
scatter(ax,pos(alive & c2,2),pos(alive & c2,1),'.','markeredgecolor',[0 1 0]);
scatter(ax,pos(alive & (cel.skel.junc>0),2),pos(alive & (cel.skel.junc>0),1),10,'o','markeredgecolor',[1 1 0]);


end


function [tcrs] = growTCR(ex,oi,fields,tcrs,rgcs)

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

    cel = groCel(cel,oldT);

    while  size(cel.skel.pos,1) < ex.tcr.targetSize %% grow more if less than target

    %% Grow tips

    %%--Make new tips near root if no tips are available
    if ~isempty(cel.skel.gro)
        newT = cel.skel.gro;
    else 
        newT = ceil(rand * size(cel.skel.pos,1)/10);
        cel.skel.gro = newT;
        cel.skel.vecs = normVec(rand(1,3),step);
    end
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.tcr.growSteps

        if ~isempty(newT)
            L = length(cel.skel.p);
            oldT = newT;
            newT = [L+1:L+length(oldT)];
            %cel.skel.vecs = cel.skel.vecs + randn(size(cel.skel.vecs)) * .1;

            cel.skel.vecs = normVec(cel.skel.vecs + randn(size(cel.skel.vecs)) ...
                * ex.tcr.growDeviation,ex.tcr.step);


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
            cel = groCel(cel,oldT);

            %%Stop growing
            dists = sqrt(sum(cel.skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (cel.skel.pos(newT,3)<0) | (cel.skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = cel.skel.steps(newT) > ex.tcr.maxSteps ;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            cel.skel.vecs = cel.skel.vecs(~hitWall,:);

            if size(cel.skel.pos,1) > ex.tcr.targetSize
                break
            end

        end
    end
    cel.skel.gro = [];
 
end
    tcrs{i} = cel;

    fields = refreshFields(ex,fields,tcrs,rgcs);
    showFields(ex, oi, fields);
    drawnow


end

end

function [cel freshT] = groCel(cel,oldT)


L = size(cel.skel.pos,1);
freshT = [L+1:L+length(oldT)];
for t = 1:length(oldT)
    cel.skel.pos(L+t,:) =  cel.skel.pos(oldT(t),:) + cel.skel.vecs(t,:);
    cel.skel.edge =  cat(1,cel.skel.edge,[oldT(t) freshT(t)]);
    cel.skel.p(L+t,1) = oldT(t);
    cel.skel.children(oldT(t)) = cel.skel.children(oldT(t)) +1;
    cel.skel.steps(L+t,1) = 1;
    cel.skel.stable(L+t,1) = 0;
    cel.skel.children(L+t,1) = 0;
    cel.skel.exists(L+t,1) = 1;
    cel.skel.junc(L+t,1) = 0;

end
end

function [vecs] = normVec(vecs,step);
%%Change vector lengths to step
dists = sqrt(sum(vecs.^2,2));
vecs = vecs./[dists dists dists] * step;
end


function [rgcs] = growRGC(ex,oi,fields,tcrs,rgcs)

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
            cel = groCel(cel,oldT);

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
    fields = refreshFields(ex,fields,tcrs,rgcs);
    showFields(ex, oi, fields);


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
fields.walls = walls;
fields.buf = buf;
fields.rShift = rShift;
fields.dShift = buf + 1;

fields.rgc = vol;
fields.tcr = vol;
fields.junc = vol;

%%Make retina

rad = ex.retina.radius;
ret = zeros(rad* 2 + buf * 2 + 1);
[y x ] = find(ret==0);
dists = sqrt((y-rad -buf-1).^2 + (x-rad-buf-1).^2);
ret(dists<=rad) = 1;
fields.ret.cells = ret;
fields.ret.active = ret * 0;
fields.ret.history = ret*0+ex.ret.refractory;
fields.ret.volt = rand(size(ret)) * ex.ret.threshold;
fields.ret.rgcInd = [];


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


if exist('juncs.r2t','var')
    fields.junc = fields.vol;
    jPos = cat(3,juncs.r2t(:).pos);
    jPos = round(jPos);
    jPos(:,1:2) = jPos(:,1:2) + fields.rShift;
    jPos(:,3) = jPos(:,3) + fields.dShift;

    jInd = sub2ind(fields.size, jPos(:,1),jPos(:,2),jPos(:,3));
    fields.junc(jInd) = 1:length(jInd);
end



end

function showFields(ex, oi, fields,syn)

contrast = ex.display.contrast;


vSyn = fields.junc *0;
if exist('syn','var')
    vSyn(syn.r2t.vInd) = syn.r2t.weight*205 + (syn.r2t.weight * 0 + 50);
end

%% show XY
sumTCR = sum(fields.tcr > 0,3);
sumRGC = sum(fields.rgc > 0,3);
sumJunc = sum(fields.junc>0,3);
tweakSyn = sum(vSyn,3);
tweakRGC = tweakSum(sumRGC,ex);
tweakTCR = tweakSum(sumTCR,ex);
sumCol = cat(3,tweakSyn, tweakRGC, tweakTCR);

%%Show junctions
tweakJunc = sumJunc * 200;
colJunc = cat(3,tweakSyn, tweakJunc- tweakSyn, tweakJunc);
sumCol = sumCol + colJunc;


%%Show activity
actRGC = find(oi.act.rgc>0);
volRGCaxAct = fields.rgc * 0;
for i = 1 : length(actRGC)
    volRGCaxAct(fields.rgc==actRGC(i)) = 1;
end
sumRGCaxAct = sum(volRGCaxAct,3);
tweakRGC = tweakSum(sumRGCaxAct,ex);

actTCR = find(oi.act.tcr>0);
volTcrAct = fields.tcr * 0;
for i = 1 : length(actTCR)
    volTcrAct(fields.tcr==actTCR(i)) = 1;
end
sumTcrAct = sum(volTcrAct,3);
tweakTCR = tweakSum(sumTcrAct,ex);

colRGCaxAct = cat(3,tweakRGC + tweakTCR, tweakRGC * 0, tweakRGC * 0);
sumCol = sumCol+colRGCaxAct;


%%Display
cla(oi.display.axLGN)
xlim([1 fields.size(2)])
ylim([1 fields.size(1)])
image(oi.display.axLGN,uint8(sumCol));

%%Show XD
sumTCR = squeeze(sum(fields.tcr > 0,1))';
sumRGC = squeeze(sum(fields.rgc > 0,1))';
sumJunc = squeeze(sum(fields.junc>0,1))';
tweakSyn = squeeze(sum(vSyn,1))';
tweakRGC = tweakSum(sumRGC,ex);
tweakTCR = tweakSum(sumTCR,ex);
sumCol = cat(3,tweakSyn, tweakRGC, tweakTCR);

%%Show juncs
tweakJunc = sumJunc * 200;
colJunc = cat(3,tweakJunc * 0, tweakJunc - tweakSyn, tweakJunc);
sumCol = sumCol + colJunc;


%%Show activity
actRGC = find(oi.act.rgc>0);
volRGCaxAct = fields.rgc * 0;
for i = 1 : length(actRGC)
    volRGCaxAct(fields.rgc==actRGC(i)) = 1;
end
sumRGCaxAct = squeeze(sum(volRGCaxAct,1))';
tweakRGC = tweakSum(sumRGCaxAct,ex);

actTCR = find(oi.act.tcr>0);
volTcrAct = fields.tcr * 0;
for i = 1 : length(actTCR)
    volTcrAct(fields.tcr==actTCR(i)) = 1;
end
sumTcrAct = squeeze(sum(volTcrAct,1))';
tweakTCR = tweakSum(sumTcrAct,ex);

colRGCaxAct = cat(3,tweakRGC + tweakTCR, tweakRGC * 0, tweakRGC * 0);
sumCol = sumCol+colRGCaxAct;

%%Display
cla(oi.display.axLGN2)
xlim([1 fields.size(2)])
ylim([1 fields.size(3)])
image(oi.display.axLGN2,uint8(sumCol));


end

function   [fields rgcs oi] = retWave(ex,oi,fields,rgcs);

aKern = fspecial('disk',ex.ret.spread);

%%Add history
fields.ret.history = fields.ret.history + rand * 2;
waiting = fields.ret.history<ex.ret.refractory;
fields.ret.volt(waiting) = 0;

%add voltage
fields.ret.volt = fields.ret.volt + randn(size(fields.ret.volt)).^3;
fields.ret.volt(fields.ret.volt<0) = 0;

%%Spread activity
fAct = imfilter(fields.ret.active,aKern);
fAct = rand(size(fAct)) .* fAct;
fields.ret.volt = fields.ret.volt + fAct  * ex.ret.spreadMag;

fields.ret.volt(~fields.ret.cells) = 0;

%determine new active
activate = (fields.ret.volt> ex.ret.threshold) & (~waiting);
fields.ret.active(activate) = 1;
fields.ret.volt(activate) = 0;
fields.ret.history(activate) = 0;

%%Deactivate
fields.ret.active(fields.ret.history>ex.ret.burstLength) = 0;

%
%
% %%Initiate new activity
% rRand = rand(size(rMask)) + ~rMask*1000;
% rAct = rRand < ex.ret.waveInit/ex.ret.numCells;
% rHist = 0;

retCol = cat(3,repmat(~fields.ret.cells * 20,[1 1 3]));
retCol(:,:,1) = fields.ret.active * 300;
retCol(:,:,2) = fields.ret.volt * 600/ex.ret.threshold;
retCol(:,:,3) = fields.ret.volt * 255/ex.ret.threshold;

image(oi.display.axRetina,uint8(retCol))

%%Activate RGCs
oi.act.rgc = fields.ret.active(fields.ret.rgcInd);

end

function [tweakI] = tweakSum(sumI,ex)

tweakI = sumI;
tweakI = tweakI/ex.field.depth;
tweakI = tweakI.^.4;
tweakI = tweakI * 205;
maskI = (tweakI>0)*50;
tweakI = tweakI + maskI;

end

function [syn juncs] = cleanSyn(syn,juncs,ex);

if sum(syn.r2t.exists==0)
    keep = syn.r2t.exists>0;
    cleanJunc = syn.r2t.juncID(~keep);

    numSyn = sum(keep);
    syn.r2t.weight = syn.r2t.weight(keep);
    syn.r2t.pre = syn.r2t.pre(keep);
    syn.r2t.post = syn.r2t.post(keep);
    syn.r2t.juncID = syn.r2t.juncID(keep);
    syn.r2t.exists = syn.r2t.exists(keep);
    syn.r2t.conR = zeros(numSyn,ex.tcr.num);
    syn.r2t.vInd = syn.r2t.vInd(keep);
    syn.r2t.success = syn.r2t.success(keep);
    syn.r2t.age = syn.r2t.age(keep);
    if numSyn
        syn.r2t.cInd = sub2ind([numSyn ex.tcr.num],[1:numSyn]',syn.r2t.post);
    else
        syn.r2t.cInd = [];
    end

    for i = 1:length(cleanJunc)
        juncs.r2t(i).syn = 0;
    end

end


end

function [syn] = makeSyn(ex);

syn.r2t.weight = [];
syn.r2t.pre = [];
syn.r2t.post = [];
syn.r2t.juncID = [];
syn.r2t.conR = [];
syn.r2t.cInd = [];
syn.r2t.exists = [];
syn.r2t.vInd = [];
syn.r2t.success = [];
syn.r2t.age = [];

end

function [juncs cel fields] = formJunc(ex, juncs,cel,cNode,other,fields);
cPos = cel.skel.pos(cNode,:);
oPos = other.skel.pos;
dists = sqrt((oPos(:,1)-cPos(1)).^2 + (oPos(:,2)-cPos(2)).^2 + (oPos(:,3)-cPos(3)).^2);
minDist = min(dists);
if minDist <= ex.junc.maxDist
    oNode = find(dists==minDist,1);
    if other.skel.junc(oNode)==0
        cT1 = 1; cT2 = 2;
        sID = length(juncs.r2t)+1;
        oPos2 = oPos(oNode,:);
        cel.skel.junc(cNode) = sID;
        cel.skel.stable(cNode) = 1;
        other.skel.junc(oNode) = sID;
        juncs.r2t(sID).cellType1 = cT1;
        juncs.r2t(sID).cellType2 = cT2;
        juncs.r2t(sID).cell1 = cel.id;
        juncs.r2t(sID).cell2 = other.id;
        juncs.r2t(sID).node1 = cNode;
        juncs.r2t(sID).node2 = oNode;
        juncs.r2t(sID).pos = (cPos + oPos2)/2;
        juncs.r2t(sID).weight = 0;
        juncs.r2tStrength(sID) = ex.junc.r2t.startStrength;
        juncs.r2t(sID).syn = 0;
        juncs.r2t(sID).exists = 1;

        jPos = round(juncs.r2t(sID).pos);
        jPos(1:2) = jPos(1:2) + fields.rShift;
        jPos(3) = jPos(3) + fields.dShift;
        vInd = sub2ind(fields.size,jPos(1),jPos(2),jPos(3));
        juncs.r2t(sID).vInd = vInd;
        fields.junc(vInd) = sID;

    end
end

end

function [syn] = makeCon(ex,oi,syn)

numSyn = length(syn.r2t.weight);
if numSyn
    %Make syn to post
    sCon = zeros(numSyn,ex.tcr.num);
    sConInd = sub2ind(size(sCon),[1:numSyn]',syn.r2t.post);
    sCon(sConInd) = syn.r2t.weight;

    %Make pre to post
    con = zeros(ex.rgc.num,ex.tcr.num);
    for r = 1:ex.rgc.num
        sIDs = syn.r2t.pre==r;
        con(r,:) = sum(sCon(sIDs,:),1);
    end

    syn.r2t.sCon = con;
    syn.r2t.con = con;

else
    syn.r2t.sCon = [];
    syn.r2t.con = [];
end
end


function plotMapping(ex,oi,rgcs,tcrs,syn);

ax = oi.display.axMapping;
cla(ax)

numSyn = length(syn.r2t.weight);
if numSyn


    con = syn.r2t.con;

    %%Organize pre and synapse information
    preX = zeros(length(rgcs),1);
    preY = zeros(length(rgcs),1);
    for r = 1:length(rgcs)
        preX(r,1) = rgcs{r}.cb.x;
        preY(r,1) = rgcs{r}.cb.y;
    end

    %%Organize post information
    postX = zeros(length(tcrs),1);
    postY = zeros(length(tcrs),1);
    for t = 1:length(tcrs)
        postX(t,1) = tcrs{t}.cb.x;
        postY(t,1) = tcrs{t}.cb.y;
        isPre{t} = find(con(:,t)>0);
        preWeight{t} = con(isPre{t},t);
    end

    preY = preY/ex.retina.radius * 100;
    preX = preX/ex.retina.radius * 100;
    postY = postY/ex.field.radius * 100;
    postX = postX/ex.field.radius * 100;

    %%Display
    for t = 1:length(tcrs)
        if ~isempty(isPre{t})
            fromX = preX(isPre{t},1);
            fromY = preY(isPre{t},1);
            toX = repmat(postX(t),[length(fromX) 1]);
            toY = repmat(postY(t),[length(fromY) 1]);
            lw = sqrt(preWeight{t}) + .1;
            for r = 1 :length(lw)
                plot(ax,[fromX(r) toX(r)], [fromY(r) toY(r)],'linewidth',lw(r),'color',[0 0 0])
            end
        end
    end
    scatter(ax,preX,preY,20,'markerfacecolor',[0 .8 0])
    scatter(ax,postX,postY,20,'markerfacecolor',[0 0 1])
    xlim(ax,[-100 100]);
    ylim(ax,[-100 100]);
    title(ax,'RGC to TCR mapping')

end


end

function showCon(ex,oi,syn)

ax = oi.display.dataBar2;

con = syn.r2t.con;
maxCon = max(con(:));
if maxCon>0
    showCon = con * 200/maxCon + (con>0) * 50;
    focus = sum(sum(con.^2))/sum(con(:))^2;
else
    showCon = con;
    focus = 0;
end

image(ax,con);

title(ax,sprintf('maxCon = %0.2f. Focus = %0.2f',maxCon,focus));


end


function [errReport] = checkForErrors(ex,rgcs,tcrs,fields,juncs,syn)

for s = 1:length(syn.r2t.weight)


    synPre = syn.r2t.pre(s);
    jID = syn.r2t.juncID(s);
    juncPre = juncs.r2t(jID).cell1;
    preNode = juncs.r2t(jID).node1;
    if synPre ~= juncPre
        'mismatch'
    end
    cel = rgcs{synPre};
    nIsJunc = cel.skel.junc(preNode);
    nIsStable = cel.skel.stable(preNode);
    nExists = cel.skel.exists(preNode);

    if ~nExists | ~nIsStable | ~nIsJunc
        disp(sprintf('doesnt exist %d, stable %d, is junction %d',~nExists,nIsStable,nIsJunc))
    end


end



end

function     [juncs syn] = cleanJuncs(juncs,syn);

j = juncs.r2t;

if ~isempty(j)
    %%Clean r2t
    e = cat(1,j.exists);
    lost = find(~e);
    j = j(e>0);
    juncs.r2t = j;

    %%Clean synapses
    s = syn.r2t;
    removeSyn = intersect(s.juncID,lost);
    s.exist(removeSyn) = 0;
    syn.r2t = s;
end

end


function       plotSynStrength(ex,oi,s);

ax = oi.display.dataBar1;
hRange = [0:.01:1];
synHist = hist(s.weight(s.exists>0),hRange);
synHist = synHist/sum(synHist(:));
bar(ax,hRange,synHist);
ylim(ax,[0 .3])

end




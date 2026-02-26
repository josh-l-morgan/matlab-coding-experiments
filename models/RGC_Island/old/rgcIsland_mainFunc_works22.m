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

%%Development notes
%-fix synapse elimination
%-optimize for speed
%-resource vs weight?
%-TCR spines, prefered contact, dynamic remodeling
%-Clean up arbors

%% Define global variables

global ex oi fields syn juncs tcrs rgcs dat

%% Define experiment (ex) variables

%%Display
ex.display.showFieldFrequency = 25; %1 for fun, 50 for progress
ex.display.contrast = 100;
ex.display.plotCell = 1;
ex.display.plotFrequency = 100; % 50 display every X itterations
ex.display.reportFrequency = 25;
ex.data.collectFrequency = 10;

%%Core experimental parameters
ex.tcr.num = 10; %300
ex.rgc.num = 3;
ex.field.depth = 50; % 1:3 is proportional
ex.field.radius = 120; % 120 standard


%%Synaptic remodelling
%%--Synapse Formation
ex.junc.r2t.convertToSyn = 0.1; %Frequency RGC tries to turn junction into synapse
ex.syn.r2t.driftRate = .01; % randn * driftRate
ex.syn.r2t.growthRate = .1; % Max added weight per itteration
ex.syn.r2t.startingResources = .1; % resource level synapse starts with
ex.syn.r2t.resourceCap = 2; % Maximum amount of resources allowed at synapse
%%--Synapse elimination
ex.r2t.minAgeEliminate = 5; %20 minumum number of itterations to pass before synapse can be eliminated
ex.r2t.maxWeightElimiate = .1; % 0.1, Strength below which synapse can be eliminated
ex.r2t.maxResourceEliminate = .1; %0.1, Resource level below which synapse can be eliminated
ex.r2t.probToEliminate = .5; % Given other criteria are met, what is the probability of eilimation each itteration
%%--RGC distribution of resources to synapses based on their success rate
ex.rgc.synResourcePerItt = .3; % How much resources are available to distribute to all synapses each itteration
ex.rgc.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.rgc.weightRank = 0.9; % fraction of resource distribution determined by success rank
ex.rgc.synSuccessFade = 0.9; % each itteration, previous successes fade

%%Morphology
%%---TCRs
ex.tcr.cb.distribution = 'even';
ex.tcr.numPrimaries = 5;
ex.tcr.step = .5;
ex.tcr.growSteps = 20; % initiate intrisic size
ex.tcr.branchFrequency = 0.1; %0.1
ex.tcr.maxSteps = 50; % 50 Distance from roots
ex.tcr.branchDeviation = .05; % 0 = no deviation -  1 = random vector
ex.tcr.growDeviation = 0.05; % .02 = slow curve
ex.tcr.targetSize = 300; % target number of nodes (~1000)
%%---RGCs
ex.rgc.cb.distribution = 'even';
ex.rgc.numTypes = 1;
ex.rgc.step = .5;
ex.rgc.growSteps = 40; % initiate intrisic size
ex.rgc.branchFrequency = 0.2; % 0.2 Growing tip splits
ex.rgc.sproutFrequency = 0.1; %Extension from branch
ex.rgc.maxSteps = 300; %maximum steps from root
ex.rgc.branchDeviation = .2; % 0 = no deviation -  1 = random vector
ex.rgc.growDeviation = .1; % .1 = slow curve
ex.rgc.targetSize = 2000; % target number of nodes (~1000)
ex.rgc.probRetract = 1; % probability that a tip will start retracting if not growing or otherwise stabilized

%%Synaptic Transmission
ex.tcr.fireThreshStart = 1; %threshold at wich to fire (1 = max synapse drive)
ex.tcr.threshAdjust = .1;
ex.tcr.actTarget = .2; %Target fraction of time to be active
ex.tcr.memAct = 0.9; % amount of previous activity to remember.



%%Retina activity
waveType = 2; %1 = custom; 2 = seems good, 3 = skinny, dense, pretty
waveProps = [50 100 30 20 100; 50 20 10 8 50; 100 20 10 5 100];
ex.ret.threshold = waveProps(waveType,1); %20
ex.ret.refractory = waveProps(waveType,2); %20
ex.ret.burstLength = waveProps(waveType,3); %5
ex.ret.spread = waveProps(waveType,4);
ex.ret.spreadMag = waveProps(waveType,5);

%%Juncs
ex.junc.maxDist = 2;  %2 maximum distance that overlapping cells can form a synapse
ex.junc.r2t.startStrength = 1;
ex.junc.r2t.strengthDrift = .01; % strength = randn * strength drift every itteration

%%Tissue Size
ex.field.buf = 10;
ex.retina.radius = 100;

%%Other
ex.reps = 100000;


%% Start defining other information

%%Track activity
oi.rgc.act = zeros(ex.rgc.num,1);
oi.tcr.act = zeros(ex.tcr.num,1);
oi.tcr.pol = randn(ex.tcr.num,1);
oi.tcr.thresh = ones(ex.tcr.num,1) * ex.tcr.fireThreshStart;
oi.tcr.actHist  = ones(ex.tcr.num,1) * ex.tcr.actTarget;

%%Track stats
oi.r = 0;
dat.numSyn = zeros(ex.reps,1);
dat.numJunc = zeros(ex.reps,1);
dat.repTime = zeros(ex.reps,1);

mapDatL = ceil(ex.reps/ex.data.collectFrequency);
dat.c = 0; %data collection counter
dat.collectR =  zeros(mapDatL,1);
dat.tcr.meanX = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanY = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanDist = zeros(mapDatL,ex.tcr.num);
dat.tcr.posVar = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanPosVar = zeros(mapDatL,1);

%% Set up figure
try
    oi.display.fig = gcf;
catch err
    oi.display.fig = figure;
end
oi.display.axLGN = subplot(3,4,[6 7 10 11]);
oi.display.axRetina = subplot(3,4,1);
oi.display.axMapping = subplot(3,4,4);
oi.display.axLGN2 = subplot(3,4,9);
oi.display.axSynResources = subplot(6,4,2);
oi.display.axConGraph = subplot(3,4,3);
oi.display.axSynStrength = subplot(6,4,6);
oi.display.axNumSyn = subplot(3,4,5);
oi.display.axRetColorSpace = subplot(3,4,8);
oi.display.axLGNColorSpace = subplot(3,4,12);
oi.display.axPosVar = subplot(3,4,5);

set(oi.display.axLGN,'nextplot','add')
set(oi.display.axLGN2,'nextplot','add')
set(oi.display.axMapping,'nextplot','add')
set(oi.display.axRetina,'nextplot','add')
set(oi.display.axNumSyn,'nextplot','add')

oi.display.jetMap = jet(255);
oi.display.jetMap(1,:) = [0 0 0];

title(oi.display.axRetColorSpace,'retinal color space map');
title(oi.display.axLGNColorSpace,'TCR average sampling of colorspace');

%%experimental pre calculations

%% Make tissue

%%make field
disp('making field')
makeField;

%%Make cells
disp('making rgcs')
makeRGC;

disp('making tcrs')
makeTCR;

disp('making synapses')
makeSyn;
makeJuncs;

refreshFields;
showFields;

disp('growing initial TCR arbors')
growTCR;

disp('growing RGCs')
growRGC;

disp('refreshing fields')
refreshFields;
showFields;

%% run model

showFields;

%%Asigning Retina position ID to rgcs
rgcCB = zeros(length(rgcs),2);
for i = 1:length(rgcs)
    rgcCB(i,2) = rgcs(i).cb.x;
    rgcCB(i,1) = rgcs(i).cb.y;
end
rgcCB = rgcCB + fields.ret.rShift;
fields.ret.rgcInd = sub2ind(size(fields.ret.cells),rgcCB(:,1),rgcCB(:,2));
fields.ret.rgcCB = rgcCB;


%%Restart growth of RGC tips
reviveTips;

for r = 1:ex.reps
    oi.r = r;
    dat.repTime(r) = datenum(clock);

    %%Eliminate synapse
    syn.r2t.age = syn.r2t.age + 1;
    oldEnough = syn.r2t.age >= ex.r2t.minAgeEliminate;
    tooWeak = syn.r2t.weight <= ex.r2t.maxWeightElimiate;
    tooHungry = syn.r2t.resources <= ex.r2t.maxResourceEliminate;
    badLuck = rand(length(syn.r2t.exists),1) < ex.r2t.probToEliminate;
    removeSyn = find(oldEnough & tooWeak & tooHungry & badLuck);
    syn.r2t.exists(removeSyn) = 0;
    %[syn juncs] = cleanSyn(syn,juncs,ex);

    %%Wave retina
    retWave;

    %%Drift synapse weight
    syn.r2t.weight = syn.r2t.weight + randn(length(syn.r2t.exists),1) * ex.syn.r2t.driftRate;
    syn.r2t.weight(syn.r2t.weight>1) = 1;
    syn.r2t.weight(syn.r2t.weight<0) = 0;

    %%Drift junction strength
    juncs.r2t.strength = juncs.r2t.strength - ex.junc.r2t.strengthDrift;
    juncs.r2t.strength(juncs.r2t.strength<0) = 0;
    synJuncIDs = syn.r2t.juncID(syn.r2t.exists);
    juncs.r2t.strength(synJuncIDs) = 1;


    %%Grow synapses
    canGrow = 1-syn.r2t.weight; % how much distance to cap
    canGrow = min(canGrow,syn.r2t.resources); % limited by available resources
    canGrow = min(canGrow,ex.syn.r2t.growthRate); % limited by max growth rate
    syn.r2t.weight = syn.r2t.weight + canGrow; % Add growth to synapse
    syn.r2t.resources = syn.r2t.resources - canGrow; % subtract growth from resources

    %%Slow global fixes
    if mod(r,100) == 0
        refreshFields;
    end

    %%Run each RGC growth, junction formation, resource distribution
    for i = 1 : length(rgcs)
       runRGC(i);
    end



    %%Transmit
    if ~isempty(syn.r2t.pre)
        makeCon;
        fire = oi.rgc.act(syn.r2t.pre);
        availableRelease = min(syn.r2t.weight, syn.r2t.resources / ex.rgc.synFireLoss); % compare how much it would like to fire to available resources
        release = fire .* availableRelease;
        syn.r2t.conR = syn.r2t.conR * 0;
        syn.r2t.conR(syn.r2t.cInd(syn.r2t.exists)) = release(syn.r2t.exists);
        syn.r2t.driveT = sum(syn.r2t.conR,1);
        oi.tcr.pol = oi.tcr.pol + syn.r2t.driveT';
        oi.tcr.act = oi.tcr.pol > oi.tcr.thresh;
        oi.tcr.pol(oi.tcr.act,1) = randn(sum(oi.tcr.act),1);
    else
        fire = [];
    end


    %%Adjust Thresholds
    oi.tcr.actHist = oi.tcr.actHist * ex.tcr.memAct + (1 - ex.tcr.memAct) * oi.tcr.act;
    adjustThreshold = ex.tcr.threshAdjust - 2 * (oi.tcr.actHist > ex.tcr.actTarget) * ex.tcr.threshAdjust;
    oi.tcr.thresh = oi.tcr.thresh - adjustThreshold;

    %%Calculate success
    postActive = oi.tcr.act(syn.r2t.post);
    miss = fire & ~postActive;
    hit = fire & postActive;
    syn.r2t.success = (syn.r2t.success * ex.rgc.synSuccessFade) + hit - miss;
    syn.r2t.resources(fire>0) = syn.r2t.resources(fire>0) - syn.r2t.weight(fire>0) * ex.rgc.synFireLoss; %subtract fraction of weight from resources when synapse fires

    %%Make con graphs
    makeCon;

    %%Collect data
    dat.numSyn(r) = sum(syn.r2t.exists);
    dat.numJunc(r) = sum(juncs.r2t.exists);
    if ~mod(r,ex.data.collectFrequency)
        dat.c = dat.c+1;
        dat.collectR(dat.c) = r;
        measureMapping
    end


    %%Display
   
    %-Show report
    if ~mod(r,ex.display.reportFrequency )
        if r>20
            times = dat.repTime(r-19:r)-dat.repTime(r-20:r-1);
            perMinute = 1/(mean(times)*24*60);
            disp(sprintf('running %0.0f itterations per minute',perMinute))
        end
        checkForErrors
    end

    %-Show fields
    if ~mod(r,ex.display.showFieldFrequency)
        showFields
        showWave
        title(oi.display.axRetina,sprintf('retinal activity. time = %d',r));
        title(oi.display.axLGN,sprintf('dLGN (width x length) rep %d',r))
        title(oi.display.axLGN2,sprintf('dLGN (width x depth) rep %d',r))
        if ex.display.plotCell
            plotCel(rgcs(1).skel);
        end
        drawnow
    end

    %-Plot data
    if ~mod(r,ex.display.plotFrequency)

        plotMapping
        plotSynStrength(syn.r2t);
        showCon
        title(oi.display.axSynResources,sprintf('strength of %0.1f synapses (per rgc)',sum(syn.r2t.exists)/ex.rgc.num))
        title(oi.display.axSynStrength,sprintf('resources at synapses'))

        % cla(oi.display.axNumSyn)
        % plot(oi.display.axNumSyn,[1:r],dat.numSyn(1:r),'r');
        % plot(oi.display.axNumSyn,[1:r],dat.numJunc(1:r),'b');

        drawnow
    end

end

%%

end


function runRGC(i)

global ex oi fields rgcs tcrs syn juncs


bD = ex.rgc.branchDeviation;
step = ex.rgc.step;

%%Stabalize nodes
rgcs(i).skel.stable = (rgcs(i).skel.children>1) | rgcs(i).skel.locked;
jNodes = find(rgcs(i).skel.junc>0); %% Stabalize strong junctions
if ~isempty(jNodes) %if skeleton has junctions, stabalize those nodes
    jIDs = rgcs(i).skel.junc(jNodes);
    juncStrength = juncs.r2t.strength(jIDs);
    juncStrength(juncStrength<0) = 0;
    rgcs(i).skel.stable(jNodes) = rgcs(i).skel.stable(jNodes) + juncStrength;
end


%%Distribute resources to synapses
synIDs = find((syn.r2t.pre == rgcs(i).skel.id) & (syn.r2t.exists)); % Find synapses of RGC
success = syn.r2t.success(synIDs,:); % Pull success rate
[sortSuc idxSuc] = sort(success,'ascend'); % Rank synapses by success rate
scaleSuc = idxSuc/length(idxSuc); %ranks become zero to one
scaleSuc = (ones(size(scaleSuc)) * (1 - ex.rgc.weightRank)) + ...
    (scaleSuc * ex.rgc.weightRank); % Mix success rate with even distribution according to how much rank should be weighted
scaleSuc = scaleSuc/sum(scaleSuc);% ranks sum to 1
addResource = scaleSuc * ex.rgc.synResourcePerItt; % Distribute available resources
syn.r2t.resources(synIDs) = syn.r2t.resources(synIDs) + addResource; % Distribute available resources

%%Get growth info
oldT = rgcs(i).skel.gro;
stillExists = rgcs(i).skel.exists(oldT)>0;%filter out dead nodes
oldT = oldT(stillExists);
vecs = rgcs(i).skel.vecs(stillExists,:);
rgcs(i).skel.vecs = normVec(vecs + randn(size(vecs)) ...
    * ex.rgc.growDeviation,ex.rgc.step);

%%Extension of new sprout from branch
if rand < ex.rgc.sproutFrequency
    options = find(rgcs(i).skel.exists); %Find all nodes that exist
    pick = options(ceil(rand * (length(options)-1))+1);
    oldNumTips = length(oldT);
    oldT(oldNumTips+1) = pick;
    pos2 = rgcs(i).skel.pos(pick,:);
    if pick>1
        pos1 = rgcs(i).skel.pos(rgcs(i).skel.p(pick),:);
    else
        pos1 = pos2;
    end
    vec = pos2-pos1;
    changeVec = normVec(randn(1,3),ex.rgc.step) * bD + vec * (1-bD);
    rgcs(i).skel.vecs(oldNumTips+1,:) = normVec(vec - changeVec,ex.rgc.step);
    rgcs(i).skel.stable(pick) = 1; %% stabilize branch point
end

%%If growing tips
if ~isempty(oldT) %for each old tip, create a new tip that is part of skeleton

    %%Branch
    if rand < ex.rgc.branchFrequency
        pick = ceil(rand* length(oldT));
        oldNumTips = length(oldT);
        oldT(oldNumTips+1) = oldT(pick);
        changeVec = normVec(randn(1,3),ex.rgc.step) * bD + rgcs(i).skel.vecs(pick,:) * (1-bD);
        rgcs(i).skel.vecs(pick,:) =  normVec(changeVec,step);
        rgcs(i).skel.vecs(oldNumTips+1,:) = normVec(rgcs(i).skel.vecs(pick,:) - changeVec,ex.rgc.step);
        rgcs(i).skel.stable(oldT(pick)) = 1; %% stabilize branch point
    end

    %%Grow
    newT = findSlots(rgcs(i).skel.exists,length(oldT));
    rgcs(i).skel = groCel(rgcs(i).skel,oldT,newT);

    %%Add growth to volume
    for t = 1:length(newT)

        %%Add to field
        nPos = rgcs(i).skel.pos(newT(t),:);
        nPos(1:2) = nPos(1:2) + fields.rShift;
        nPos(3) = nPos(3) + fields.dShift;
        nPos = round(nPos);
        nInd = sub2ind(fields.size,nPos(1),nPos(2),nPos(3));
        fields.rgc(nInd) = rgcs(i).skel.id;

        %%Form junction
        tcrFid = fields.tcr(nInd);
        if tcrFid>0
            cNode = newT(t);
            other = tcrs(tcrFid);
            [jID] = addJunc(rgcs(i).skel,cNode,other);
            rgcs(i).skel.junc(cNode) = jID;
            rgcs(i).skel.stable(cNode) = 1;
        end

    end


    %%Stop growing newT

    %%Stop at border
    dists = sqrt(sum(rgcs(i).skel.pos(newT,1:2).^2,2));
    hitSides = dists > ex.field.radius;
    hitWall = (rgcs(i).skel.pos(newT,3)<0) | (rgcs(i).skel.pos(newT,3)> ex.field.depth) | hitSides;

    %%Stop because too many nodes from root node
    tooLong = rgcs(i).skel.steps(newT) > ex.rgc.maxSteps;


    %%Stop because arbor too big
    skelSize = size(rgcs(i).skel.pos,1);
    skelScale = max(0,skelSize / ex.rgc.targetSize - 1); %normalize to 0 = target
    skelScale = min(skelScale * pi/2+pi/2,3/2*pi); %scale to pi/2 to 3/2 *pi
    retThresh = sin(skelScale)/2 + .5;
    tooBig = rand(length(newT),1)>retThresh;

    stopGrowing = hitWall | tooLong | tooBig;
    %disp(sprintf('%d of %d tips stopped growing',sum(stopGrowing),length(stopGrowing)));

    rgcs(i).skel.vecs = rgcs(i).skel.vecs(~stopGrowing,:);
    rgcs(i).skel.gro = newT(~stopGrowing); %Store surviving tips for next round

    %%Convert junc to syn
    if rand < ex.junc.r2t.convertToSyn % frequency RGC decides to turn junction into synapse
        options = find(juncs.r2t.exists & (juncs.r2t.cell1 == rgcs(i).skel.id)); %potential synapses
        if ~isempty(options)
            jID = options(ceil(rand * length(options))); %pick a junction
            addSyn(jID); %add synapse to junction
        end
    end

end % if old tip


%%Retract
%Choose tips for retraction
isTip = (rgcs(i).skel.children == 0) & (rgcs(i).skel.exists); % Find all tips
ret = isTip & ~rgcs(i).skel.stable; % Find tips that are not stable
ret = ret .* (rand(size(ret)) < ex.rgc.probRetract); % allow to vary the probability of retraction if unstable
ret(rgcs(i).skel.gro) = 0; % dont retract tips that growing
rgcs(i).skel.ret = find(ret); % make list of tips to retract

oldR = rgcs(i).skel.ret;
newR = [];
for t = 1:length(oldR)
    rNode = oldR(t); %get retracting node
    pNode = rgcs(i).skel.p(rNode); %get parent
    isStable = rgcs(i).skel.stable(rNode);

    if ~isStable %if retracting node is not stabilized

        %%Remove junction
        jID = rgcs(i).skel.junc(rNode);
        if jID
            juncs.r2t.exists(jID) = 0;
            fields.junc(juncs.r2t.vInd(jID)) = 0;
            syn.r2t.exists(syn.r2t.juncID == jID) = 0;

            

            %[syn juncs] = cleanSyn(syn,juncs,ex);
        end

        %%Remove rNode from skeleton
        newR = cat(2,newR,pNode);  %replace retracting node with parent node
        rgcs(i).skel.exists(rNode) = 0;
        rgcs(i).skel.children(pNode) = rgcs(i).skel.children(pNode) - 1;
     
        %%Remove rNode from rgc volume
        pos = round(rgcs(i).skel.pos(rNode,:));
        pos(1:2) = pos(1:2) + fields.rShift;
        pos(3) = pos(3) + fields.dShift;
        vInd = sub2ind(fields.size,pos(1),pos(2),pos(3));
        if fields.rgc(vInd) == rgcs(i).skel.id
            fields.rgc(vInd) = 0;
        end

    end
end
rgcs(i).skel.ret = newR;

end



function [skel] =  cleanExistance(skel)


keep = skel.exists>0;
lookup = [1:length(skel.exists)];
lookup(keep) = 1:sum(keep);
lookup = cat(2,0,lookup);
skel.p(:) = lookup(skel.p+1);
skel.gro(:) = lookup(skel.gro+1);
skel.ret(:) = lookup(skel.ret+1);


skel.pos = skel.pos(keep,:);
skel.steps = skel.steps(keep,1);
skel.p = skel.p(keep);
skel.stable = skel.stable(keep,1);
skel.exists = skel.exists(keep,1);
skel.junc = skel.junc(keep,1);
skel.children = skel.children(keep,1);
skel.locked = skel.locked(keep,1);


end

function [fixes] = checkCel(skel)


liveParents = skel.p(skel.exists>0);
uP = unique(liveParents);
uP = setdiff(uP,0);
if uP>1
    cP = hist(liveParents,uP);
else
    cP = length(liveParents);
end
trackedChildren = skel.children(uP);
cDif = cP(:)-trackedChildren(:);
skel.children(uP)=cP;
fixes.cDif = sum(cDif);

end

function  makeRGC;

global ex oi fields rgcs

%% Make RGC cell bodies
if strcmp(ex.rgc.cb.distribution,'even')
    num = ex.rgc.num;
    [y x d] = dispersePoints(ex.retina.radius,1,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.retina.radius;
    for i = 1:num
        rgcs(i).id = i;
        rgcs(i).cb.x = x(i);
        rgcs(i).cb.y = y(i);
        rgcs(i).cb.ang = ang(i);
        rgcs(i).cb.eccentricity = ecc(i);
    end
end

%% Get RGC space color
for i = 1:length(rgcs)
    xF = round(rgcs(i).cb.x + fields.ret.rShift);
    yF = round(rgcs(i).cb.y + fields.ret.rShift);
    oi.rgc.colorSpace(i,:) = fields.ret.colorSpace(yF,xF,:);
    oi.rgc.x(i,1) = rgcs(i).cb.x;
    oi.rgc.y(i,1) = rgcs(i).cb.y;
    oi.rgc.xF(i,1) = xF;
    oi.rgc.yF(i,1) = yF;
end

%% Transfer CB to axon starting points
for i = 1:num
    ang = rgcs(i).cb.ang;
    ecc = rgcs(i).cb.eccentricity;
    aX = cos(ang) .* ecc * ex.field.radius;
    aY = sin(ang) .* ecc * ex.field.radius;
    rgcs(i).ax.start.ang = ang;
    rgcs(i).ax.start.eccentricity =  ecc;
    rgcs(i).ax.start.x = aX;
    rgcs(i).ax.start.y = aY;
    rgcs(i).ax.start.d = rand * ex.field.depth;
end

%% Start skeleton
for i = 1:num
    rgcs(i).skel.id = i;
    rgcs(i).skel.pos = [-1 * ex.field.radius rgcs(i).ax.start.x rgcs(i).ax.start.d; rgcs(i).ax.start.y rgcs(i).ax.start.x rgcs(i).ax.start.d];
    rgcs(i).skel.steps = [0; 1];
    rgcs(i).skel.p = [0; 1];
    rgcs(i).skel.gro = 2;
    rgcs(i).skel.vecs = [1 0 0];
    rgcs(i).skel.ret = []; %retracting
    rgcs(i).skel.stable = [1;1];
    rgcs(i).skel.exists = 1;
    rgcs(i).skel.junc = 0;
    rgcs(i).skel.children = [1;0];
    rgcs(i).skel.exists = logical([1;1]);
    rgcs(i).skel.locked = logical([1;1]);
end

end

function makeTCR

global ex oi tcrs


%% Make TCR cell bodies
if strcmp(ex.tcr.cb.distribution,'even')
    num = ex.tcr.num;
    [y x d] = dispersePoints(ex.field.radius,ex.field.depth,num);
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.field.radius;
    for i = 1:num
        tcrs(i).id = i;
        tcrs(i).cb.x = x(i);
        tcrs(i).cb.y = y(i);
        tcrs(i).cb.d = d(i);
        tcrs(i).cb.ang = ang(i);
        tcrs(i).cb.eccentricity = ecc(i);
        oi.tcr.x(i) = x(i);
        oi.tcr.y(i) = y(i);
    end
end



%% Transfer CB to axon starting points
for i = 1:num
    tcrs(i).dend.start.x = tcrs(i).cb.x;
    tcrs(i).dend.start.y = tcrs(i).cb.y;
    tcrs(i).dend.start.d = tcrs(i).cb.d;
end

%% Start skeleton
for i = 1:num
    tcrs(i).skel.id = i;
    tcrs(i).skel.pos = [tcrs(i).dend.start.y tcrs(i).dend.start.x tcrs(i).dend.start.d];
    tcrs(i).skel.p = [0];
    tcrs(i).skel.gro = [];
    tcrs(i).skel.ret = []; %retracting
    tcrs(i).skel.stable = [1]
    tcrs(i).skel.children = 0;
    tcrs(i).skel.exists = 1;
    tcrs(i).skel.junc = 0;
    tcrs(i).skel.steps = 0;
    tcrs(i).skel.exists = logical(1);
    tcrs(i).skel.locked = logical(1);
end

end

function [y,x,z] =  dispersePoints(rad,depth,num)



if ~exist('buf','var');
    buf = 10;
end
dFig = figure;
dAx = subplot(1,1,1);




%% Move away from nearest
y = rand(num,1)*rad*2-rad;
x = rand(num,1)*rad*2-rad;
z = rand(num,1) * depth;
pos = [y x z];
selfInd = sub2ind([num num],[1:num],[1:num]);
reps = rad * 3;
loc = rad/sqrt(num)*4;
for m = 1:reps
    m
    step = (reps-m)/reps * rad/10 + .2;
    
    
    %%Push Vec
    difY = pos(:,1)-pos(:,1)';
    difX = pos(:,2)-pos(:,2)';
    difZ = pos(:,3)-pos(:,3)';
    sumDif = (difY.^2+difX.^2+difZ.^2);
    sumDif(selfInd) = inf;
    dists = sqrt(sumDif);
    push = loc-dists;
    push(push<0) = 0;
    push = push.^6;
    pushY = sum(difY .* push,2);
    pushX = sum(difX .* push,2);
    pushZ = sum(difZ .* push,2);
    pushVecs = normVec([pushY pushX pushZ],step);

    if 0
    %%Pull Vec
    difY = pos(:,1);
    difX = pos(:,2);
    difZ = pos(:,3)-depth/2;
    sumDif = (difY.^2 + difX.^2);
    dists = sqrt(sumDif.^2);
    pull = dists;
    pull(pull>rad) = rad*2; %walls
    pull = pull-rad/2; %middle
    pull(pull<0) = 0;
    pull = pull/rad; %normalize
    pull = pull.^2;
    pullVecsR = normVec([difY difX difZ.*20],step);
    pullVecsR = pullVecsR .* pull;
 
    pull = sqrt(difZ.^2);
    pull(pull>(depth/2)) = depth; %walls
    pull = pull-depth/4; %middle
    pull(pull<0) = 0;
    pull = pull/(depth/2); %normalize
    pull = pull.^2;
    pullVecsZ = normVec([difY*0 difX*0 difZ],step);
    pullVecsZ = pullVecsZ .* pull;

    %%Push and Pull
    pullVecs = pullVecsR+pullVecsZ;
    vecs = normVec(pushVecs - pullVecs*1,step);
    pos = pos + vecs;
    else
        pos = pos + normVec(pushVecs,step);
    end


    % minDists = min(dists,[],2);
    % isMin = dists==repmat(minDists,[1 length(minDists)]);
    % minInd = find(isMin);
    % [minP minQ] = ind2sub([num num],minInd);
    % useDif(minP,:) = [difY(minInd) difX(minInd) difZ(minInd)];
    % useDif = normVec(useDif,step);
    % pos = pos + useDif;

    %%expel from walls
    tooHigh = pos(:,3) > depth;
    pos(tooHigh,3) = depth - (pos(tooHigh,3)-depth)*.9;
    tooLow = pos(:,3)<0;
    pos(tooLow,3) = 0 - pos(tooLow,3)*.9;
    mDists = sqrt(pos(:,1).^2 + pos(:,2).^2);
    tooFar = mDists>rad;
    vecs = normVec([-pos(tooFar,1) -pos(tooFar,2) pos(tooFar,3)*0],step*2);
    pos(tooFar,:) = pos(tooFar,:) + vecs;



    if 1
        scatter3(dAx,pos(:,1),pos(:,2),pos(:,3))
                axis(dAx,'equal')
        view(dAx,90,90)
        ylim(dAx,[-rad*2 rad*2])
        xlim(dAx,[-rad*2 rad*2])
        zlim(dAx,[-depth depth*2])


        drawnow
    end

end

%%
close(dFig)
x = pos(:,2);
y = pos(:,1);
z = pos(:,3);


end




function  plotTissue

global ex rgcs tcrs

fig = oi.display.fig;
ax = oi.display.axLGN;
cla(ax)
hold on
for i = 1:length(tcrs)
    cel = tcrs(i);
    scatter3(ax, cel.cb.x, cel.cb.y,cel.cb.d,'o','b');
    scatter3(ax,skel.pos(:,2),skel.pos(:,1),skel.pos(:,3),'.','b');

   
end

for i = 1:length(rgcs)
    cel = rgcs(i);
    scatter3(ax,skel.pos(:,2),skel.pos(:,1),skel.pos(:,3),'.','r');
  
end

axis(ax,'equal')
xlim([ex.field.radius * -1 ex.field.radius]);
ylim([ex.field.radius * -1 ex.field.radius]);

end



function plotCel(skel)

global ex oi fields syn

if oi.rgc.act(skel.id)
    nodeCol = [1 1 0];
else
    nodeCol = [0 1 0];
end

%%Plot XY
ax = oi.display.axLGN;
pos = skel.pos(:,1:2);
pos = pos + fields.rShift;
alive = skel.exists>0;
% c0 = skel.children==0;
% c1 = skel.children == 1;
% c2 = skel.children > 1;
% scatter(ax,pos(alive & c0,2),pos(alive & c0,1),'.','markeredgecolor',[0 0 1]);
% scatter(ax,pos(alive & c1,2),pos(alive & c1,1),'.','markeredgecolor',[1 0 0]);
% scatter(ax,pos(alive & c2,2),pos(alive & c2,1),'.','markeredgecolor',[0 1 0]);
scatter(ax,pos(alive,2),pos(alive,1),2,'o','markeredgecolor','none','MarkerFaceColor',nodeCol);
scatter(ax,pos(alive & (skel.junc>0),2),pos(alive & (skel.junc>0),1),3,'o','markeredgecolor','none','markerfacecolor', [0 1 1]);

if sum(syn.r2t.exists)
    useS = syn.r2t.exists & ( syn.r2t.pre==skel.id);
    inds = syn.r2t.vInd(useS );
    [y x z] = ind2sub(fields.size,inds);
    scatter(ax,x,y,15,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',[1 0 0]);
end



% %%Plot XD
% ax = oi.display.axLGN2;
% pos = skel.pos(:,[3 2]);
% pos(:,2) = pos(:,2) + fields.rShift;
% pos(:,1) = pos(:,1) + fields.dShift;
% alive = skel.exists>0;
% c0 = skel.children==0;
% c1 = skel.children == 1;
% c2 = skel.children > 1;
% scatter(ax,pos(alive & c0,2),pos(alive & c0,1),'.','markeredgecolor',[0 0 1]);
% scatter(ax,pos(alive & c1,2),pos(alive & c1,1),'.','markeredgecolor',[1 0 0]);
% scatter(ax,pos(alive & c2,2),pos(alive & c2,1),'.','markeredgecolor',[0 1 0]);
% scatter(ax,pos(alive & (skel.junc>0),2),pos(alive & (skel.junc>0),1),10,'o','markeredgecolor',[1 1 0]);
%

end


function  growTCR

global ex oi fields rgcs tcrs

numPrimaries = ex.tcr.numPrimaries;
step = ex.tcr.step;
for i = 1:length(tcrs)

    skel = tcrs(i).skel;

    %% Make primaries
    gro = [2:numPrimaries+1];
    oldT = ones(numPrimaries,1);
    vecs = normVec(randn(numPrimaries,3),step);

    skel.gro = gro;
    skel.vecs = vecs;
    L = 1;

    newT = findSlots(skel.exists,length(oldT));
    skel = groCel(skel,oldT,newT);
    skel.stable(:) = 1; %Stabalize all primaries

    while  size(skel.pos,1) < ex.tcr.targetSize %% grow more if less than target

        %% Grow tips

        if ~isempty(skel.gro)
            newT = skel.gro;
        else
            newT = ceil(rand * size(skel.pos,1));
            skel.gro = newT;
            skel.vecs = normVec(rand(1,3),step);
        end
        bD = ex.tcr.branchDeviation;

        for r = 1:ex.tcr.growSteps

            if ~isempty(newT)
                L = length(skel.p);
                oldT = newT;
                newT = [L+1:L+length(oldT)];
                %skel.vecs = skel.vecs + randn(size(skel.vecs)) * .1;

                skel.vecs = normVec(skel.vecs + randn(size(skel.vecs)) ...
                    * ex.tcr.growDeviation,ex.tcr.step);


                %%Branch
                if rand < ex.tcr.branchFrequency
                    pick = ceil(rand* length(oldT));
                    oldNumTips = length(oldT);

                    oldT(oldNumTips+1) = oldT(pick);
                    newT(oldNumTips+1) = L+length(oldT);

                    changeVec = normVec(randn(1,3),step) * bD + skel.vecs(pick,:) * (1-bD);
                    skel.vecs(pick,:) =  normVec(changeVec,step);

                    skel.vecs(oldNumTips+1,:) = normVec(skel.vecs(pick,:) - changeVec,ex.rgc.step);
                    skel.stable(oldT(pick)) = 1;

                end

                %%Grow
                skel = groCel(skel,oldT,newT);

                %%Stop growing
                dists = sqrt(sum(skel.pos(newT,1:2).^2,2));
                hitSides = dists > ex.field.radius;
                hitWall = (skel.pos(newT,3)<0) | (skel.pos(newT,3)> ex.field.depth) | hitSides;

                tooLong = skel.steps(newT) > ex.tcr.maxSteps * 1000;

                stopGrowing = hitWall | tooLong;
                newT = newT(~stopGrowing);
                skel.vecs = skel.vecs(~hitWall,:);

                if size(skel.pos,1) > ex.tcr.targetSize
                    break
                end

            end
        end
        skel.gro = newT;

    end
    tcrs(i).skel = skel;

    refreshFields
    showFields;


end

end

function [skel] = groCel(skel,oldT,newT)

global ex oi

for t = 1:length(oldT)
    skel.pos(newT(t),:) =  skel.pos(oldT(t),:) + skel.vecs(t,:);
    skel.p(newT(t),1) = oldT(t);
    skel.children(oldT(t)) = skel.children(oldT(t)) +1;
    skel.steps(newT(t),1) = 1;
    skel.stable(newT(t),1) = 0;
    skel.children(newT(t),1) = 0;
    skel.exists(newT(t),1) = 1;
    skel.junc(newT(t),1) = 0;
    skel.locked(newT(t),1) = 0;

end
end

function [newT] = findSlots(exists,num)
%%Find open slots or define new slots for num elements

L = length(exists);
empties = find(exists==0);
newSlots = [L+1:L+num]';
empties = [empties; newSlots];
newT = empties(1:num);


end

function [vecs] = normVec(vecs,step);
%%Change vector lengths to step
if ~isempty(vecs)
    dists = sqrt(sum(vecs.^2,2));
    vecs = vecs./[dists dists dists] * step;
    vecs(isnan(vecs)) = 0;
end
end


function growRGC

global ex oi fields rgcs tcrs

step = ex.rgc.step;
for i = 1:length(rgcs)

    skel = rgcs(i).skel;


    %% Grow tips

    newT = skel.gro;
    bD = ex.tcr.branchDeviation;

    for r = 1:ex.rgc.growSteps

        if ~isempty(newT)
            oldT = newT;
            newT = findSlots(skel.exists,length(oldT));
            skel.vecs = normVec(skel.vecs + randn(size(skel.vecs)) * .1,ex.rgc.step);

            %%Branch
            if rand < ex.rgc.branchFrequency
                pick = ceil(rand* length(oldT));
                oldNumTips = length(oldT);

                oldT(oldNumTips+1) = oldT(pick);
                newT = findSlots(skel.exists,length(oldT));

                changeVec = normVec(randn(1,3),step) * bD + skel.vecs(pick,:) * (1-bD);
                skel.vecs(pick,:) =  normVec(changeVec,step);
                skel.vecs(oldNumTips+1,:) = normVec(skel.vecs(pick,:) - changeVec,ex.rgc.step);
                skel.stable(oldT(pick)) = 1;

            end

            %%Grow
            skel = groCel(skel,oldT,newT);

            %%Stop growing
            dists = sqrt(sum(skel.pos(newT,1:2).^2,2));
            hitSides = dists > ex.field.radius;
            hitWall = (skel.pos(newT,3)<0) | (skel.pos(newT,3)> ex.field.depth) | hitSides;

            tooLong = skel.steps(newT) > ex.rgc.maxSteps * 1000;

            stopGrowing = hitWall | tooLong;
            newT = newT(~stopGrowing);
            skel.vecs = skel.vecs(~hitWall,:);

        end
        skel.gro = newT;
    end


    rgcs(i).skel = skel;
    refreshFields
    showFields;


end


end

function  reviveTips

global ex rgcs

for i = 1:length(rgcs)
    skel = rgcs(i).skel;

    nodes = 1:length(skel.p);
    tips = setdiff(nodes,skel.p);
    vecs = skel.pos(tips,:) - skel.pos(skel.p(tips),:);
    vecs = normVec(vecs,ex.rgc.step);
    skel.gro = tips;
    skel.vecs = vecs;

    rgcs(i).skel = skel;


end

end


function makeField

global ex fields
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
rShift = buf + rad + 1;
ret = zeros(rad* 2 + buf * 2 + 1);
[y x ] = find(ret==0);
dists = sqrt((y-rad -buf-1).^2 + (x-rad-buf-1).^2);
ret(dists<=rad) = 1;
fields.ret.cells = ret;
fields.ret.active = ret * 0;
fields.ret.history = ret*0+ex.ret.refractory;
fields.ret.volt = rand(size(ret)) * ex.ret.threshold;
fields.ret.rgcInd = [];
fields.ret.rShift = rShift;
fields.ret.dShift = buf + 1;

%%Make retina color space

I = fields.ret.cells;
[y x] = find(I>-inf);

yP = y-fields.ret.rShift;
xP = x-fields.ret.rShift;
ang = atan2(yP,xP);
dists = sqrt(yP.^2 + xP.^2);

numColors = pi*2000;
cmap = hsv(ceil(numColors));
angC = round((ang + pi) * 1000);
angC(angC<1) = 1;
angC(angC>numColors) = numColors;

sat = dists/ex.retina.radius; %saturation
sat(sat>1) = 1;

for c = 1:3;
    col = cmap(angC,c);
    I(:) = (col .* sat) + (1-sat);
    Ic(:,:,c) = I;
end
fields.ret.colorSpace = Ic;


end



function refreshFields

global ex oi fields tcrs rgcs

fields.size = size(fields.vol);

fields.tcr = fields.vol;
for i = 1:length(tcrs);

    pos = tcrs(i).skel.pos(tcrs(i).skel.exists>0,:);
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    pos = round(pos);
    inds = sub2ind(fields.size, pos(:,1),pos(:,2),pos(:,3));
    fields.tcr(inds) = i;

end

fields.rgc = fields.vol;
for i = 1:length(rgcs);

    pos = rgcs(i).skel.pos(rgcs(i).skel.exists>0,:);
    pos(:,1:2) = pos(:,1:2) + fields.rShift;
    pos(:,3) = pos(:,3) + fields.dShift;
    pos = round(pos);
    inds = sub2ind(fields.size, pos(:,1),pos(:,2),pos(:,3));
    fields.rgc(inds) = i;

end


if exist('juncs.r2t','var')
    fields.junc = fields.vol;
    jPos = juncs.r2t.pos;
    jPos = round(jPos);
    jPos(:,1:2) = jPos(:,1:2) + fields.rShift;
    jPos(:,3) = jPos(:,3) + fields.dShift;

    jInd = sub2ind(fields.size, jPos(:,1),jPos(:,2),jPos(:,3));
    fields.junc(jInd) = 1:length(jInd);
end



end

function showFields

global ex oi fields syn

contrast = ex.display.contrast;


vSyn = fields.junc *0;
liveSyn = find(syn.r2t.exists);
if exist('syn','var')
    vSyn(syn.r2t.vInd(liveSyn)) = syn.r2t.weight(liveSyn)*155 + (syn.r2t.weight(liveSyn) * 0 + 100);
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
actRGC = find(oi.rgc.act>0);
volRGCaxAct = fields.rgc * 0;
for i = 1 : length(actRGC)
    volRGCaxAct(fields.rgc==actRGC(i)) = 1;
end
sumRGCaxAct = sum(volRGCaxAct,3);
tweakRGC = tweakSum(sumRGCaxAct,ex);

actTCR = find(oi.tcr.act>0);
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
xlim(oi.display.axLGN,[1 fields.size(2)])
ylim(oi.display.axLGN,[1 fields.size(1)])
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
actRGC = find(oi.rgc.act>0);
volRGCaxAct = fields.rgc * 0;
for i = 1 : length(actRGC)
    volRGCaxAct(fields.rgc==actRGC(i)) = 1;
end
sumRGCaxAct = squeeze(sum(volRGCaxAct,1))';
tweakRGC = tweakSum(sumRGCaxAct,ex);

actTCR = find(oi.tcr.act>0);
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
xlim(oi.display.axLGN2,[1 fields.size(2)])
ylim(oi.display.axLGN2,[1 fields.size(3)])
image(oi.display.axLGN2,uint8(sumCol));


end

function  retWave

global ex oi fields rgcs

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

retCol = cat(3,repmat(~fields.ret.cells * 20,[1 1 3]));
retCol(:,:,1) = fields.ret.active * 300;
retCol(:,:,2) = fields.ret.volt * 600/ex.ret.threshold;
retCol(:,:,3) = fields.ret.volt * 255/ex.ret.threshold;

fields.ret.retCol = retCol;

%%Activate RGCs
oi.rgc.act = fields.ret.active(fields.ret.rgcInd);

end

function showWave

global ex oi fields
cla(oi.display.axRetina)
image(oi.display.axRetina,uint8(fields.ret.retCol))
scatter(oi.display.axRetina, fields.ret.rgcCB(:,2),fields.ret.rgcCB(:,1),...
    30,'markerfacecolor',[0 .7 0],'markeredgecolor',[0 0 0],'LineWidth',1.5);
ylim(oi.display.axRetina,[1 size(fields.ret.retCol,1)])
xlim(oi.display.axRetina,[1 size(fields.ret.retCol,2)])
end





function [tweakI] = tweakSum(sumI,ex)

tweakI = sumI;
tweakI = tweakI/ex.field.depth;
tweakI = tweakI.^.4;
tweakI = tweakI * 205;
maskI = (tweakI>0)*50;
tweakI = tweakI + maskI;

end

function cleanSyn

global ex oi juncs syn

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
    syn.r2t.resources = syn.r2t.resources(keep);
    if numSyn
        syn.r2t.cInd = sub2ind([numSyn ex.tcr.num],[1:numSyn]',syn.r2t.post);
    else
        syn.r2t.cInd = [];
    end

    for i = 1:length(cleanJunc)
        juncs.r2t.syn(i) = 0;
    end

end


end

function  makeSyn

global ex syn

syn.r2t.weight = [];
syn.r2t.pre = [];
syn.r2t.post = [];
syn.r2t.juncID = [];
syn.r2t.conR = [];
syn.r2t.cInd = [];
syn.r2t.exists = logical([]);
syn.r2t.vInd = [];
syn.r2t.success = [];
syn.r2t.age = [];
syn.r2t.resources = [];

end

function  [sID] = addJunc(skel,cNode,other);

global ex oi fields juncs

juncs.r2t.numJuncs = juncs.r2t.numJuncs + 1;

cPos = skel.pos(cNode,:);
oPos = other.skel.pos;
dists = sqrt((oPos(:,1)-cPos(1)).^2 + (oPos(:,2)-cPos(2)).^2 + (oPos(:,3)-cPos(3)).^2);
minDist = min(dists);
if minDist <= ex.junc.maxDist
    oNode = find(dists==minDist,1);
    if other.skel.junc(oNode)==0
        cT1 = 1; cT2 = 2;
        sID = find(juncs.r2t.exists==0,1);
        if isempty(sID)
            sID = length(juncs.r2t.exists)+1;
        end
        oPos2 = oPos(oNode,:);
        % skel.junc(cNode) = sID;
        % skel.stable(cNode) = 1;
        other.skel.junc(oNode) = sID;
        juncs.r2t.cellType1(sID,1) = cT1;
        juncs.r2t.cellType2(sID,1) = cT2;
        juncs.r2t.cell1(sID,1) = skel.id;
        juncs.r2t.cell2(sID,1) = other.id;
        juncs.r2t.node1(sID,1) = cNode;
        juncs.r2t.node2(sID,1) = oNode;
        juncs.r2t.pos(sID,:) = (cPos + oPos2)/2;
        juncs.r2t.weight(sID,1) = 0;
        juncs.r2t.strength(sID,1) = ex.junc.r2t.startStrength;
        juncs.r2t.syn(sID,1) = 0;
        juncs.r2t.exists(sID,1) = 1;

        jPos = round(juncs.r2t.pos(sID,:));
        jPos(1:2) = jPos(1:2) + fields.rShift;
        jPos(3) = jPos(3) + fields.dShift;
        vInd = sub2ind(fields.size,jPos(1),jPos(2),jPos(3));
        juncs.r2t.vInd(sID,1) = vInd;
        fields.junc(vInd) = sID;

    end
end

end

function makeCon

global ex oi syn

useSyn = find(syn.r2t.exists);
numSyn = length(syn.r2t.exists);
syn.r2t.cInd = zeros(numSyn,1);
if numSyn
    %Make syn to post
    sCon = zeros(numSyn,ex.tcr.num);
    sConInd = sub2ind(size(sCon),useSyn,syn.r2t.post(useSyn));
    sCon(sConInd) = syn.r2t.weight(useSyn);
    syn.r2t.cInd(useSyn) = sConInd;

    %Make pre to post
    con = zeros(ex.rgc.num,ex.tcr.num);
    for r = 1:ex.rgc.num
        sIDs = syn.r2t.pre(useSyn)==r;
        con(r,:) = sum(sCon(sIDs,:),1);
    end

    syn.r2t.sCon = con;
    syn.r2t.con = con;

else
    syn.r2t.sCon = [];
    syn.r2t.con = [];
end
end




function measureMapping

global ex oi fields rgcs tcrs syn dat

numSyn = length(syn.r2t.weight);
if numSyn

    %%Get cell to cell connectivity matrix
    con = syn.r2t.con;

    %%Get RGC possitions
    preX = oi.rgc.x;
    preY = oi.rgc.y;

    %%Organize post information
    postX = oi.tcr.x;
    postY = oi.tcr.y;
    for t = 1:length(tcrs)
        isPre{t} = find(con(:,t)>0);
        preWeight{t} = con(isPre{t},t);
    end

    %%Scale possitions to +- 100
    preY = preY/ex.retina.radius * 100;
    preX = preX/ex.retina.radius * 100;
    postY = postY/ex.field.radius * 100;
    postX = postX/ex.field.radius * 100;

    %%process receptive field
    posVar = zeros(ex.tcr.num,1);
    weights = posVar;
    hasSyn = []; %which tcrs have synapses
    for t = 1:length(tcrs)
        if ~isempty(isPre{t})
            hasSyn = [hasSyn t];
            fromX = preX(isPre{t},1);
            fromY = preY(isPre{t},1);
            weight = preWeight{t};
            weights(t) = sum(weight);
            meanX = sum(fromX .* weight)/sum(weight);
            meanY = sum(fromY .* weight)/sum(weight);
            dists = sqrt((fromX-meanX).^2 + (fromY-meanY).^2);
            posVar(t,1) = sqrt(sum(dists.^2 .* weight)/sum(weight));
            dat.tcr.meanX(dat.c,t) = meanX;
            dat.tcr.meanY(dat.c,t) = meanY;
            dat.tcr.meanDist(dat.c,t) = mean(dists);
        end
    end
    dat.tcr.posVar(dat.c,:) = posVar';
    dat.tcr.meanPosVar(dat.c,1) =  mean(posVar(hasSyn));

end
end

function plotMapping

global ex oi dat fields rgcs tcrs syn

 %%Get cell to cell connectivity matrix
    con = syn.r2t.con;

    %%Get RGC possitions
    preX = oi.rgc.x;
    preY = oi.rgc.y;

    %%Organize post information
    postX = oi.tcr.x;
    postY = oi.tcr.y;
    for t = 1:length(tcrs)
        isPre{t} = find(con(:,t)>0);
        preWeight{t} = con(isPre{t},t);
    end

  %%Display line mapping
    ax = oi.display.axMapping;
    cla(ax)
    for t = 1:length(tcrs)
        if ~isempty(isPre{t})
            fromX = preX(isPre{t},1);
            fromY = preY(isPre{t},1);
            toX = repmat(postX(t),[length(fromX) 1]);
            toY = repmat(postY(t),[length(fromY) 1]);
            lw = sqrt(preWeight{t})*.5 + .01;
            for r = 1 :length(lw)
                plot(ax,[fromX(r) toX(r)], [fromY(r) toY(r)],'linewidth',lw(r),'color',[0 0 0])
            end
        end
    end

    
    scatter(ax,preX,preY,30,'markerfacecolor',[.3 1 0],'MarkerEdgeColor',[0 0 0])
    scatter(ax,postX,postY,30,'markerfacecolor',[0 0 1],'MarkerEdgeColor',[0 0 0])
    xlim(ax,[-100 100]);
    ylim(ax,[-100 100]);
    title(ax,'RGC to TCR mapping')


    %%Plot variance
    ax = oi.display.axPosVar;
    cla(ax)
    plot(ax,dat.collectR(1:dat.c),dat.tcr.meanPosVar(1:dat.c),'k');
    ylabel(ax,'input possition variance')

    % scatter(ax,weights,posVar,20,'MarkerEdgeColor','none','MarkerFaceColor',[0 0 0],...
    %     'MarkerFaceAlpha',.5);
    % xlabel(ax,'sum of synaptic weights onto TCR');
    % ylabel(ax,'variance of retina possition')



    %%Calculate colors for color space mapping
    postCol = zeros(ex.tcr.num,3);
    for t = 1:length(tcrs)
        if ~isempty(isPre{t})
            preCol = oi.rgc.colorSpace(isPre{t},:);
            sw = preWeight{t};
            sw = sw/sum(sw);
            sPreCol = preCol .* repmat(sw,[1 3]);
            postCol(t,:) = sum(sPreCol,1);
        end
    end
    tcrCol = zeros(fields.size(1),fields.size(2),3);
    tcrTemp = zeros(fields.size(1),fields.size(2));
    xF = round(oi.tcr.x + fields.rShift);
    yF = round(oi.tcr.y + fields.rShift);
    indF = sub2ind(fields.size,yF,xF);
    for c = 1:3
        tcrTemp = tcrTemp * 0;
        tcrTemp(indF) = postCol(:,c);
        tcrTemp = imgaussfilt(tcrTemp,10)*580;
        tcrCol(:,:,c) = tcrCol(:,:,c) + tcrTemp;
    end


    %%Plot color space
    image(oi.display.axRetColorSpace,uint8(fields.ret.colorSpace * 256))
    image(oi.display.axLGNColorSpace,uint8(tcrCol*256/(max(tcrCol(:)))))
    set(oi.display.axRetColorSpace,'YDir','normal')
    set(oi.display.axLGNColorSpace,'YDir','normal')

end



function showCon

global ex oi syn

ax = oi.display.axConGraph;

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
colormap(oi.display.axConGraph,oi.display.jetMap);
title(ax,sprintf('maxCon = %0.2f. Focus = %0.2f',maxCon,focus));


end


function checkForErrors
%%Check synapses and junctinos for errors

global ex oi fields rgcs tcrs juncs syn


jIDs = find(juncs.r2t.exists);
for s = 1:length(jIDs)

    juncPre = juncs.r2t.cell1(jIDs(s));
    preNode = juncs.r2t.node1(jIDs(s));
    skel = rgcs(juncPre).skel;
    nIsJunc = skel.junc(preNode);
    nIsStable = skel.stable(preNode);
    nExists = skel.exists(preNode);

    if ~nExists |  ~nIsJunc
        disp(sprintf('junction node exists %d,  is junction %d',~nExists,nIsJunc))
    else
        %disp('junc looks ok')
    end


end



liveSyn = find(syn.r2t.exists);
for s = 1:length(liveSyn)

    synPre = syn.r2t.pre(liveSyn(s));
    jID = syn.r2t.juncID(liveSyn(s));
    juncPre = juncs.r2t.cell1(jID);
    preNode = juncs.r2t.node1(jID);
    if synPre ~= juncPre
        'mismatch'
    end
    skel = rgcs(synPre).skel;
    nIsJunc = skel.junc(preNode);
    nIsStable = skel.stable(preNode);
    nExists = skel.exists(preNode);

    if ~nExists | ~nIsStable | ~nIsJunc
        disp(sprintf('synapse nodeExists %d, is stable %d, is junction %d',nExists,nIsStable,nIsJunc))
    else
       % disp('synapse looks ok')
    end


end



end

function   cleanJuncs
%%Not used?

global ex oi juncs syn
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


function       plotSynStrength(s);

global ex oi

ax = oi.display.axSynStrength;
hRange = [0:.01:1];
synHist = hist(s.weight(s.exists>0),hRange);
synHist = synHist/sum(synHist(:));
bar(ax,hRange,synHist);
ylim(ax,[0 .3])


ax = oi.display.axSynResources;
hRange = [0:ex.syn.r2t.resourceCap/100:ex.syn.r2t.resourceCap];
synHist = hist(s.resources(s.exists>0),hRange);
synHist = synHist/sum(synHist(:));
bar(ax,hRange,synHist);
ylim(ax,[0 ex.syn.r2t.resourceCap/3])

end

function makeJuncs

global ex oi juncs

juncs.r2t.numJuncs = 0;
juncs.r2t.cellType1 = [];
juncs.r2t.cellType2 = [];
juncs.r2t.cell1 = [];
juncs.r2t.cell2 = [];
juncs.r2t.node1 = [];
juncs.r2t.node2 = [];
juncs.r2t.pos= [];
juncs.r2t.weight = [];
juncs.r2t.strength = [];
juncs.r2t.syn = [];
juncs.r2t.exists = [];


end


function addSyn(jID)

global ex oi juncs syn

if ~juncs.r2t.syn(jID)
    juncs.r2t.syn(jID) = 1;
    juncs.r2t.strength(jID) = 1;
    juncs.r2t.stable(jID) = 1;
    sID = find(syn.r2t.exists==0,1);
    if isempty(sID)
        sID = length(syn.r2t.exists)+1;
    end
    syn.r2t.pre(sID,1) = juncs.r2t.cell1(jID); %pre cell
    syn.r2t.post(sID,1) = juncs.r2t.cell2(jID); %post cell
    syn.r2t.weight(sID,1) = 0; %weight
    syn.r2t.juncID(sID,1) = jID; %junction identifier
    syn.r2t.conR(sID,ex.tcr.num) = 0;
    %syn.r2t.cInd = sub2ind([sID ex.tcr.num],[1:sID]',syn.r2t.post);
    syn.r2t.exists(sID,1) = 1;
    syn.r2t.vInd(sID,1) = juncs.r2t.vInd(jID);
    syn.r2t.success(sID,1) = 0;
    syn.r2t.age(sID,1) = 1;
    syn.r2t.resources(sID,1) = ex.syn.r2t.startingResources;
end

end
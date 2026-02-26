function [vout] = LGN_island(vin)

%%Model of retinogeniculate development. Josh L. Morgan 2024.
%{

%%%%%%%%%%%Rules%%%%%%%

%%Setup
0) Users define variables in 'ex' structure including
    -cell numbers
    -tissue size
    -morphological parameters
    -synaptic parameters
    -remodeling parameters
    -the number of itterations for different developmental phases

%%Morphology - Skeleton
0) Cells grow as node-edge skeletons in a three dimensional space
0) The extension and retraction of branches reflects the frequency that
currently growing tips branch to form two tips (branch frequency), the frequency that new tips
are formed from non-tip branches (sprout frequency), the frequency that growing tips stop
growing.
0) The vectors of new growth and drift is scaled by the tisue aspect ratio
(radius/depth)
0) If a tip stops growing, it starts retracting.
0) Tips will retract until it reaches a stable node.
0) The stability of skeleton nodes depends on how many children it has
(children>1 = stable) and whether it has formed a junction.

%%Seeing eachother
0) Cells leave IDs in 3D voxel space that can serve as cell recognition identifiers for other cells
0) Only one cell ID of a given cell type is allowed in each voxel
0) When cells overlap in voxel space, they can form junctions in voxel space.

%%Junction behavior
0) Only one junction is allowed in each voxel
0) The junction is also recorded as a node to node to node skeleton
element. 
0) The stability of junctions drifts each itteration
0) Junctions have some probability of forming synapses
0) Junctions with synapses are stable

%%Synapses
0) Synapses are tied to an existing junction, but have extra properties including 
    -synaptic wieght
    -resources
    -age
    -success history
0) Synaptic weight normaly is reduced by some constant each itteration
0) Synaptic weight normaly grows if resources are available 
0) Transmitter release costs some resources in proportion to synaptic
weight

%%Transmission
0) When rgcs fire, their synapses add depolarization to the target cell
skeleton nodes according to the weight of the synapses.
0) The polarity of the postsynaptic skeleton nodes are integrated into the
cell with an exponential length decay defined by th enumber of steps away
from the root node
0) The thresholds of of post synaptic cells are floating so that they will
try to fire at a specified average firing rate. 

%%Remodeling
0) The success of a synapse is how often it the post synaptic cell fires
when the synapse fires - how often the synapse fires when the post synaptic
cell doesnt (hits-misses).
0) The post successes and failures fades with time.
0) Synapses of a cell are ranked according to thier success rate
0) Success rang determines the proportion of resources allocated to that
synapse
0) If a synapse is too weak or too hungry and old enough, it has a chance
of being eliminated

%%Phases
0) Users define transition points for different phases of development
0) Nascent to functional: Early phase of development where synapses form
and can stabilize neurites, but synapses cannot grow, shrink, or be eliminated.
%) Fixed synapses: late phase of development where synaptic weights no
longer change and neurites can only retract. Non-stabilized neurites are
eliminated.

%%%%%%Biology%%%
0) Available post synaptic dendrites should form a more or less continuous
plexus of targets to crawl across
0) If you have two RGCs and two TCRs, How can you have an endpoint of
90%/10%? Would happen if decision was about space in LGN and not specific
TCR.
0) Do distal TCR neurites help RGCs find proximal sites for synapses or can
they be ignored?
0) Skeleton based distribution of synaptic resources means nearby succesful
synapses could benefit one another.
0) Proximal distribution of synapses might come out of hebbian rule

%%%%%%%%%Development notes to do
%-TCR spines, prefered contact, dynamic remodeling
%-Different modes of initial targeting
%-collect empirical data from literature.
    %-Consider non-linear spatial summation.
%-see how much of rgc loops can be run outside of loop
%-implement transport cap in moveUpDown;
%-use postSig to calculate local synaptic rewards or nonlinear summation
%-Improve TCR thresholding
%-Implement local activity
%-make Gui

%}

%%If no input instructions are given, use default
if ~exist('vin','var')
    vin = makeVin;
end

if vin.getExOnly
    [vout] = defineExperimentalVariables;
else
    [vout] = standardRun;
end

end

function [modelResult] = standardRun()


    %%Main body

    %%Define variables
    [ex] = defineExperimentalVariables;

    %%Define other infromation
    [ex oi dat] = defineOtherInformation(ex); %other information (oi), data (dat)

    %%Make tissue, cells, synapses...
    [ex oi fields rgcs tcrs juncs syn] = makeTissue(ex,oi);

    %%Run the model
    modelResult = runModel(ex,oi,dat,fields,rgcs,tcrs,juncs,syn);

    %%Save the workspace
    saveWorkSpace

    %%Final 3D plot of tissue
    plotTissue(modelResult.ex,modelResult.oi,modelResult.rgcs,modelResult.tcrs,modelResult.syn,modelResult.juncs)

end



function [ex] = defineExperimentalVariables
%% Define experiment (ex) variables

%%%%%%%%%% Experimental variables

%%Core utility parameters
chooseFrequencyType = 2; % Display: 1 = frequent Morphology, 2 = High speed, 3 = show everything, 4 = show Waves
ex.save = 1; %Save workspace

%%Core experimental parameters
ex.tcr.num = 17; %1-300?
ex.rgc.num = 17;
ex.ret.retinalActivityType = 'wave'; % 'wave' 'random'

%%Targeting: initial accuracy of retinal geniculate projection
ex.targeting.std = .01; %0 = perfect. standard deviation of error as fraction of field radius.

%%Timing of developmental phases
ex.timing.nascent = 200;%10000 transition from stable nacent to growing or eliminating functional synapses
ex.timing.synapticRemodeling = 1000000;%100000 main phase of activity dependent remodeling
ex.timing.cleanUp = 1000;%10000 Trasition to fixed synapses and retracting arbors

%%Morphology
ex.rgc.coverage = 3; %rough coverage factor for overlap of RGC arbors during growth
ex.tcr.coverage = 2; %rough coverage factor for overlap of TCR arbors

%%Transmission
ex.rgc.actTarget = .5;
ex.tcr.actTarget = .6; %Target fraction of time to be active
ex.tcr.lengthConstant = 10; %in steps
ex.syn.r2t.synSuccessFade = 0.99; % each itteration, previous successes fade

%%RGC distribution of resources to synapses based on their success rate
ex.rgc.synResourcePerItt = 3; % How much resources are available to distribute to all synapses each itteration
ex.rgc.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.rgc.weightRank = 1; % fraction of resource distribution determined by success rank
ex.rgc.pullResFrac = .6; %fraction of synapse resources a synapse can pull from skeleton each itteraction

%%TCR distribution of resources to synapses based on their success rate
ex.tcr.synResourcePerItt = 3; % How much resources are available to distribute to all synapses each itteration
ex.tcr.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.tcr.weightRank = 1; % fraction of resource distribution determined by success rank
ex.tcr.pullResFrac = .6; %fraction of synapse resources a synapse can pull from skeleton each itteraction



%%%% ADDITIONAL VARIABLES

%%RGC Morphology
ex.rgc.numTypes = 1;
ex.rgc.step = .5;
ex.rgc.growSteps = 30; % initiate starting size as number of steps
ex.rgc.branchFrequency = .01; % 0.01 Growing tip splits. Distributes neurite further away
ex.rgc.sproutFrequency = 1; %Extension from branch
ex.rgc.branchDeviation = .3; % 0 = no deviation -  1 = random vector
ex.rgc.growDeviation = .05; % .1 = slow curve
ex.rgc.probRetract = 1; % probability that a tip will start retracting if not growing or otherwise stabilized
ex.rgc.branchNumberScale = 10; % total arbor size will be max tip distance from root * branchNumberScal

%%TCR Morphology
ex.tcr.numPrimaries = 10;
ex.tcr.step = .5;
ex.tcr.branchFrequency = 0.1; %0.1
ex.tcr.sproutFrequency = 0.01; %Extension from branch
ex.tcr.branchDeviation = .04; %0.2, 0 = no deviation -  1 = random vector
ex.tcr.growDeviation = 0.05; % .02 = slow curve
ex.tcr.branchNumberScale = 10; % total arbor size will be max tip distance from root * branchNumberScal

%%Synaptic Transmission
ex.rgc.memAct = 0.99;
ex.rgc.threshAdjust = .1
ex.tcr.fireThreshStart = 1; %threshold at wich to fire (1 = max synapse drive)
ex.tcr.threshAdjust = .1;
ex.tcr.memAct = 0.99; % amount of previous activity to remember.
ex.tcr.timeConstant = 2; %decay of point polarity in itterations

%%Analyze Activity
ex.act.histFade = 0.99;
ex.act.regNum = 1000;

%%Retina activity
wavePresets = 2; %1 = standard; 2 = seems good, 3 = onOFF, dense, pretty
waveProps = [10 10 3 1 50; 300 10 5 5 200; .1 10 5 5 200;300 10 5 5 200];
ex.ret.threshold = waveProps(wavePresets,1); %20
ex.ret.refractory = waveProps(wavePresets,2); %20 %time before activity can start up again
ex.ret.burstLength = waveProps(wavePresets,3); %5
ex.ret.spread = waveProps(wavePresets,4);
ex.ret.spreadMag = waveProps(wavePresets,5);

%%Juncs
ex.junc.maxDist = 2;  %2 maximum distance that overlapping cells can form a synapse
ex.junc.r2t.startStrength = 1;
ex.junc.r2t.strengthDrift = .01; % strength = randn * strength drift every itteration

%%Synapse Formation
ex.junc.r2t.convertToSyn = 0.1; %Frequency RGC tries to turn junction into synapse
ex.syn.r2t.driftRate = .01; % randn * driftRate
ex.syn.r2t.growthRate = .01; % Max added weight per itteration
ex.syn.r2t.startingResources = .1; % resource level synapse starts with
ex.syn.r2t.resourceLoss = .01; % loss per itteration
ex.syn.r2t.resourceCap = 1; % Maximum amount of resources allowed at synapse

%%Synapse elimination
ex.syn.r2t.minAgeEliminate = 10; %20 minumum number of itterations to pass before synapse can be eliminated
ex.syn.r2t.maxAge = inf; %Age at which synapses stocastically disappear. Set to Inf to remove synapse age limit
ex.syn.r2t.maxWeightElimiate = 0.01; % 0.1, Strength below which synapse can be eliminated
ex.syn.r2t.maxResourceEliminate = 0.01; %0.1, Resource level below which synapse can be eliminated
ex.syn.r2t.probToEliminate = .5; % Given other criteria are met, what is the probability of eilimation each itteration

%%Transport along skeleton
%-Shift synaptic succes signal retrograde
ex.shift.synTroph.shiftUp = .4; %shift upstream
ex.shift.synTroph.shiftDown = 0.01 ; % shift downstream
ex.shift.synTroph.reps = 1;
ex.shift.synTroph.fade = 0.95; %Fraction of signal preserved from one itteration to the nex
ex.shift.synTroph.noise = .1; %.1, times rand to each node
%-Shift synaptic resources
ex.shift.synResources.shiftUp = 0.01;
ex.shift.synResources.shiftDown = 0.9;
ex.shift.synResources.reps = 1;
ex.shift.synResources.fade = 0.99;
ex.shift.synResources.cap = max(ex.rgc.synResourcePerItt,ex.tcr.synResourcePerItt)*10;
%-Shift polarity across membrane
ex.shift.postSig.shiftUp = .2;
ex.shift.postSig.shiftDown = .2;
ex.shift.postSig.reps = 0;
ex.shift.postSig.fade = .99;
ex.shift.postSig.cap = 100;

%%Tissue Size
ex.field.depth = 30; % 1:3 is proportional
ex.field.radius = 100; % 120 standard
ex.field.buf = 10;
ex.retina.radiusUse = ceil(sqrt(ex.rgc.num)) * 2;
ex.retina.radiusFull = ex.retina.radiusUse +50;
ex.retina.upScale = 5; %scale up retinal activity for smooth wave edges.

%%Display
CFT = [1 50 50 10 50 0 1; 100 100 100 50 100 1 0; 1 1 1 1 1 0 1; 100 100 100 50 1 1 0];
ex.display.showFieldFrequency = CFT(chooseFrequencyType,1); %1 for fun, 50 for progress
ex.display.plotFrequency = CFT(chooseFrequencyType,2); % 50 display every X itterations
ex.display.reportFrequency = CFT(chooseFrequencyType,3);
ex.data.collectFrequency = CFT(chooseFrequencyType,4);
ex.data.showWaveFrequency = CFT(chooseFrequencyType,5);
ex.display.contrast = 100;
ex.display.plotCell = 1;
ex.display.plotCellCycle = CFT(chooseFrequencyType,6);;
ex.display.plotSynTroph = 0;%CFT(chooseFrequencyType,7); %plot synapse trophic signals
ex.display.plotSynResources = CFT(chooseFrequencyType,7);;
ex.display.plotPolarity = 1;
ex.display.pulse = 1; % Keep at 1 unless display of resources is necessary

%%Other
ex.tcr.cb.distribution = 'even';
ex.rgc.cb.distribution = 'even';
ex.targeting.buildShaft = 0;% Make the path to the target part of the skeleton


end

function [ex oi dat] = defineOtherInformation(ex,oi,dat)

%% experimental pre calculations
oi.display.plotCellID = 1;
oi.ut.aspect = [1 1 ex.field.depth/ex.field.radius/2];

%%Arbor size based on cell number and coverage factor
oi.field.volume = (pi * ex.field.radius^2) * ex.field.depth;
oi.tcr.equRad =  ((oi.field.volume / ex.tcr.num * 3/4 )/pi)^(1/3);
ex.tcr.maxSteps = oi.tcr.equRad  * 1.2/ex.tcr.step * ex.tcr.coverage; %set steps from cb to equivilant radius times scaling to allow for drift
ex.tcr.targetSize = ex.tcr.maxSteps * ex.tcr.branchNumberScale; % target number of nodes (~1000)
oi.rgc.equRad =  ((oi.field.volume / ex.rgc.num * 3/4 )/pi)^(1/3);
targetSteps = oi.rgc.equRad  * 1.2/ex.rgc.step * ex.rgc.coverage; %set steps from cb to equivilant radius times scaling to allow for drift
ex.rgc.targetSize = targetSteps * ex.rgc.branchNumberScale; % target number of nodes (~1000)
ex.rgc.maxSteps = ex.field.radius/ex.rgc.step * 8; %maximum steps from root


%% Start defining other information

%%Timing
oi.timing.repPhase = cat(1,ones(ex.timing.nascent,1),ones(ex.timing.synapticRemodeling,1)*2,...
    ones(ex.timing.cleanUp,1)*3);
oi.reps = length(oi.timing.repPhase);

%%Track activity
oi.rgc.act = zeros(ex.rgc.num,1);
oi.rgc.pol = randn(ex.tcr.num,1);
oi.rgc.thresh = zeros(ex.rgc.num,1);
oi.rgc.actHist  = ones(ex.tcr.num,1) * ex.tcr.actTarget;

oi.tcr.act = zeros(ex.tcr.num,1);
oi.tcr.pol = randn(ex.tcr.num,1);
oi.tcr.thresh = ones(ex.tcr.num,1) * ex.tcr.fireThreshStart;
oi.tcr.actHist  = ones(ex.tcr.num,1) * ex.tcr.actTarget;

%%Track stats
oi.r = 0;
dat.numSyn = zeros(oi.reps,1);
dat.numJunc = zeros(oi.reps,1);
dat.repTime = zeros(oi.reps,1);

mapDatL = ceil(oi.reps/ex.data.collectFrequency);
dat.c = 0; %data collection counter
dat.collectR =  zeros(mapDatL,1);
dat.tcr.meanX = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanY = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanDist = zeros(mapDatL,ex.tcr.num);
dat.tcr.posVar = zeros(mapDatL,ex.tcr.num);
dat.tcr.meanPosVar = zeros(mapDatL,1);
dat.tcr.rmseCb2rfErr = zeros(mapDatL,1);

%% Set up figure
datHand =  findobj('tag','rgcIslandData');
lgnHand =  findobj('tag','rgcIslandLGN');

if isempty(datHand)
    oi.display.datFig = figure('tag','rgcIslandData');
else
    oi.display.datFig = datHand;
end
if isempty(lgnHand)
    oi.display.lgnFig = figure('tag','rgcIslandLGN');
else
    oi.display.lgnFig = lgnHand;
end

try
    oi.display.fig = gcf;
catch err
    oi.display.fig = figure;
end
clf(oi.display.datFig)
set(oi.display.fig,'color',[.9 .9 .9]);

oi.display.axLGN = subplot(1,5,[1:4],'parent',oi.display.lgnFig);
oi.display.axLGN2 = subplot(1,5,5,'parent',oi.display.lgnFig);

oi.display.axRetina = subplot(3,4,1,'parent',oi.display.datFig);
oi.display.axRetColorSpace = subplot(3,4,5,'parent',oi.display.datFig);
oi.display.axLGNColorSpace = subplot(3,4,9,'parent',oi.display.datFig);

oi.display.axPosVar = subplot(3,4,4,'parent',oi.display.datFig);
oi.display.axMapping = subplot(3,4,8,'parent',oi.display.datFig);
oi.display.axConGraph = subplot(3,4,12,'parent',oi.display.datFig);
oi.display.axTCRcbVsRF = subplot(3,4,10,'parent',oi.display.datFig);
oi.display.axPosVsCB = subplot(3,4,6,'parent',oi.display.datFig);

oi.display.axText1 = subplot(3,4,6,'parent',oi.display.datFig);
oi.display.axSynStrength = subplot(3,4,6,'parent',oi.display.datFig);
oi.display.axSynResources = subplot(3,4,10,'parent',oi.display.datFig);
oi.display.axSynAge = subplot(3,4,10,'parent',oi.display.datFig);

oi.display.axDistToCC = subplot(3,4,2,'parent',oi.display.datFig);
oi.display.axMatchRR = subplot(3,4,3,'parent',oi.display.datFig);
oi.display.axMatchRT = subplot(3,4,7,'parent',oi.display.datFig);
oi.display.axMatchTT = subplot(3,4,11,'parent',oi.display.datFig);

%%Set text
ax = oi.display.axText1;
p = ax.Position;
oi.display.textBox1 = annotation(oi.display.datFig,'textbox', p, 'String',' ');

set(oi.display.axLGN,'nextplot','add')
set(oi.display.axLGN2,'nextplot','add')
set(oi.display.axMapping,'nextplot','add')
set(oi.display.axRetina,'nextplot','add')

oi.display.jetMap = jet(255);
oi.display.jetMap(1,:) = [0 0 0];

oi.skel.id = 0;
oi.skel.pos = [0 0 0];
oi.skel.gro = [];
oi.skel.vecs = [];
oi.skel.ret = []; %retracting
oi.skel.p = [0];
oi.skel.steps = [0];
oi.skel.stable = [1];
oi.skel.junc = 0;
oi.skel.children = [0];
oi.skel.exists = logical(1);
oi.skel.locked = logical(1);
oi.skel.res = 1;
oi.skel.synTroph = 0;
oi.skel.pol = 0;
oi.skel.postSig = 0;

oi.act.match = zeros(ex.rgc.num,ex.tcr.num);
oi.act.rgcHist = zeros(ex.rgc.num,1);
oi.act.tcrHist = zeros(ex.tcr.num,1);
oi.act.tcrReg = zeros(ex.tcr.num,ex.act.regNum);
oi.act.rgcReg = zeros(ex.rgc.num,ex.act.regNum);
oi.act.denom = 0;

end

function [vin] = makeVin()
%%Make default instructions for script
vin.getExOnly = 0;
vin.run.defineExperimentalVariables = 1;
vin.run.defineOtherInformation = 1;
vin.run.makeTissue = 1;
vin.run.runModel = 1;
vin.run.defineExperimentalVariables = 1;
vin.run.saveWorkSpace = 1;
vin.run.plotTissue = 1;

end

function [ex oi fields rgcs tcrs juncs syn] = makeTissue(ex,oi)

%% Make tissue

disp('making tissue')
[fields] = makeField(ex,oi);
[oi rgcs] = makeRGCs(ex, oi,fields);
[oi tcrs] = makeTCRs(ex,oi,fields);
[syn] = makeSyn(ex,oi);
[juncs] = makeJuncs(ex,oi);

disp('intrinsic cell growth')
[oi tcrs] = growTCRs(ex,oi,fields,tcrs);
[oi rgcs fields] = growRGCs(ex,oi,fields,rgcs,tcrs);

disp('refreshing fields')
[fields] = refreshFields(ex,oi,fields,tcrs,rgcs);

%% Precalculate relationships
oi.rgc.cbXNorm = oi.rgc.cbX/ex.retina.radiusUse;
oi.rgc.cbYNorm = oi.rgc.cbY/ex.retina.radiusUse;
oi.rgc.targYNorm = oi.rgc.targY/ex.field.radius;
oi.rgc.targXNorm = oi.rgc.targX/ex.field.radius;
oi.tcr.xNorm = oi.tcr.x/ex.field.radius;
oi.tcr.yNorm = oi.tcr.y/ex.field.radius;

sumSquare = (oi.rgc.cbXNorm-oi.rgc.cbXNorm').^2 + (oi.rgc.cbYNorm-oi.rgc.cbYNorm').^2;
oi.rgc.cb2cb  = sumSquare;
oi.rgc.cb2cb(sumSquare~=0) = sqrt(sumSquare(sumSquare~=0));

sumSquare = (oi.tcr.xNorm-oi.tcr.xNorm').^2 + (oi.tcr.yNorm-oi.tcr.yNorm').^2;
oi.tcr.cb2cb  = sumSquare;
oi.tcr.cb2cb(sumSquare~=0) = sqrt(sumSquare(sumSquare~=0));
oi.tcr.rf2rf = sumSquare * 0;
oi.tcr.useGraph = logical(sumSquare * 0);
[y x] = find(oi.tcr.useGraph==0);
oi.tcr.useGraph(y<x) = 1;


%%Asigning Retina field position ID to rgcs
oi.rgc.upScaledX = (oi.rgc.cbX + fields.ret.uShift)*ex.retina.upScale;
oi.rgc.upScaledY = (oi.rgc.cbY + fields.ret.uShift)*ex.retina.upScale;
oi.rgc.localScaledInd = sub2ind(size(fields.ret.locActive),...
    round(oi.rgc.upScaledY),round(oi.rgc.upScaledX));



end

function [modelResult] = runModel(ex,oi,dat,fields,rgcs,tcrs,juncs,syn)
%% run model

showFields(ex,oi,fields,syn);


%%Restart growth of RGC tips
[oi rgcs] = reviveTips(ex,oi,rgcs);

oi.display.plotCellID = 0;
for r = 1:oi.reps

    %%Parse timing
    oi.r = r;
    oi.timing.phase = oi.timing.repPhase(r);
    oi.timing.rgcGrowthPhase = sum([1 2]==oi.timing.phase);
    oi.timing.rgcSynapticRemodelingPhase = oi.timing.phase==2;
    dat.repTime(r) = datenum(clock);

    %%Change synapses
    if oi.timing.rgcSynapticRemodelingPhase
        syn.r2t = growSynapses(syn.r2t,ex.syn.r2t);
        syn.r2t = driftSynapse(syn.r2t,ex.syn.r2t);
        syn.r2t = eliminateSynapse(syn.r2t,ex.syn.r2t);
    end

    %%Wave retina
    [oi fields] = retWave(ex,oi,fields,rgcs);

    %%Drift junction strength
    juncs.r2t = driftJuncs(juncs.r2t, syn.r2t, ex.junc.r2t);

    %%Slow global fixes
    if mod(r,100) == 0
        [fields] = refreshFields(ex,oi,fields,tcrs,rgcs);
    end

    %%Run each RGC growth, junction formation, resource distribution  %%%%%%%%%%%
    [oi rgcs tcrs fields juncs syn] = runRGCs(ex,oi,fields,rgcs,tcrs,juncs,syn);

    %%Transmit
    if ~isempty(syn.r2t.pre)
        [oi syn] = transmit(ex,oi,syn);
    end

    %%Run each TCR growth, signal integration, junction formation, resource distribution   %%%%%%%%%%%
    [oi rgcs tcrs fields juncs syn] = runTCRs(ex,oi,fields,rgcs,tcrs,juncs,syn);

    %%Fire
    oi = firePost(ex,oi,syn);

    %%Calculate success
    syn = calculateSynapseSuccess(ex,oi,syn);
    [oi,syn] = makeCon(ex,oi,syn);


    %%Collect data
    dat.numSyn(r) = sum(syn.r2t.exists);
    dat.numJunc(r) = sum(juncs.r2t.exists);
    if ~mod(r-1,ex.data.collectFrequency)
        dat.c = dat.c+1;
        dat.collectR(dat.c) = r;
        [oi dat] = measureMapping(ex,oi,fields,rgcs,tcrs,syn,dat);
    end

    %%Display
    displayRun(ex,oi,fields,rgcs,tcrs,juncs,syn,dat);

end

%%Finished running model
modelResult = finishedRunning(ex,oi,fields,rgcs,tcrs,syn,juncs,dat);

end

function   displayRun(ex,oi,fields,rgcs,tcrs,juncs,syn,dat);

r = oi.r;
%-Show report
if ~(mod(r-1,ex.display.reportFrequency ))
    if r>20
        times = dat.repTime(r-19:r)-dat.repTime(r-20:r-1);
        perMinute = 1/(mean(times)*24*60);
        disp(sprintf('running %0.0f itterations per minute',perMinute))
    end
    checkForErrors(ex,oi,fields,rgcs,tcrs,juncs,syn)
    drawnow
    oi = showText(ex,oi)
end
%-Show fields
if ~(mod(r-1,ex.display.showFieldFrequency))
    showFields(ex,oi,fields,syn)
    title(oi.display.axLGN2,sprintf('dLGN (width x depth) rep %d',r))
    if ex.display.plotCell
        if ex.display.plotCellCycle
            oi.display.plotCellID = oi.display.plotCellID+1;
        end
        skel = rgcs(mod(oi.display.plotCellID,ex.rgc.num)+1).skel;
        plotCell(ex,oi,fields,syn,skel,skel.synTroph);
        plotTCR(ex,oi,fields,syn,tcrs(mod(oi.display.plotCellID,ex.tcr.num)+1).skel);
    end
    drawnow
end
title(oi.display.axLGN,sprintf('dLGN (width x length) rep %d',r))
drawnow
%-Show Waves
if ~(mod(r-1,ex.data.showWaveFrequency))
    showWave(ex,oi,fields)
    title(oi.display.axRetina,sprintf('retinal activity. time = %d',r));
end
%-Plot data
if ~(mod(r-1,ex.display.plotFrequency))
    plotMapping(ex,oi,dat,syn,fields)
    plotSynStrength(ex,oi,syn.r2t);
    plotMatch(ex,oi)
    showCon(ex,oi,syn)
    drawnow
end
end

function  oi = firePost(ex,oi,syn);

oi.tcr.act = oi.tcr.pol > oi.tcr.thresh;
oi.tcr.pol(oi.tcr.act>0) = 0; % currently doesnt matter.
oi.act.rgcReg = cat(2,oi.rgc.act,oi.act.rgcReg(:,1:end-1));
oi.act.tcrReg = cat(2,oi.tcr.act,oi.act.tcrReg(:,1:end-1));

%%Adjust Thresholds
oi.tcr.actHist = oi.tcr.actHist * ex.tcr.memAct + (1 - ex.tcr.memAct) * oi.tcr.act;
adjustThreshold = ex.tcr.threshAdjust - 2 * (oi.tcr.actHist > ex.tcr.actTarget) * ex.tcr.threshAdjust;
oi.tcr.thresh = oi.tcr.thresh - adjustThreshold;
oi.tcr.thresh(oi.tcr.thresh<0) = 0;

end

function   [syn] = calculateSynapseSuccess(ex,oi,syn);

fire = oi.rgc.act(syn.r2t.pre);
postActive = oi.tcr.act(syn.r2t.post);
miss = fire & ~postActive;
hit = fire & postActive;
syn.r2t.success = (syn.r2t.success * ex.syn.r2t.synSuccessFade) + hit - miss;
syn.r2t.preResources(fire>0) = syn.r2t.preResources(fire>0) - syn.r2t.weight(fire>0) * ex.rgc.synFireLoss; %subtract fraction of weight from resources when synapse fires

end

function [oi syn] = transmit(ex,oi,syn);

[oi,syn] = makeCon(ex,oi,syn);
fire = oi.rgc.act(syn.r2t.pre);
availableRelease = min(syn.r2t.weight, syn.r2t.preResources / ex.rgc.synFireLoss); % compare how much it would like to fire to available resources
release = fire .* availableRelease;
syn.r2t.conR = syn.r2t.conR * 0;
syn.r2t.conR(syn.r2t.cInd(syn.r2t.exists)) = release(syn.r2t.exists);

end

function  [s] = growSynapses(s,param);

canGrow = 1-s.preStrength; % how much distance to cap
canGrow = min(canGrow,s.preResources); % limited by available resources
canGrow = min(canGrow,param.growthRate); % limited by max growth rate
s.preStrength = s.preStrength + canGrow; % Add growth to synapse
s.preResources = s.preResources - canGrow; % subtract growth from resources

canGrow = 1-s.postStrength; % how much distance to cap
canGrow = min(canGrow,s.postStrength); % limited by available resources
canGrow = min(canGrow,param.growthRate); % limited by max growth rate
s.postStrength = s.postStrength + canGrow; % Add growth to synapse
s.postResources = s.postResources - canGrow; % subtract growth from resources

s.weight = s.preStrength .* s.postStrength; %Synapse weight is product of pre and post


end

function [j] = driftJuncs(j,s,param);

j.strength = j.strength - param.strengthDrift;
j.strength(j.strength<0) = 0;
synJuncIDs = s.juncID(s.exists);
j.strength(synJuncIDs) = 1;

end

function [s] = driftSynapse(s,param);

s.preResources = s.preResources - param.resourceLoss;
s.postResources = s.postResources - param.resourceLoss;
s.preStrength = s.preStrength + randn(length(s.exists),1) * param.driftRate;
s.preStrength(s.preStrength>1) = 1;
s.preStrength(s.preStrength<0) = 0;
s.postStrength = s.postStrength + randn(length(s.exists),1) * param.driftRate;
s.postStrength(s.postStrength>1) = 1;
s.postStrength(s.postStrength<0) = 0;
end

function [s] = eliminateSynapse(s,param);

s.age = s.age + 1;
oldEnough = s.age >= param.minAgeEliminate;
tooOld = s.age > param.maxAge;
tooWeak = s.weight <= param.maxWeightElimiate;
tooHungry = (s.preResources <= param.maxResourceEliminate) | ...
    (s.postResources <= param.maxResourceEliminate);
badLuck = rand(length(s.exists),1) <= param.probToEliminate;
flagForRemoval = (tooWeak | tooHungry | tooOld);
removeSyn = find(badLuck & oldEnough & flagForRemoval);
s.exists(removeSyn) = 0;
end

function [oi rgcs tcrs fields juncs syn] = runRGCs(ex,oi,fields,rgcs,tcrs,juncs,syn)

bD = ex.rgc.branchDeviation;
step = ex.rgc.step;

for i = 1:ex.rgc.num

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
    if oi.timing.rgcSynapticRemodelingPhase

        %%Calculate synapse success
        synIDs = find((syn.r2t.pre == rgcs(i).skel.id) & (syn.r2t.exists)); % Find synapses of RGC
        success = syn.r2t.success(synIDs,:); % Pull success rate
        [sortSuc idxSuc] = sort(success,'ascend'); % Rank synapses by success rate
        scaleSuc = idxSuc/length(idxSuc); %ranks become zero to one
        scaleSuc = (ones(size(scaleSuc)) * (1 - ex.rgc.weightRank)) + ...
            (scaleSuc * ex.rgc.weightRank); % Mix success rate with even distribution according to how much rank should be weighted
        scaleSuc = scaleSuc/sum(scaleSuc);% ranks sum to 1

        %%Spread resource
        res = rgcs(i).skel.res;
        res(1) = res(1) + ex.rgc.synResourcePerItt;
        rgcs(i).skel.synTroph = rgcs(i).skel.synTroph + rand(size(rgcs(i).skel.synTroph)) * ex.shift.synTroph.noise; %add noise
        res = moveUpDown(rgcs(i).skel,ex.shift.synResources,res,rgcs(i).skel.synTroph);
        res(res>(ex.shift.synResources.cap)) = ex.shift.synResources.cap; %%!Replace with moveUpDown cap
        res(res<0) = 0; %%!Replace min

        %%Spread synaptic trophic signal
        if ~isempty(synIDs)
            jIDs = syn.r2t.juncID(synIDs);
            synNodes = juncs.r2t.node1(jIDs);
            rgcs(i).skel.synTroph(synNodes) = rgcs(i).skel.synTroph(synNodes) + scaleSuc; %add success signal to skeleton
            [rgcs(i).skel.synTroph] = moveUpDown(rgcs(i).skel,ex.shift.synTroph,rgcs(i).skel.synTroph);
            rgcs(i).skel.synTroph(1) = 0; %destroy signal at root.

            %%Pull synaptic resources from skeleton
            resNeeded = ex.syn.r2t.resourceCap - syn.r2t.preResources(synIDs);
            nodeRes = res(synNodes);
            pullRes = nodeRes * ex.rgc.pullResFrac;
            pullRes = min(pullRes,resNeeded);
            syn.r2t.preResources(synIDs) = syn.r2t.preResources(synIDs) + pullRes;
            res(synNodes) = res(synNodes) - pullRes;
        end

        rgcs(i).skel.res = res; %return res

    end

    %%Get growth info
    oldT = rgcs(i).skel.gro;
    stillExists = rgcs(i).skel.exists(oldT)>0;%filter out dead nodes
    oldT = oldT(stillExists);
    %%-drift growth
    vecs = rgcs(i).skel.vecs(stillExists,:);
    rgcs(i).skel.vecs = normVec(vecs + ...
        randn(size(vecs)) .* repmat(oi.ut.aspect,[size(vecs,1) 1])...
        * ex.rgc.growDeviation,ex.rgc.step);

    %%Extension of new sprout from branch
    if oi.timing.rgcGrowthPhase
        if rand < ex.rgc.sproutFrequency
            [rgcs(i).skel oldT] = sproutSkel(ex.rgc,oi,rgcs(i).skel,oldT);
        end
    end

    %%If growing tips
    if ~isempty(oldT) %for each old tip, create a new tip that is part of skeleton

        %%Branch
        if rand < ex.rgc.branchFrequency
            [rgcs(i).skel oldT] = branchTip(ex,oi,rgcs(i).skel,oldT);
        end

        %%Grow
        newT = findSlots(rgcs(i).skel.exists,length(oldT));
        rgcs(i).skel = groCel(ex,oi,rgcs(i).skel,oldT,newT);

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
                [juncs jID fields] = addJunc(ex,oi,rgcs(i).skel,juncs,cNode,other,fields);
                rgcs(i).skel.junc(cNode) = jID;
                rgcs(i).skel.stable(cNode) = 1;
            end

        end


        %%Stop growing newT
        if oi.timing.rgcGrowthPhase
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
        else
            stopGrowing = newT*0+1;
        end

        %disp(sprintf('%d of %d tips stopped growing',sum(stopGrowing),length(stopGrowing)));

        rgcs(i).skel.vecs = rgcs(i).skel.vecs(~stopGrowing,:);
        rgcs(i).skel.gro = newT(~stopGrowing); %Store surviving tips for next round

        %%Convert junc to syn
        if oi.timing.rgcGrowthPhase
            if rand < ex.junc.r2t.convertToSyn % frequency RGC decides to turn junction into synapse
                options = find(juncs.r2t.exists & (juncs.r2t.cell1 == rgcs(i).skel.id)); %potential synapses
                if ~isempty(options)
                    jID = options(ceil(rand * length(options))); %pick a junction
                    [juncs syn] = addSyn(ex,oi,juncs,syn,jID); %add synapse to junction
                end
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

end

function [oi rgcs tcrs fields juncs syn] = runTCRs(ex,oi,fields,rgcs,tcrs,juncs,syn)

for i = 1:ex.tcr.num

    %%Synaptic release onto tcr skeleton
    release = syn.r2t.conR(:,i);
    rID = find(release>0);
    if ~isempty(rID)
        jIDs = syn.r2t.juncID(rID);
        postNodes = juncs.r2t.node2(jIDs);
        tcrs(i).skel.pol(postNodes) = tcrs(i).skel.pol(postNodes) + 1;
    end
    [tcrs(i).skel.postSig] = moveUpDown(tcrs(i).skel,ex.shift.postSig,tcrs(i).skel.postSig);

    decay = exp(-tcrs(i).skel.steps/ex.tcr.lengthConstant);
    sumPol = sum(tcrs(i).skel.pol .* decay);
    tcrs(i).skel.pol = tcrs(i).skel.pol * exp(-1/ex.tcr.timeConstant);
    oi.tcr.pol(i) = sumPol + randn/10; %Copy root node polarity to oi.tcr.pol with some noise

    %%Distribute resources to synapses
    if oi.timing.rgcSynapticRemodelingPhase

        %%Calculate synapse success
        synIDs = find((syn.r2t.post == tcrs(i).skel.id) & (syn.r2t.exists)); % Find synapses of RGC
        success = syn.r2t.success(synIDs,:); % Pull success rate
        [sortSuc idxSuc] = sort(success,'ascend'); % Rank synapses by success rate
        scaleSuc = idxSuc/length(idxSuc); %ranks become zero to one
        scaleSuc = (ones(size(scaleSuc)) * (1 - ex.tcr.weightRank)) + ...
            (scaleSuc * ex.tcr.weightRank); % Mix success rate with even distribution according to how much rank should be weighted
        scaleSuc = scaleSuc/sum(scaleSuc);% ranks sum to 1

        %%Spread resource
        res = tcrs(i).skel.res;
        res(1) = res(1) + ex.tcr.synResourcePerItt;
        tcrs(i).skel.synTroph = tcrs(i).skel.synTroph + rand(size(tcrs(i).skel.synTroph)) * ex.shift.synTroph.noise; %add noise
        res = moveUpDown(tcrs(i).skel,ex.shift.synResources,res,tcrs(i).skel.synTroph);
        res(res>ex.shift.synResources.cap) = ex.shift.synResources.cap; %%!Replace with moveUpDown cap

        %%Spread synaptic trophic signal
        if ~isempty(synIDs)
            jIDs = syn.r2t.juncID(synIDs);
            synNodes = juncs.r2t.node2(jIDs);
            tcrs(i).skel.synTroph(synNodes) = tcrs(i).skel.synTroph(synNodes) + scaleSuc; %add success signal to skeleton
            [tcrs(i).skel.synTroph] = moveUpDown(tcrs(i).skel,ex.shift.synTroph,tcrs(i).skel.synTroph);
            tcrs(i).skel.synTroph(1) = 0; %destroy signal at root.

            %%Pull synaptic resources from skeleton
            resNeeded = ex.syn.r2t.resourceCap - syn.r2t.postResources(synIDs);
            nodeRes = res(synNodes);
            pullRes = nodeRes * ex.tcr.pullResFrac;
            pullRes = min(pullRes,resNeeded);
            syn.r2t.postResources(synIDs) = syn.r2t.postResources(synIDs) + pullRes;
            res(synNodes) = res(synNodes) - pullRes;
        end

        tcrs(i).skel.res = res; %return res

    end



end

end

function [res] = moveUpDown(skel,param,res,sig)
%%Move resources (res) along skeleton according to signal (sig)
%%Rate of upstream (shiftUp) and downstream (shiftDown) shift is
%%independent

if exist('sig','var')
    useSig = 1;
else
    useSig = 0;
end

%%Get relationships bewteen nodes and parents
alive = find(skel.exists);
upStream = skel.p(alive);
upStream(1) = 1;
upChild = skel.children(upStream);
[uniqueUp uIdx ] = unique(upStream);
maxUp = max(upStream); %need for accumarray

%%Decide how to wieght downstream children
weight = 1./(upChild);
if useSig %modify Weight with signal
    liveSig = sig(alive);
    maxUp = max(upStream);
    upSees = zeros(maxUp,1);
    upSees = upSees + accumarray(upStream(2:end),liveSig(2:end)); %pool upstream signal
    liveSees = upSees(upStream);
    liveSigFrac = liveSig./liveSees;
    weight(~isnan(liveSigFrac)) = liveSigFrac(~isnan(liveSigFrac));
end

%%Repeat shifting res
for i = 1 : param.reps

    %%Get current values
    liveRes = res(alive);
    upRes = res(upStream);
    uniqueUpRes = upRes(uIdx);

    %%Shift resources
    fromUp = res*0;
    fromDown = fromUp;
    toUp = fromUp;
    toDown = fromUp;
    if param.shiftDown
        fromUp(uniqueUp) = uniqueUpRes * param.shiftDown; % take from upstream to give to downstream
        toDown(alive(2:end)) = (upRes(2:end) .* weight(2:end) * param.shiftDown);% give to downstream
    end
    if param.shiftUp
        fromDown(alive) = (liveRes * param.shiftUp); %take from downstream to give to upstream
        toUp(1:maxUp) = accumarray(upStream,liveRes  * param.shiftUp); %give to upstream from downstream
    end
    res = res + toUp + toDown - fromUp - fromDown;

    %%Fade res
    res = res * param.fade;

end


end

function [skel oldT] = sproutSkel(param,oi,skel,oldT)

options = find(skel.exists); %Find all nodes that exist
pick = options(ceil(rand * (length(options)-1))+1);
oldNumTips = length(oldT);
oldT(oldNumTips+1) = pick;
pos2 = skel.pos(pick,:);
pos1 = skel.pos(skel.p(pick),:);
vec = pos2-pos1;
changeVec = normVec(randn(1,3).*  oi.ut.aspect, param.step) * param.branchDeviation + vec * (1-param.branchDeviation);
skel.vecs(oldNumTips+1,:) = normVec(vec - changeVec,param.step);
skel.stable(pick) = 1; %% stabilize branch point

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
skel.res = skel.res(keep,1);
skel.synTroph = skel.synTroph(keep,1);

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

function  [oi rgcs fields] = makeRGCs(ex, oi,fields);


%% Make RGC cell bodies
if strcmp(ex.rgc.cb.distribution,'even')
    num = ex.rgc.num;
    [y x d] = dispersePoints(200,1,num,oi.display.axRetina);
    y = y * ex.retina.radiusUse/200;
    x = x * ex.retina.radiusUse/200;
    ang = atan2(y,x);;
    ecc = sqrt(y.^2 + x.^2) / ex.retina.radiusUse;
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
    xF = round(rgcs(i).cb.x + fields.ret.uShift);
    yF = round(rgcs(i).cb.y + fields.ret.uShift);
    oi.rgc.colorSpace(i,:) = fields.ret.colorSpace(yF,xF,:);
    oi.rgc.cbX(i,1) = rgcs(i).cb.x;
    oi.rgc.cbY(i,1) = rgcs(i).cb.y;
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

%% Add targeting error

for i = 1:num
    x = rgcs(i).ax.start.x;
    y = rgcs(i).ax.start.y;
    x = x + randn * ex.field.radius * ex.targeting.std;
    y = y + randn * ex.field.radius * ex.targeting.std;
    dist = sqrt(y^2+x^2);
    if dist>(ex.field.radius-1)
        x = x * (ex.field.radius-1)/dist;
        y = y * (ex.field.radius-1)/dist;
    end
    rgcs(i).ax.start.x = x;
    rgcs(i).ax.start.y = y;
    oi.rgc.targY(i,1) = y;
    oi.rgc.targX(i,1) = x;
end



%% Start skeleton
%-Make root
for i = 1:num
    rgcs(i).skel = oi.skel;
    rgcs(i).skel.id = i;
    rgcs(i).skel.pos(1,:) = [-1 * ex.field.radius rgcs(i).ax.start.x rgcs(i).ax.start.d];
end

%-make target
for i = 1:num
    if ex.targeting.buildShaft
        difY = rgcs(i).ax.start.y - rgcs(i).skel.pos(1,1);
        difY = difY + ex.field.radius/2;
        difY(difY>(ex.field.radius*2)) = (ex.field.radius*2);
        ySteps = fliplr([difY:-ex.rgc.step:ex.rgc.step])';
        L = length(ySteps);
        newT = [2:L+1]';
        pos = rgcs(i).skel.pos(1,:);
        rgcs(i).skel.pos(newT,:) = [ySteps + pos(1) ySteps*0 + pos(2) ySteps*0 + pos(3)];
        rgcs(i).skel.steps(newT,1) = 1; %Shaft doesent count against max steps
        rgcs(i).skel.p(newT,1)  = newT-1;
        rgcs(i).skel.gro = newT(end);
        rgcs(i).skel.vecs = [0 0 0];
        rgcs(i).skel.stable(newT,1)  = 1;
        rgcs(i).skel.exists(newT,1)  = 1;
        rgcs(i).skel.junc(newT,1)  = 0;
        rgcs(i).skel.children(newT,1)  = 1;
        rgcs(i).skel.children(1,1)  = 1;
        rgcs(i).skel.children(newT(end),1)  = 0; %tip
        rgcs(i).skel.locked(newT,1) = 0;
        rgcs(i).skel.locked(2,1) = 1;
        rgcs(i).skel.res(newT,1) = 0;
        rgcs(i).skel.synTroph(newT,1) = 0;
        rgcs(i).skel.pol(newT,1) = 0;
        rgcs(i).skel.postSig(newT,1) = 0;
    else
        rgcs(i).skel.pos(2,:) = [rgcs(i).ax.start.y rgcs(i).ax.start.x rgcs(i).ax.start.d];
        rgcs(i).skel.steps(2,1) = 1;
        rgcs(i).skel.p(2,1) = 1;
        rgcs(i).skel.gro = 2;
        rgcs(i).skel.vecs = [0 0 0];
        rgcs(i).skel.stable(2,1) = 1;
        rgcs(i).skel.exists(2,1) = 1;
        rgcs(i).skel.junc(2,1) = 0;
        rgcs(i).skel.children = [1;0];
        rgcs(i).skel.exists(2,1) = 1;
        rgcs(i).skel.locked(2,1) = 1;
        rgcs(i).skel.res(2,1) = 0;
        rgcs(i).skel.synTroph(2,1) = 0;
        rgcs(i).skel.pol(2,1) = 0;
        rgcs(i).skel.postSig(2,1) = 0;
    end
end

end

function [oi tcrs] = makeTCRs(ex,oi,fields)


%% Make TCR cell bodies
if strcmp(ex.tcr.cb.distribution,'even')
    num = ex.tcr.num;
    [y x d] = dispersePoints(ex.field.radius,ex.field.depth,num,oi.display.axRetina);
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
    tcrs(i).skel = oi.skel;
    tcrs(i).skel.id = i;
    tcrs(i).skel.pos(1,:) = [tcrs(i).dend.start.y tcrs(i).dend.start.x tcrs(i).dend.start.d];
end

end

function [skel] = addNode(skel)




end

function [y,x,z] =  dispersePoints(radR,depthR,num,ax)


buf = 1/(num+1)^(1/3)/2;

rad =  radR - radR * 2 * buf;
depth = depthR - depthR * 2 * buf;

set(ax,'nextplot','replace')

if ~exist('buf','var');
    buf = 10;
end

%% Move away from nearest
y = rand(num,1)*rad*2-rad;
x = rand(num,1)*rad*2-rad;
z = rand(num,1) * depth;
pos = [y x z];
selfInd = sub2ind([num num],[1:num],[1:num]);
reps = rad ;
loc = rad/sqrt(num)*4;
for m = 1:reps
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
    pos = pos + normVec(pushVecs,step);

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
        scatter3(ax,pos(:,1),pos(:,2),pos(:,3))
        axis(ax,'equal')
        view(ax,90,90)
        ylim(ax,[-rad*2 rad*2])
        xlim(ax,[-rad*2 rad*2])
        zlim(ax,[-depth depth*2])
        drawnow
    end

end

%%Check pos
rDists = sqrt(pos(:,1).^2 + pos(:,2).^2);
tooFar = find(rDists>rad);
if ~isempty(tooFar)
    pos(tooFar,1:2) = pos(tooFar,1:2) .* rad/[rDists(tooFar) rDists(tooFar)];
end
pos(pos(:,3)<0,3) = 0;
pos(pos(:,3)>depth,3) = depth;

%%Sort positions
sPos = pos-min(pos(:));
maxSub = max(sPos(:));
ind = sPos(:,1) * maxSub^2 + sPos(:,2) * maxSub + sPos(:,3);
[a idx] = sort(ind,'descend');
x = pos(idx,2);
y = pos(idx,1);
z = pos(idx,3) + depth * buf;

set(ax,'nextplot','add')

end

function [modelResult] =  finishedRunning(ex,oi,fields,rgcs,tcrs,syn,juncs,dat);

global modelResult

modelResult.ex = ex;
modelResult.oi = oi;
modelResult.fields = fields;
modelResult.rgcs = rgcs;
modelResult.tcrs = tcrs;
modelResult.syn = syn;
modelResult.dat = dat;
modelResult.juncs = juncs;

end

function  plotTissue(ex,oi,rgcs,tcrs,syn,juncs)

showSkel = 0;

fig = figure;
ax = subplot(1,1,1);
set(ax,'NextPlot','add')
for i = 1:length(tcrs)
    cel = tcrs(i);
    exists = cel.skel.exists;
    scatter3(ax, cel.cb.x, cel.cb.y,cel.cb.d,20,'o','MarkerFaceColor',[0 0 1],'MarkerEdgeColor',[0 0 0]);
    scatter3(ax,cel.skel.pos(exists,2),cel.skel.pos(exists,1),cel.skel.pos(exists,3),...
        2,'o','markerfacealpha',.6,'markerfacecolor',[0 0 1],'markeredgecolor','none');
    if showSkel
        pos = formatSkelFor3DPlot(cel.skel);
        plot3(pos(:,:,2),pos(:,:,1),pos(:,:,3),'color',[0 0 .5])
    end
end

for i = 1:length(rgcs)
    skel = rgcs(i).skel;
    rgcScat(i) = scatter3(ax,skel.pos(skel.exists,2),skel.pos(skel.exists,1),skel.pos(skel.exists,3),...
        2,'o','markerfacealpha',.6,'markerfacecolor',[0 1 0],'markeredgecolor','none');
    if showSkel
        pos = formatSkelFor3DPlot(skel);
        plot3(pos(:,:,2),pos(:,:,1),pos(:,:,3),'color',[0 .5 0])
    end
end

jIDs = syn.r2t.juncID(syn.r2t.exists);
if ~isempty(jIDs)
    sPos = juncs.r2t.pos(jIDs,:);
    scatter3(ax,sPos(:,2),sPos(:,1),sPos(:,3),...
        8,'o','markerfacealpha',.6,'markerfacecolor',[1 0 0],'markeredgecolor','none');
end

axis(ax,'equal')
set(ax,'clipping','off')
axis(ax,'off')
set(fig,'color',[0 0 0])
xlim(ax,[ex.field.radius * -1 ex.field.radius]);
ylim(ax,[ex.field.radius * -1 ex.field.radius]);
drawnow

if 1
    for i = 1:ex.rgc.num
        rgcScat(i).MarkerFaceColor = [1 0 1];
        pause(.5)
        rgcScat(i).MarkerFaceColor = [0 1 0];
    end
end

end

function [pos] = formatSkelFor3DPlot(skel)

exists = find(skel.exists(2:end))+1;
pos2 = skel.pos(exists,:);
pos1 = skel.pos(skel.p(exists),:);

pos = zeros(2,size(pos1,1),3);
pos(1,:,:) = pos1;
pos(2,:,:) = pos2;
%plot3(pos(:,:,2),pos(:,:,1),pos(:,:,3))

end

function plotCell(ex,oi,fields,syn,skel,sig)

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
%scatter(ax,pos(2,2),pos(2,1),100,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',nodeCol);
scatter(ax,pos(alive,2),pos(alive,1),2,'o','markeredgecolor','none','MarkerFaceColor',nodeCol);
scatter(ax,pos(alive & (skel.junc>0),2),pos(alive & (skel.junc>0),1),3,'o','markeredgecolor','none','markerfacecolor', [0 1 1]);

if sum(syn.r2t.exists)
    useS = syn.r2t.exists & ( syn.r2t.pre==skel.id);
    inds = syn.r2t.vInd(useS );
    [y x z] = ind2sub(fields.size,inds);
    scatter(ax,x,y,6,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',[1 0 0]);
end

if ex.display.plotSynTroph
    showSig = alive & (skel.synTroph>0);
    markerSize = skel.synTroph(showSig) * 10;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotSynResources
    showSig = alive & (skel.res>0);
    markerSize = skel.res(showSig) * 100/ex.tcr.synResourcePerItt;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end


end

function plotTCR(ex,oi,fields,syn,skel)

if oi.tcr.act(skel.id)
    nodeCol = [1 0 1];
else
    nodeCol = [0 0 1];
end

%%Plot XY
ax = oi.display.axLGN;
pos = skel.pos(:,1:2);
pos = pos + fields.rShift;
alive = skel.exists>0;
scatter(ax,pos(2,2),pos(2,1),100,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',nodeCol);
scatter(ax,pos(alive,2),pos(alive,1),2,'o','markeredgecolor','none','MarkerFaceColor',nodeCol);
scatter(ax,pos(alive & (skel.junc>0),2),pos(alive & (skel.junc>0),1),3,'o','markeredgecolor','none','markerfacecolor', [0 1 1]);

if sum(syn.r2t.exists)
    useS = syn.r2t.exists & ( syn.r2t.post==skel.id);
    inds = syn.r2t.vInd(useS);
    [y x z] = ind2sub(fields.size,inds);
    scatter(ax,x,y,6,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',[1 0 0]);
end




if ex.display.plotPolarity
    showSig = alive & (skel.postSig>0);
    markerSize = skel.postSig(showSig) * 20;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 1 0],'MarkerEdgeColor','none')
end

if ex.display.plotSynTroph
    showSig = alive & (skel.synTroph>0);
    markerSize = skel.synTroph(showSig) * 20;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotSynResources
    showSig = alive & (skel.res>0);
    markerSize = skel.res(showSig) * 100/ex.rgc.synResourcePerItt;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[0 .5 1],'MarkerEdgeColor','none')
end


end

function  [oi tcrs] = growTCRs(ex,oi,fields,tcrs)

numPrimaries = ex.tcr.numPrimaries;
step = ex.tcr.step;
bD = ex.tcr.branchDeviation;

for i = 1:length(tcrs)


    %% Make primaries
    gro = [2:numPrimaries+1];
    oldT = ones(numPrimaries,1);
    vecs = normVec(randn(numPrimaries,3),step);

    tcrs(i).skel.gro = gro;
    tcrs(i).skel.vecs = vecs;

    newT = findSlots(tcrs(i).skel.exists,length(oldT));
    tcrs(i).skel = groCel(ex,oi,tcrs(i).skel,oldT,newT);
    tcrs(i).skel.stable(:) = 1; %Stabalize all primaries
    tcrs(i).skel.locked(:) = 1;

    while  size(tcrs(i).skel.pos,1) < ex.tcr.targetSize %% grow more if less than target

        oldT = tcrs(i).skel.gro;

        if isempty(oldT)
            [tcrs(i).skel oldT] = sproutSkel(ex.tcr,oi,tcrs(i).skel,[]);
        end

        %%Drift Growth
        vecs = tcrs(i).skel.vecs;
        tcrs(i).skel.vecs = normVec(vecs + ...
            randn(size(vecs)) .* repmat(oi.ut.aspect,[size(vecs,1) 1])...
            * ex.tcr.growDeviation,ex.tcr.step);

        %%Branch
        if rand < ex.tcr.branchFrequency
            [tcrs(i).skel oldT ] = branchTip(ex,oi,tcrs(i).skel,oldT);
        end

        %%Sprout
        if rand < ex.tcr.sproutFrequency
            [tcrs(i).skel oldT] = sproutSkel(ex.tcr,oi,tcrs(i).skel,oldT);
        end

        %%Grow
        newT = findSlots(tcrs(i).skel.exists,length(oldT));
        tcrs(i).skel = groCel(ex,oi,tcrs(i).skel,oldT,newT);

        %%Stop growing
        dists = sqrt(sum(tcrs(i).skel.pos(newT,1:2).^2,2));
        hitSides = dists > ex.field.radius;
        hitWall = (tcrs(i).skel.pos(newT,3)<0) | (tcrs(i).skel.pos(newT,3)> ex.field.depth) | hitSides;
        tooLong = tcrs(i).skel.steps(newT) > ex.tcr.maxSteps;
        stopGrowing = hitWall | tooLong;
        newT = newT(~stopGrowing);
        tcrs(i).skel.vecs = tcrs(i).skel.vecs(~stopGrowing,:);

        tcrs(i).skel.gro = newT;

    end

end

end

function [skel] = groCel(ex,oi,skel,oldT,newT)

oldT = oldT(:);
newT = newT(:);
vecs = skel.vecs;

for t = 1:length(oldT)
    skel.pos(newT(t),:) =  skel.pos(oldT(t),:) + vecs(t,:);
    skel.p(newT(t),1) = oldT(t);
    skel.children(oldT(t)) = skel.children(oldT(t)) +1;
    skel.steps(newT(t),1) = skel.steps(oldT(t))+1;
    skel.stable(newT(t),1) = 0;
    skel.children(newT(t),1) = 0;
    skel.exists(newT(t),1) = 1;
    skel.junc(newT(t),1) = 0;
    skel.locked(newT(t),1) = 0;
    skel.res(newT(t),1) = 0;
    skel.synTroph(newT(t),1) = 0;
    skel.pol(newT(t),1) = 0;
    skel.postSig(newT(t),1) = 0;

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

function   [skel oldT] = branchTip(ex,oi, skel,oldT);

bD = ex.rgc.branchDeviation;
pick = ceil(rand* length(oldT));
oldNumTips = length(oldT);

oldT(oldNumTips+1) = oldT(pick);

changeVec = normVec(randn(1,3).*oi.ut.aspect,ex.rgc.step) * bD + skel.vecs(pick,:) * (1-bD);
skel.vecs(pick,:) =  normVec(changeVec,ex.rgc.step);
skel.vecs(oldNumTips+1,:) = normVec(skel.vecs(pick,:) - changeVec,ex.rgc.step);
skel.stable(oldT(pick)) = 1;

end

function [oi rgcs fields] = growRGCs(ex,oi,fields,rgcs,tcrs)

step = ex.rgc.step;
for i = 1:length(rgcs)

    %% Grow tips

    bD = ex.tcr.branchDeviation;
    numPrimaries = 13;
    L = length(rgcs(i).skel.exists);
    oldT = ones(1,numPrimaries) * L;
    newT = findSlots(rgcs(i).skel.exists,numPrimaries);
    vecs = normVec(randn(numPrimaries,3),step);
    rgcs(i).skel.gro = oldT;
    rgcs(i).skel.vecs = vecs;

    rgcs(i).skel = groCel(ex,oi,rgcs(i).skel,oldT,newT);
    rgcs(i).skel.stable(:) = 1; %Stabalize all primaries
    rgcs(i).skel.locked(:) = 1;


    for r = 1:ex.rgc.growSteps

        oldT = rgcs(i).skel.gro;
        %rgcs(i).skel.vecs = normVec(rgcs(i).skel.vecs + randn(size(rgcs(i).skel.vecs)) * .1,ex.rgc.step);

        %%Branch
        if rand < ex.rgc.branchFrequency
            [rgcs(i).skel oldT ] = branchTip(ex,oi,rgcs(i).skel,oldT);
        end

        %%Grow
        newT = findSlots(rgcs(i).skel.exists,length(oldT));
        rgcs(i).skel = groCel(ex,oi,rgcs(i).skel,oldT,newT);

        %%Stop growing
        dists = sqrt(sum(rgcs(i).skel.pos(newT,1:2).^2,2));
        hitSides = dists > ex.field.radius;
        hitWall = (rgcs(i).skel.pos(newT,3)<0) | (rgcs(i).skel.pos(newT,3)> ex.field.depth) | hitSides;
        tooLong = rgcs(i).skel.steps(newT) > ex.rgc.maxSteps;
        stopGrowing = hitWall | tooLong;
        newT = newT(~stopGrowing);
        rgcs(i).skel.vecs = rgcs(i).skel.vecs(~stopGrowing,:);


        rgcs(i).skel.gro = newT;
    end


end


end

function  [oi rgcs] = reviveTips(ex,oi,rgcs)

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

function [fields] = makeField(ex, oi,fields)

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
rad = ex.retina.radiusFull;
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

%%Make local retinal
locBuf = 5;
fields.ret.localMask = zeros(rad* 2 + buf * 2 + 1,rad* 2 + buf * 2 + 1,1,'logical');
useBounds = round([size(ret,1)/2-ex.retina.radiusUse-locBuf size(ret,1)/2+ex.retina.radiusUse+locBuf ]);
fields.ret.localMask(useBounds(1):useBounds(2),useBounds(1):useBounds(2),:) = 1;
fields.ret.localActivity = zeros(diff(useBounds)+1,diff(useBounds)+1,1);
fields.ret.local = zeros(diff(useBounds)+1,diff(useBounds)+1);
fields.ret.uShift = round(size(fields.ret.local,1)/2);
fields.ret.locActive = imresize(fields.ret.local,ex.retina.upScale);
fields.ret.locHistory = fields.ret.locActive;

ex.ret.retinalActivityType = 'random'; % 'wave' 'random'
if strcmp(lower(ex.ret.retinalActivityType),'random')
    fields.ret.locActive = rand(size(fields.ret.locActive)) <= ex.rgc.actTarget;
    fields.ret.locHistory = round(rand(size(fields.ret.locHistory)) * ex.ret.refractory);
end


%%Make retina color space

I = fields.ret.local;
[y x] = find(I>-inf);

yP = y-fields.ret.uShift;
xP = x-fields.ret.uShift;
ang = atan2(yP,xP);
dists = sqrt(yP.^2 + xP.^2);

numColors = pi*2000;
cmap = hsv(ceil(numColors));
angC = round((ang + pi) * 1000);
angC(angC<1) = 1;
angC(angC>numColors) = numColors;

sat = dists/ex.retina.radiusUse; %saturation
sat(sat>1) = 1;

for c = 1:3;
    col = cmap(angC,c);
    I(:) = (col .* sat) + (1-sat);
    Ic(:,:,c) = I;
end
fields.ret.colorSpace = Ic;


end

function [fields] = refreshFields(ex,oi,fields,tcrs,rgcs)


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
    fields.rgc(round(inds)) = i;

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

function showFields(ex,oi,fields,syn)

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
xlim(oi.display.axLGN2,[1 fields.size(3)])
ylim(oi.display.axLGN2,[1 fields.size(2)])
image(oi.display.axLGN2,permute(uint8(sumCol),[2 1 3]));


end

function  [oi fields] = retWave(ex,oi,fields,rgcs)


if strcmp(lower(ex.ret.retinalActivityType),'random')

    %%Add history
    fields.ret.locHistory = fields.ret.locHistory + rand * 2; %incriment history with some randomness
    waiting = fields.ret.locHistory<ex.ret.refractory; % Set to wait if still in refractory period

    currentFrac = mean(fields.ret.locActive(:));
    fracDif = ex.rgc.actTarget - currentFrac;
    if fracDif>0
        inactiveInd = find((fields.ret.locActive==0) & ~waiting);
        startActive = inactiveInd(rand(size(inactiveInd))<=fracDif);
        fields.ret.locActive(startActive) = 1;
        fields.ret.locHistory(startActive) = 0;
    end

    %%Deactivate
    fields.ret.locActive(fields.ret.locHistory>ex.ret.burstLength) = 0;

else

    %%Add history
    fields.ret.history = fields.ret.history + 1;%rand * 2; %incriment history with some randomness
    waiting = fields.ret.history<ex.ret.refractory; % Set to wait if still in refractory period


    %aKern = fspecial('disk',ex.ret.spread);
    aKern = fspecial('gaussian',ex.ret.spread*3,ex.ret.spread);

    fields.ret.volt(waiting) = 0; % Set voltage of refractory points to 0

    %add voltage
    fields.ret.volt = fields.ret.volt + rand(size(fields.ret.volt)).^5  ;
    fields.ret.volt(fields.ret.volt<0) = 0;

    %%Spread activity
    fAct = imfilter(fields.ret.active,aKern);
    %fAct = rand(size(fAct)) .* fAct;
    fields.ret.volt = fields.ret.volt + fAct  * ex.ret.spreadMag;

    fields.ret.volt(~fields.ret.cells) = 0;

    %determine new active
    activate = find((fields.ret.volt> ex.ret.threshold) & (~waiting));



    %Activiate
    fields.ret.active(activate) = 1;
    fields.ret.volt(activate) = 0;
    fields.ret.history(activate) = 0;

    %%Deactivate
    fields.ret.active(fields.ret.history>ex.ret.burstLength) = 0;

    fields.ret.localActivity(:) = fields.ret.active(fields.ret.localMask);
    fields.ret.locActive = imresize(double(fields.ret.localActivity),...
        ex.retina.upScale,'bilinear');
    fields.ret.locActive = imfilter(fields.ret.locActive,...
        fspecial('gaussian',30,5),'circular')>0.5;
end


%%Activate RGCs
oi.rgc.pol = oi.rgc.pol * .5;
oi.rgc.pol = oi.rgc.pol + fields.ret.locActive(oi.rgc.localScaledInd);
oi.rgc.act = oi.rgc.pol > oi.rgc.thresh;


%%Adjust thresh
oi.rgc.actHist = oi.rgc.actHist * ex.rgc.memAct + (1 - ex.rgc.memAct) * oi.rgc.act;
adjustThreshold = ex.rgc.threshAdjust - 2 * (oi.rgc.actHist > ex.rgc.actTarget) * ex.rgc.threshAdjust;
oi.rgc.thresh = oi.rgc.thresh - adjustThreshold;
oi.rgc.thresh(oi.rgc.thresh<0) = 0;


% a = fields.ret.active * 1000;
% b = fields.ret.active * 0;
% b(oi.rgc.rgcInd) = 1000;
% image(uint8(cat(3,a,b,a)))


end

function showWave(ex,oi,fields)

cla(oi.display.axRetina)


retCol = fields.ret.locActive;
retCol = uint8(cat(3,retCol *300,retCol *100, retCol *10));
image(oi.display.axRetina,retCol )
fire = oi.rgc.act>0;
scatter(oi.display.axRetina, oi.rgc.upScaledX(~fire),oi.rgc.upScaledY(~fire),...
    10,'markerfacecolor',[0 .7 0],'markeredgecolor',[0 .1 .1],'LineWidth',.5);
scatter(oi.display.axRetina, oi.rgc.upScaledX(fire),oi.rgc.upScaledY(fire),...
    20,'markerfacecolor',[1 1 0],'markeredgecolor',[.1 .1 0],'LineWidth',.5);
ylim(oi.display.axRetina,[1 size(fields.ret.locActive,1)])
xlim(oi.display.axRetina,[1 size(fields.ret.locActive,2)])

end

function [tweakI] = tweakSum(sumI,ex)

tweakI = sumI;
tweakI = tweakI/ex.field.depth;
tweakI = tweakI.^.4;
tweakI = tweakI * 205;
maskI = (tweakI>0)*50;
tweakI = tweakI + maskI;

end

function [oi syn] = cleanSyn(ex,oi,juncs,syn)
%
% if sum(syn.r2t.exists==0)
%     keep = syn.r2t.exists>0;
%     cleanJunc = syn.r2t.juncID(~keep);
%
%     numSyn = sum(keep);
%     syn.r2t.weight = syn.r2t.weight(keep);
%     syn.r2t.pre = syn.r2t.pre(keep);
%     syn.r2t.post = syn.r2t.post(keep);
%     syn.r2t.juncID = syn.r2t.juncID(keep);
%     syn.r2t.exists = syn.r2t.exists(keep);
%     syn.r2t.conR = zeros(numSyn,ex.tcr.num);
%     syn.r2t.vInd = syn.r2t.vInd(keep);
%     syn.r2t.success = syn.r2t.success(keep);
%     syn.r2t.age = syn.r2t.age(keep);
%     if numSyn
%         syn.r2t.cInd = sub2ind([numSyn ex.tcr.num],[1:numSyn]',syn.r2t.post);
%     else
%         syn.r2t.cInd = [];
%     end
%
%     for i = 1:length(cleanJunc)
%         juncs.r2t.syn(i) = 0;
%     end
%
% end


end

function [syn] = makeSyn(ex,oi)

syn.r2t.weight = [];
syn.r2t.pre = [];
syn.r2t.post = [];
syn.r2t.juncID = [];
syn.r2t.conR = zeros(1,ex.tcr.num);
syn.r2t.cInd = [];
syn.r2t.exists = logical([]);
syn.r2t.vInd = [];
syn.r2t.success = [];
syn.r2t.age = [];
syn.r2t.preResources = [];
syn.r2t.postResources = [];
syn.r2t.preStrength = [];
syn.r2t.postStrength = [];

end

function  [juncs sID fields] = addJunc(ex,oi,skel,juncs,cNode,other,fields);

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

function [oi,syn] = makeCon(ex,oi,syn)

%disp(sprintf(' %0.2f of %d',mean(syn.r2t.exists),length(syn.r2t.exists)))

useSyn = find(syn.r2t.exists);
numSyn = length(syn.r2t.exists);
syn.r2t.cInd = zeros(numSyn,1);
sCon = zeros(numSyn,ex.tcr.num);
con = zeros(ex.rgc.num,ex.tcr.num);

if numSyn
    %Make syn to post
    sConInd = sub2ind(size(sCon),useSyn,syn.r2t.post(useSyn));
    sCon(sConInd) = syn.r2t.weight(useSyn);
    syn.r2t.cInd(useSyn) = sConInd;

    %Make pre to post
    for r = 1:ex.rgc.num
        sIDs = (syn.r2t.pre==r) & (syn.r2t.exists);
        con(r,:) = sum(sCon(sIDs,:),1);
    end

end

syn.r2t.sCon = sCon;
syn.r2t.con = con;

end

function [oi dat] = measureMapping(ex,oi,fields,rgcs,tcrs,syn,dat)

numSyn = length(syn.r2t.weight);
if numSyn

    %%Get cell to cell connectivity matrix
    con = syn.r2t.con;

    %%Organize post information
    for t = 1:length(tcrs)
        isPre{t} = find(con(:,t)>0);
        preWeight{t} = con(isPre{t},t);
    end

    %%process receptive field
    posVar = zeros(ex.tcr.num,1);
    weights = posVar;
    hasSyn = zeros(ex.tcr.num,1,'logical'); %which tcrs have synapses
    for t = 1:length(tcrs)
        if ~isempty(isPre{t})
            hasSyn(t) = 1;
            fromX = oi.rgc.cbXNorm(isPre{t},1);
            fromY = oi.rgc.cbYNorm(isPre{t},1);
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

    if sum(hasSyn)
        hasSynGraph = hasSyn & hasSyn';
        sumSquare = (dat.tcr.meanX(dat.c,:)-dat.tcr.meanX(dat.c,:)').^2 + ...
            (dat.tcr.meanY(dat.c,:)-dat.tcr.meanY(dat.c,:)').^2;
        oi.tcr.rf2rf  = sumSquare;
        oi.tcr.rf2rf(sumSquare~=0) = sqrt(sumSquare(sumSquare~=0));
        rf2rf = oi.tcr.rf2rf(oi.tcr.useGraph & hasSynGraph);
        cb2cb = oi.tcr.cb2cb(oi.tcr.useGraph & hasSynGraph);
        cbRFdif = (cb2cb-rf2rf)./(cb2cb+rf2rf) * 2;  %normalized difference between cb and rf
        dat.tcr.rmseCb2rfErr(dat.c,1) = sqrt(mean(cbRFdif.^2));
    end


end
end

function plotMapping(ex,oi,dat,syn,fields)

%%Get cell to cell connectivity matrix
con = syn.r2t.con;

%%Organize post information
for t = 1:ex.tcr.num
    isPre{t} = find(con(:,t)>0);
    preWeight{t} = con(isPre{t},t);
end

%%Display line mapping
ax = oi.display.axMapping;
cla(ax)
for t = 1:ex.tcr.num
    if ~isempty(isPre{t})
        fromX = oi.rgc.cbXNorm(isPre{t},1);
        fromY = oi.rgc.cbYNorm(isPre{t},1);
        toX = repmat(oi.tcr.xNorm (t),[length(fromX) 1]);
        toY = repmat(oi.tcr.yNorm(t),[length(fromY) 1]);
        lw = sqrt(preWeight{t})*.1 + .01;
        for r = 1 :length(lw)
            plot(ax,[fromX(r) toX(r)], [fromY(r) toY(r)],'linewidth',lw(r),'color',[0 0 0])
        end
    end
end

plot(ax,[oi.rgc.cbXNorm oi.rgc.targXNorm]',  [oi.rgc.cbYNorm oi.rgc.targYNorm]','r')
scatter(ax,oi.rgc.cbXNorm,oi.rgc.cbYNorm,30,'markerfacecolor',[.3 1 0],'MarkerEdgeColor',[0 0 0])
scatter(ax,oi.rgc.targXNorm,oi.rgc.targYNorm,30,'marker','*','markerfacecolor',[1 0 0],'MarkerEdgeColor',[1 0 0])
scatter(ax,oi.tcr.xNorm,oi.tcr.yNorm ,30,'markerfacecolor',[0 0 1],'MarkerEdgeColor',[0 0 0])
xlim(ax,[-1 1]);
ylim(ax,[-1 1]);
title(ax,'RGC to TCR mapping')

%%Plot variance over time
ax = oi.display.axPosVar;
cla(ax)
yyaxis(ax,"left")
plot(ax,dat.collectR(1:dat.c),dat.tcr.meanPosVar(1:dat.c),'color',[.2 .2 1]);
title(ax,'inputs to TCR')
ylabel(ax,'variance')
xlim(ax,[0 oi.r])
% scatter(ax,weights,posVar,20,'MarkerEdgeColor','none','MarkerFaceColor',[0 0 0],...
%     'MarkerFaceAlpha',.5);
% xlabel(ax,'sum of synaptic weights onto TCR');
% ylabel(ax,'variance of retina possition')

%%Plot cb vs rf distance over time
%ax = oi.display.axPosVsCB;
%cla(ax)
yyaxis(ax,'right')
plot(ax,dat.collectR(1:dat.c),dat.tcr.rmseCb2rfErr(1:dat.c),'color',[1 .3 0]);
%title(ax,'TCR pairs, cb vs rf distance')
ylabel(ax,'rmse((cb2cb-rf2rf)/(cb2cb+rf2rf)*2))')
%xlim(ax,[0 oi.r])

%%Plot TCR RF to CB
ax = oi.display.axTCRcbVsRF;
cla(ax)
scatter(ax,oi.tcr.cb2cb(:) ,oi.tcr.rf2rf(:),'k');
title(ax,'TCR pairs cb2cb vs rf2rf')
xlabel(ax,'cb to cb')
ylabel(ax,'rf to rf')
xlim(ax,[0 1])
ylim(ax,[0 1])


%%Calculate colors for color space mapping
postCol = zeros(ex.tcr.num,3);
for t = 1:ex.tcr.num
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

function showCon(ex,oi,syn)

ax = oi.display.axConGraph;

con = syn.r2t.con;
maxCon = max(con(:));
if maxCon>0
    showConI = con * 200/maxCon + (con>0) * 50;
    focus = sum(sum(con.^2))/sum(con(:))^2;
else
    showConI = con;
    focus = 0;
end

image(ax,showConI);
colormap(ax,oi.display.jetMap);
title(ax,sprintf('maxCon = %0.2f. Focus = %0.2f',maxCon,focus));


end

function checkForErrors(ex,oi,fields,rgcs,tcrs,juncs,syn)
%%Check synapses and junctinos for errors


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

function  [juncs syn] =  cleanJuncs(ex,oi,juncs,syn)
%%Not used?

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

function plotMatch(ex,oi)


% ifRand = (oi.act.rgcHist/oi.act.denom) * (oi.act.tcrHist/oi.act.denom )';
% ifPerfect = sqrt(ifRand);%(oi.act.rgcHist + oi.act.tcrHist')/2/oi.act.denom;
% matchRange = ifPerfect - ifRand;
% scaleMatch = (oi.act.match/oi.act.denom-ifRand)./matchRange;
% scaleMatch(isnan(scaleMatch)) = 0;
% showMatch = scaleMatch* 100 + 100;


cmap = jet(100);
meanRGC = mean(oi.act.rgcReg,2);
meanTCR = mean(oi.act.tcrReg,2);
stdRGC = std(oi.act.rgcReg')';
stdTCR = std(oi.act.tcrReg')';
errRGC = oi.act.rgcReg-repmat(meanRGC,[1 ex.act.regNum]);
errTCR = oi.act.tcrReg-repmat(meanTCR,[1 ex.act.regNum]);

%%Calculate RGC to TC cc
matchRT = zeros(ex.rgc.num,ex.tcr.num);
for r = 1:ex.rgc.num
    for t = 1:ex.tcr.num
        cov1 = sum(errRGC(r,:) .* errTCR(t,:),2)/(ex.act.regNum-1);
        cc = cov1./(stdRGC(r).*stdTCR(t));
        matchRT(r,t) = cc;
        % crosscorr(oi.act.rgcReg(r,:),oi.act.tcrReg(r,:))
    end
end
matchRT(isnan(matchRT)) = 0;
meanMaxTCR = mean(max(matchRT,[],2));
showMatchRT = matchRT * 100;

%%Calculate RGC to RGC cc
matchRT = zeros(ex.rgc.num,ex.tcr.num);
for r1 = 1:ex.rgc.num
    for r2 = 1:ex.rgc.num
        cov1 = sum(errRGC(r1,:) .* errRGC(r2,:),2)/(ex.act.regNum-1);
        cc = cov1./(stdRGC(r1).*stdRGC(r2));
        matchRR(r1,r2) = cc;
        % crosscorr(oi.act.rgcReg(r,:),oi.act.tcrReg(r,:))
    end
end
matchRR(isnan(matchRR)) = 0;
showMatchRR = matchRR * 100;


%%Calculate TCR to TCR cc
matchTT = zeros(ex.tcr.num,ex.tcr.num);
for r1 = 1:ex.tcr.num
    for r2 = 1:ex.tcr.num
        cov1 = sum(errTCR(r1,:) .* errTCR(r2,:),2)/(ex.act.regNum-1);
        cc = cov1./(stdTCR(r1).*stdTCR(r2));
        matchTT(r1,r2) = cc;
        % crosscorr(oi.act.rgcReg(r,:),oi.act.tcrReg(r,:))
    end
end
matchTT(isnan(matchTT)) = 0;
showMatchTT = matchTT * 100;



ax = oi.display.axMatchRT;
image(ax,showMatchRT)
title(ax,sprintf('cc meanMax = %0.2f',meanMaxTCR))
colormap(ax,cmap);

ax = oi.display.axMatchRR;
image(ax,showMatchRR)
title(ax,sprintf('cc RGCs'))
colormap(ax,cmap);

ax = oi.display.axMatchTT;
image(ax,showMatchTT)
title(ax,sprintf('cc TCRs'))
colormap(ax,cmap);

ax = oi.display.axDistToCC;
showIt = find(oi.rgc.cb2cb>0);
scatter(ax,oi.rgc.cb2cb(showIt),matchRR(showIt),'k')
xlim(ax,[0 max(oi.rgc.cb2cb(:))]);
ylim(ax,[0 1]);
title(ax,sprintf('Dist vs CC'))



end


function [oi] = showText(ex,oi)

ax = oi.display.axText1;
cla(ax)
p = ax.Position;

rgcMeanActHist = mean(oi.rgc.actHist);
tcrMeanActHist = mean(oi.tcr.actHist);

text1 = sprintf(['RGC mean activity history = %0.3f\n'...
    'TCR mean activity history = %0.3f\n'...
    ],rgcMeanActHist,tcrMeanActHist);
set(oi.display.textBox1,'String',text1,'Position',p);


end

function   plotSynStrength(ex,oi,s);

if 0
    ax = oi.display.axSynStrength;
    scatter(ax,s.preStrength(s.exists),s.postStrength(s.exists),'k')
    ylim(ax,[0 1])
    xlim(ax,[0 1])
    title(ax,sprintf('syn strength #%d',sum(s.exists)))
    xlabel(ax,'pre')
    ylabel(ax,'post')
end

if 0
    ax = oi.display.axSynResources;
    scatter(ax,s.preResources(s.exists),s.postResources(s.exists),'k')
    ylim(ax,[0 ex.syn.r2t.resourceCap])
    xlim(ax,[0 ex.syn.r2t.resourceCap])
    title(ax,sprintf('syn resources'))
    xlabel(ax,'pre')
    ylabel(ax,'post')
end

%
% ax = oi.display.axSynAge;
% maxAge = max(s.age(s.exists));
% hRange = [0:maxAge/barDiv:maxAge];
% synHist = hist(s.age(s.exists),hRange);
% %synHist = synHist/sum(synHist(:));
% bar(ax,hRange,synHist);
% %ylim(ax,[0 ex.syn.r2t.resourceCap/3])
% title(ax,sprintf('Age of synapses, 0 to %d',maxAge))
% axis(ax,'off')

end

function [juncs] = makeJuncs(ex,oi,juncs)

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

function [juncs syn] = addSyn(ex,oi,juncs,syn,jID)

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
    syn.r2t.preResources(sID,1) = ex.syn.r2t.startingResources;
    syn.r2t.postResources(sID,1) = ex.syn.r2t.startingResources;
    syn.r2t.preStrength(sID,1) = 0;
    syn.r2t.postStrength(sID,1) = 0;
end

end

function saveWorkSpace
disp('saving workspace')
global modelResult

try
    saveFolder = 'Z:\Active\morganLab\DATA\Albino_Islands\Modeling\WorkSpace';
    saveFile = sprintf('rgcIsland_workspace_%d.mat',datenum(clock));
    try save([saveFolder '\' saveFile],'modelResult')
    catch err
        saveFolder = uigetdir;
        save([saveFolder '\' saveFile],'modelResult')
    end

catch err
    disp('failed to save workspace')
end
end








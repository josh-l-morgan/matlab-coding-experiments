function [vat] = LGN_island(vin)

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
%-Different modes of initial targeting
%-collect empirical data from literature.
    %-Consider non-linear spatial summation.
%-use postSig to calculate local synaptic rewards or nonlinear summation
%-Implement local activity
%-add automatic save states in model run
%-export to cellNav?
%-spine retraction
%-legend
%-Fill in all parameters
%-Add stimuli for function

%}

global guiGlobLI

if isempty(guiGlobLI)
    makeGuiGlobLI
end

guiGlobLI.running = 1;

%%If no input instructions are given, use default
if ~exist('vin','var')
    vin = makeVin;
end
vat = vin.vat;

%%Define variables
if vin.run.defineExperimentalVariables
    [vat.ex] = defineExperimentalVariables;
end
if vin.run.defineExperimentalVariables | vin.run.defineOtherInformation
    [vat] = defineOtherInformation(vat); %other information (oi), data (dat)
end

%%Get gui variables
if guiGlobLI.update.ex
    guiGlobLI.update.display = 0;
    vat.ex = matchStruct(vat.ex,guiGlobLI.gex);
end

if strcmp(vat.oi.display,'cleared')
    vat.oi.display = setDisplay(vat.ex);
end

%%Make tissue, cells, synapses...
if vin.run.makeTissue
    [vat] = makeTissue(vat);
end

%%Run the model
if vin.run.runModel
    vat = runModel(vat);
end

if vin.run.testFunction
    vat = testFunction(vat);
end

%%Save the workspace
if vin.run.saveWorkSpace
    saveVat(vat)
end

%%Final 3D plot of tissue
if vin.run.plotTissue
    plotTissue(vat.ex,vat.oi,vat.tissue.rgcs,vat.tissue.tcrs,vat.tissue.syn,vat.tissue.juncs)
end

guiGlobLI.running = 0;

end



function [ex] = defineExperimentalVariables
%% Define experiment (ex) variables

%%%%%%%%%% Experimental variables

%%Core utility parameters
ex.display.frequencyType = 2; % Display: 1 = frequent Morphology, 2 = High speed, 3 = show everything, 4 = show Waves
ex.save = 1; %Save workspace

%%Core experimental parameters
ex.tcr.num = 7; %1-300?
ex.rgc.num = 7;
ex.ret.retinalActivityType = 'wave'; % 'wave' 'random' 'stimulate'

%%Targeting: initial accuracy of retinal geniculate projection
ex.targeting.std = .1; %0 = perfect. standard deviation of error as fraction of field radius.

%%Timing of developmental phases
ex.timing.makeTissue = 10;
ex.timing.expand = 1000;%10000 transition from stable nacent to growing or eliminating functional synapses
ex.timing.select = 100000;%100000 main phase of activity dependent remodeling
ex.timing.enhance = 100000; %Cluster synapses
ex.timing.refine = 1000;%10000 Trasition to fixed synapses and retracting arbors
ex.timing.function = 1000;%10000 Trasition to fixed synapses and retracting arbors

%%Morphology
ex.rgc.coverage = 20; %rough coverage factor for overlap of RGC arbors during growth
ex.tcr.coverage = 3; %rough coverage factor for overlap of TCR arbors

%%Transmission
ex.rgc.actTarget = .3;
ex.tcr.actTarget = .3; %Target fraction of time to be active
ex.tcr.lengthConstant = 100; %in steps
ex.syn.r2t.synSuccessFade = 0.99; % each itteration, previous successes fade

%%RGC distribution of resources to synapses based on their success rate
ex.rgc.synResourcePerItt = 300; % How much resources are available to distribute to all synapses each itteration
ex.rgc.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.rgc.weightRank = 1; % fraction of resource distribution determined by success rank
ex.rgc.pullResFrac = .6; %fraction of synapse resources a synapse can pull from skeleton each itteraction


%%TCR distribution of resources to synapses based on their success rate
ex.tcr.synResourcePerItt = 3; % How much resources are available to distribute to all synapses each itteration
ex.tcr.synFireLoss = .01; % How much resource is lost each time a synapse fires (0.01 ish)
ex.tcr.weightRank = 1; % fraction of resource distribution determined by success rank
ex.tcr.pullResFrac = .6; %fraction of synapse resources a synapse can pull from skeleton each itteraction



%%%% ADDITIONAL VARIABLES

%%Morphology resources
ex.rgc.morphResourcePerItt = 10; % How much resources are available to distribute to all synapses each itteration
ex.tcr.morphResourcePerItt = 0.01; % How much resources are available to distribute to all synapses each itteration
ex.rgc.startMResources = 100;
ex.tcr.startMResources = 100;
ex.shift.morphResources.cap = 100;

%%Resource costs
ex.rgc.cost.newNode = 0.1;
ex.tcr.cost.newNode = 0.1;
ex.rgc.cost.keepNode = 0.0000001;
ex.tcr.cost.keepNode = 0.0000001;


%%RGC Morphology
ex.rgc.branchFrequency = .1; % 0.01 Growing tip splits. Distributes neurite further away
ex.rgc.sproutFrequency = .1; %Extension from branch
ex.rgc.probRetract = 1; % probability that a tip will start retracting if not growing or otherwise stabilized
ex.rgc.branchNumberScale = 10; % total arbor size will be max tip distance from root * branchNumberScal
ex.rgc.disperseReps = 20; %number of itterations for spreading out

ex.rgc.numPrimaries = 5;
ex.rgc.numTypes = 1;

ex.rgc.step = .5;
ex.rgc.growSteps = 10; % initiate starting size as number of steps
ex.rgc.branchDeviation = .3; % 0 = no deviation -  1 = random vector
ex.rgc.growDeviation = .05; % .1 = slow curve
ex.rgc.branchTaper = .7;
ex.rgc.sproutTaper = .5;
ex.rgc.startRad = 1;



%%TCR Morphology
ex.tcr.branchFrequency = 0.1; %0.1
ex.tcr.sproutFrequency = 0.1; %Extension from branch
ex.tcr.probRetract = .1;
ex.tcr.branchNumberScale = 10; % total arbor size will be max tip distance from root * branchNumberScal

ex.tcr.disperseReps = 20; %number of itterations for spreading out
ex.tcr.numPrimaries = 10;
ex.tcr.step = .5;
ex.tcr.branchDeviation = .04; %0.2, 0 = no deviation -  1 = random vector
ex.tcr.growDeviation = 0.05; % .02 = slow curve
ex.tcr.branchTaper = .7;
ex.tcr.sproutTaper = .5;
ex.tcr.spineTaper = .3;
ex.tcr.startRad = 1;

%%Synaptic Transmission
ex.rgc.memAct = 0.99;
ex.rgc.threshAdjust = .1;
ex.tcr.fireThreshStart = 1; %threshold at wich to fire (1 = max synapse drive)
ex.tcr.threshAdjust = .1;
ex.tcr.memAct = 0.99; % amount of previous activity to remember.
ex.tcr.timeConstant = 2; %decay of point polarity in itterations

%%Analyze Activity
ex.act.regNum = 1000;

%%Retina activity
ex.ret.wavePresets = 2; %1 = standard; 2 = seems good, 3 = onOFF, dense, pretty
[ex] = setWaveProperties(ex);
waveProps = [10 10 3 1 50; 300 10 5 5 200; .1 10 5 5 200;300 10 5 5 200];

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
ex.syn.r2t.postStrengthTriggersSpine = .9; %post strength at which spine formation is triggered

%%Transport along skeleton
%-Shift synaptic succes signal retrograde
ex.shift.synTroph.shiftUp = .4; %shift upstream
ex.shift.synTroph.shiftDown = 0.01 ; % shift downstream
ex.shift.synTroph.reps = 1;
ex.shift.synTroph.fade = 0.95; %Fraction of signal preserved from one itteration to the nex
ex.shift.synTroph.noise = .1; %.1, times rand to each node
ex.shift.synTroph.forceValue = 0;
ex.shift.synTroph.useForceValue = 0;


%-Shift synaptic resources
ex.shift.synResources.shiftUp = 0.4;
ex.shift.synResources.shiftDown = 0.5;
ex.shift.synResources.reps = 1;
ex.shift.synResources.fade = 0.9999;
ex.shift.synResources.cap = 100;
ex.shift.synResources.releaseExtra = 1;
ex.shift.synResources.forceValue = 0;
ex.shift.synResources.useForceValue = 0;


%-Shift polarity across membrane
ex.shift.postSig.shiftUp = .2;
ex.shift.postSig.shiftDown = .2;
ex.shift.postSig.reps = 0;
ex.shift.postSig.fade = .99;
ex.shift.postSig.cap = 100;
ex.shift.postSig.releaseExtra = 0;
ex.shift.postSig.forceValue = 0;
ex.shift.postSig.useForceValue = 0;


%-Shift morph succes signal retrograde
ex.shift.morphTroph.shiftUp = .4; %shift upstream
ex.shift.morphTroph.shiftDown = 0.01 ; % shift downstream
ex.shift.morphTroph.reps = 1;
ex.shift.morphTroph.fade = 0.95; %Fraction of signal preserved from one itteration to the nex
ex.shift.morphTroph.noise = .1; %.1, times rand to each node
ex.shift.morphTroph.forceValue = 0;
ex.shift.morphTroph.useForceValue = 0;


%-Shift morph resources
ex.shift.morphResources.shiftUp = 0.2;
ex.shift.morphResources.shiftDown = 0.8;
ex.shift.morphResources.reps = 2;
ex.shift.morphResources.fade = .999;
ex.shift.morphResources.releaseExtra = 1;
ex.shift.morphResources.forceValue = 0;
ex.shift.morphResources.forceValue = 0;
ex.shift.morphResources.useForceValue = 0;

%-Shift diffuse
ex.shift.diffuse.shiftUp = 0.3;
ex.shift.diffuse.shiftDown = 0.3;
ex.shift.diffuse.reps = 1;
ex.shift.diffuse.fade = 1;
ex.shift.diffuse.releaseExtra = 1;
ex.shift.diffuse.cap = 100;
ex.shift.diffuse.forceValue = 0;
ex.shift.diffuse.useForceValue = 0;

%%Tissue Size
ex.field.depth = 30; % 1:3 is proportional
ex.field.radius = 100; % 120 standard
ex.field.buf = 10;
ex.retina.radiusUse = ceil(sqrt(ex.rgc.num)) * 2;
ex.retina.radiusFull = ex.retina.radiusUse +50;
ex.retina.upScale = 5; %scale up retinal activity for smooth wave edges.



%%Display
ex = setDisplayFrequencies(ex);
ex.display.plotCellCycle = 0;
ex.display.plotSynTroph = 0; %plot synapse trophic signals
ex.display.plotSynResources = 0;
ex.display.plotSynResourcesDiffuse = 0;
ex.display.plotMorphTroph = 0;
ex.display.plotMorphResources = 0;
ex.display.plotMorphResourcesDiffuse = 1;
ex.display.plotSynSize = 10;

ex.display.contrast = 1;
ex.display.plotCell = 1;
ex.display.plotPolarity = 1;

ex.display.showDat.axRetina = 1;
ex.display.showDat.axRetColorSpace = 0;
ex.display.showDat.axLGNColorSpace = 0;

ex.display.showDat.axMapping = 1;
ex.display.showDat.axConGraph = 1;

ex.display.showDat.axPosVar = 1; %Main performace over time
ex.display.showDat.axTCRcbVsRF = 1;
ex.display.showDat.axRGCDistToCC = 0;

ex.display.showDat.axText1 = 0;
ex.display.showDat.axSynStrength = 0;
ex.display.showDat.axSynResources = 0;
ex.display.showDat.axSynAge = 0;

ex.display.showDat.axMatchRR = 0;
ex.display.showDat.axMatchRT = 1;
ex.display.showDat.axMatchTT = 0;


%%Other
ex.tcr.cb.distribution = 'even';
ex.rgc.cb.distribution = 'even';
ex.targeting.buildShaft = 0;% Make the path to the target part of the skeleton


end

function [ex] = setWaveProperties(ex)
wavePresets = ex.ret.wavePresets;
waveProps = [10 10 3 1 50; 300 10 5 5 200; .1 10 5 5 200;300 10 5 5 200];
ex.ret.threshold = waveProps(wavePresets,1); %20
ex.ret.refractory = waveProps(wavePresets,2); %20 %time before activity can start up again
ex.ret.burstLength = waveProps(wavePresets,3); %5
ex.ret.spread = waveProps(wavePresets,4);
ex.ret.spreadMag = waveProps(wavePresets,5);
end

function [ex] = setDisplayFrequencies(ex)

chooseFrequencyType = ex.display.frequencyType;
CFT = [1 50 10 10 50 0 1; 100 100 10 50 100 1 0; 1 1 1 1 1 0 1; 100 100 10 50 1 1 0];
ex.display.showFieldFrequency = CFT(chooseFrequencyType,1); %1 for fun, 50 for progress
ex.display.plotFrequency = CFT(chooseFrequencyType,2); % 50 display every X itterations
ex.display.reportFrequency = CFT(chooseFrequencyType,3);
ex.data.collectFrequency = CFT(chooseFrequencyType,4);
ex.display.showWaveFrequency = CFT(chooseFrequencyType,5);
end

function [vat] = defineOtherInformation(vat)

ex = vat.ex;

%% experimental pre calculations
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
oi.timing.phaseNames = {'makeTissue','expand','select','enhance','refine','function'};
oi.timing.repPhase = cat(1,ones(ex.timing.makeTissue,1),ones(ex.timing.expand,1)*2,...
    ones(ex.timing.select,1)*3, ones(ex.timing.enhance,1)*4, ones(ex.timing.refine,1)*5);
oi.reps = length(oi.timing.repPhase);
oi.timing.phase = 1;
oi.timing.intrinsicOnly = 1;
oi.timing.rgcGrowthPhase = 1;
oi.timing.rgcSynapticRemodelingPhase = 0;
oi.timing.growAtSyn = 0;
oi.timing.funcOnly = 0;
oi.timing.expectedIttNum = ex.timing.expand + ex.timing.select + ex.timing.enhance + ex.timing.refine + ex.timing.function;

%%Track activity
oi.rgc.act = zeros(ex.rgc.num,1);
oi.rgc.pol = randn(ex.rgc.num,1);
oi.rgc.thresh = zeros(ex.rgc.num,1);
oi.rgc.actHist  = ones(ex.rgc.num,1) * ex.rgc.actTarget;

oi.tcr.act = zeros(ex.tcr.num,1);
oi.tcr.pol = randn(ex.tcr.num,1);
oi.tcr.thresh = ones(ex.tcr.num,1) * ex.tcr.fireThreshStart;
oi.tcr.actHist  = ones(ex.tcr.num,1) * ex.tcr.actTarget;

%%make stimulus
oi.ret.stim.dim = 1;
oi.ret.stim.ind = 1;

%%Track stats
oi.r = 0;
vat.dat.numSyn = zeros(oi.reps,1);
vat.dat.numJunc = zeros(oi.reps,1);
vat.dat.repTime = zeros(oi.reps,1);

mapDatL = ceil(oi.timing.expectedIttNum /ex.data.collectFrequency * 1.2);
vat.dat.c = 0; %data collection counter
vat.dat.collectR =  zeros(mapDatL,1);
vat.dat.tcr.meanX = zeros(mapDatL,ex.tcr.num);
vat.dat.tcr.meanY = zeros(mapDatL,ex.tcr.num);
vat.dat.tcr.meanDist = zeros(mapDatL,ex.tcr.num);
vat.dat.tcr.posVar = zeros(mapDatL,ex.tcr.num);
vat.dat.tcr.meanPosVar = zeros(mapDatL,1);
vat.dat.tcr.rmseCb2rfErr = zeros(mapDatL,1);

oi.display = setDisplay(ex);

oi.skel.id = 0;
oi.skel.type = 0;
oi.skel.pos = [0 0 0];
oi.skel.rad = 1;
oi.skel.tips.gro = [];
oi.skel.tips.vecs = [];
oi.skel.tips.newRads = [];
oi.skel.tips.ret = []; %retracting
oi.skel.p = [0];
oi.skel.steps = [0];
oi.skel.stable = [1];
oi.skel.junc = 0;
oi.skel.hasSpine = 0;
oi.skel.children = [0];
oi.skel.exists = logical(1);
oi.skel.locked = logical(1);
oi.skel.sResShip = 1;
oi.skel.mResShip = 1;
oi.skel.mResDiffuse = 1;
oi.skel.sResDiffuse = 1;
oi.skel.synTroph = 0;
oi.skel.morphTroph = 0;
oi.skel.pol = 0;
oi.skel.postSig = 0;

oi.act.match = zeros(ex.rgc.num,ex.tcr.num);
oi.act.rgcHist = zeros(ex.rgc.num,1);
oi.act.tcrHist = zeros(ex.tcr.num,1);
oi.act.tcrReg = zeros(ex.tcr.num,ex.act.regNum);
oi.act.rgcReg = zeros(ex.rgc.num,ex.act.regNum);
oi.act.denom = 0;

vat.ex = ex;
vat.oi = oi;


end

function [display] = setDisplay(ex)

%% Set up figure
display.plotTcrID = 1;
display.plotRgcID = 1;

rgcIslandData =  findobj('tag','rgcIslandData');
rgcIslandLGN =  findobj('tag','rgcIslandLGN');
rgcIsland3D =  findobj('tag','rgcIsland3D');
rgcIslandFunc =  findobj('tag','rgcIslandFunc');

if isempty(rgcIslandData)
    display.datFig = figure('tag','rgcIslandData');
else
    display.datFig = rgcIslandData(1);
end
if isempty(rgcIslandLGN)
    display.lgnFig = figure('tag','rgcIslandLGN');
else
    display.lgnFig = rgcIslandLGN(1);
end
if isempty(rgcIsland3D)
    display.plot3DFig = figure('tag','rgcIsland3D');
else
    display.plot3DFig = rgcIsland3D(1);
end
if isempty(rgcIslandFunc)
    display.funcFig = figure('tag','rgcIslandFunc');
else
    display.funcFig = rgcIslandFunc(1);
end

display.plot3DFig.Visible = 'off';
display.funcFig.Visible = 'off';


%%Setup LGN figure
set(display.lgnFig,'color',[.9 .9 .9]);
display.axLGN = subplot(1,5,[1:4],'parent',display.lgnFig);
display.axLGN2 = subplot(1,5,5,'parent',display.lgnFig);
set(display.axLGN,'nextplot','add')
set(display.axLGN2,'nextplot','add')

%%Setup Data figure
display = setDatTiles(ex,display);

display.jetMap = jet(255);
display.jetMap(1,:) = [0 0 0];

%%Setup Function figure
display.axFuncStim = subplot(1,3,1,'parent',display.funcFig);
display.axFuncRGC = subplot(1,3,2,'parent',display.funcFig);
display.axFuncTCR = subplot(1,3,3,'parent',display.funcFig);


end

function makeGuiGlobLI
global guiGlobLI

guiGlobLI.running = 1;
guiGlobLI.isGui = 0;
guiGlobLI.pause = 0; %pause model
guiGlobLI.end = 0;
guiGlobLI.skipPhase = 0;
guiGlobLI.update.dataTiles = 0;
guiGlobLI.update.display = 0;
guiGlobLI.update.event = 0;
guiGlobLI.update.plot3D = 0;
guiGlobLI.update.ex = 0;

guiGlobLI.goi.display.exists = 1;
guiGlobLI.gex.display.exists = 1;
guiGlobLI.display.LGNFigVisible = 1;
guiGlobLI.display.datFigVisible = 1;
guiGlobLI.display.plot3DVisible = 0;
guiGlobLI.display.funcFigVisible = 0;

end

function [vin] = makeVin()
%%Make default instructions for script
vin.run.defineExperimentalVariables = 1;
vin.run.defineOtherInformation = 1;
vin.run.makeTissue = 1;
vin.run.runModel = 1;
vin.run.defineExperimentalVariables = 1;
vin.run.saveWorkSpace = 1;
vin.run.plotTissue = 1;
vin.run.testFunction = 1;
vin.vat.header.name = 'unspecified';
vin.vat.header.description = 'unspecified';
vin.vat.header.dateTime = datetime(clock);


end

function [display] = setDatTiles(ex,display)

clf(display.datFig)

f = fields(ex.display.showDat);
showNum = 0;
for i = 1:length(f)
    showNum = showNum + getfield(ex.display.showDat,f{i});
end
showNum = max(1,showNum);
tileLength = ceil(sqrt(showNum));
tileHeight = ceil(showNum/tileLength);
datTiles = tiledlayout(display.datFig,tileHeight,tileLength);

if ex.display.showDat.axRetina
    display.axRetina = nexttile(datTiles);
    set(display.axRetina,'nextplot','add')
end
if ex.display.showDat.axRetColorSpace
    display.axRetColorSpace = nexttile(datTiles);
end
if ex.display.showDat.axLGNColorSpace
    display.axLGNColorSpace = nexttile(datTiles);
end
if ex.display.showDat.axPosVar
    display.axPosVar = nexttile(datTiles);
end
if ex.display.showDat.axMapping
    display.axMapping = nexttile(datTiles);
    set(display.axMapping,'nextplot','add')
end
if ex.display.showDat.axConGraph
    display.axConGraph = nexttile(datTiles);
end
if ex.display.showDat.axTCRcbVsRF
    display.axTCRcbVsRF = nexttile(datTiles);
end
if ex.display.showDat.axText1
    display.axText1 = nexttile(datTiles);
    ax = display.axText1;
    p = ax.Position;
    display.textBox1 = annotation(display.datFig,'textbox', p, 'String',' ');
end
if ex.display.showDat.axSynStrength
    display.axSynStrength = nexttile(datTiles);
end
if ex.display.showDat.axSynResources
    display.axSynResources = nexttile(datTiles);
end
if ex.display.showDat.axSynAge
    display.axSynAge = nexttile(datTiles);
end
if ex.display.showDat.axRGCDistToCC
    display.axRGCDistToCC = nexttile(datTiles);
end
if ex.display.showDat.axMatchRR
    display.axMatchRR = nexttile(datTiles);
end
if ex.display.showDat.axMatchRT
    display.axMatchRT = nexttile(datTiles);
end
if ex.display.showDat.axMatchTT
    display.axMatchTT = nexttile(datTiles);
end



end

function [vat] = makeTissue(vat)
%% Make tissue

ex = vat.ex;
oi = vat.oi;

disp('making tissue')
figure(oi.display.datFig)
[fields] = makeField(ex,oi);
[oi rgcs] = makeRGCs(ex, oi,fields);
[oi tcrs] = makeTCRs(ex,oi,fields);
[syn] = makeSyn(ex,oi);
[juncs] = makeJuncs(ex,oi);

figure(oi.display.lgnFig)
disp('intrinsic cell growth')
[oi tcrs] = growTCRs(ex,oi,fields,tcrs);
[fields] = refreshFields(ex,oi,fields,tcrs,rgcs); drawnow;
[oi rgcs fields] = growRGCs(ex,oi,fields,rgcs,tcrs);
[fields] = refreshFields(ex,oi,fields,tcrs,rgcs); drawnow;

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

vat.ex = ex;
vat.oi = oi;
vat.tissue.fields = fields;
vat.tissue.rgcs = rgcs;
vat.tissue.tcrs = tcrs;
vat.tissue.juncs = juncs;
vat.tissue.syn = syn;

plotTissue(ex,oi,rgcs,tcrs,syn,juncs)
showFields(ex,oi,fields,syn);
drawnow

end

function [vat] = testFunction(vat)


%% run model

global guiGlobLI
ex = vat.ex;
oi = vat.oi;
fields = vat.tissue.fields;
rgcs = vat.tissue.rgcs;
tcrs = vat.tissue.tcrs;
juncs = vat.tissue.juncs;
syn = vat.tissue.syn;
dat = vat.dat;


r = 0;
oi.timing.funcOnly = 1;

%%Setup display
rgcSize = 1000/ex.rgc.num;
oi.display.funcFig.Visible = 1;


for rFor = 1:ex.timing.function

    %%Manage reps
    r = r+1;
    oi.r = r;
    if r>ex.timing.function
        break
    end

    %%Respond to GUI
    while guiGlobLI.pause
        pause(0.1)
    end
    if guiGlobLI.end
        guiGlobLI.end = 0
        break
    end
    if  guiGlobLI.update.dataTiles
        guiGlobLI.update.dataTiles = 0;
        ex.display.showDat = matchStruct(ex.display.showDat,guiGlobLI.gex.display.showDat);
        oi.display = setDatTiles(ex,oi.display);
    end
    if guiGlobLI.update.display
        if guiGlobLI.update.plot3D
            guiGlobLI.update.plot3D  = 0;
            plotTissue(ex,oi,rgcs,tcrs,syn,juncs)
        end
        [ex oi] = guiUpdateDisplay(ex,oi);
        guiGlobLI.update.display = 0;
    end
    if guiGlobLI.update.ex
        guiGlobLI.update.ex = 0;
        ex = matchStruct(ex,guiGlobLI.gex);
    end
    if guiGlobLI.update.event
        guiGlobLI.update.event = 0;
        if guiGlobLI.display.updatePlot3D
            guiGlobLI.display.updatePlot3D = 0;
            plotTissue(ex,oi,rgcs,tcrs,syn,juncs)
        end
    end


    dat.repTime(r) = datenum(clock);
    if guiGlobLI.skipPhase
       r = ex.timing.function -1;
    end
 
    %%Wave retina
    [oi fields] = retWave(ex,oi,fields,rgcs);

    %%Transmit
    if ~isempty(syn.r2t.pre)
        [oi syn] = transmit(ex,oi,syn);
    end

    for t = 1:length(tcrs)
        %%Synaptic release onto tcr skeleton
        [oi.tcr skel] = receiveTransmission(ex,oi.tcr,tcrs(t).skel,juncs.r2t,syn.r2t,ex.tcr);
    end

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
    [oi] = displayRun(ex,oi,fields,rgcs,tcrs,juncs,syn,dat);
       
    stim = fields.ret.locActive;
    image(oi.display.axFuncStim,flipud(stim)*1000);

    rgcCol = double(oi.rgc.act)*100;
    ax = oi.display.axFuncRGC;
    scat = scatter(ax, oi.rgc.cbXNorm,oi.rgc.cbYNorm,rgcSize,'MarkerEdgeColor',[1 1 1],'MarkerFaceColor','flat');
    scat.CData = rgcCol;
    scat.CDataMode = 'manual';
    xlim(ax,[-1 1]);
    ylim(ax,[-1 1]);
    set(ax,'ColorMap',oi.display.jetMap)
    set(ax,'color',[0 0 0])

    tcrCol = double(oi.tcr.act)*100;
    ax = oi.display.axFuncTCR;
    scat = scatter(ax, oi.tcr.xNorm,oi.tcr.yNorm,rgcSize,'MarkerEdgeColor',[1 1 1],'MarkerFaceColor','flat');
    scat.CData = tcrCol;
    scat.CDataMode = 'manual';
    xlim(ax,[-1 1]);
    ylim(ax,[-1 1]);
    set(ax,'ColorMap',oi.display.jetMap)
    set(ax,'color',[0 0 0])


    colormap(oi.display.axFuncStim,gray(100))
    colormap(oi.display.axFuncRGC,oi.display.jetMap)
    colormap(oi.display.axFuncTCR,oi.display.jetMap)

    drawnow


end

vat.ex = ex;
vat.oi = oi;
vat.tissue.fields = fields;
vat.tissue.rgcs = rgcs;
vat.tissue.tcrs = tcrs;
vat.tissue.juncs = juncs;
vat.tissue.syn = syn;
vat.dat = dat;

oi.display.funcFig.Visible = 0;


end

function  saveVat(vat)

global guiGlobLI

if guiGlobLI.isGui & vat.ex.save
    saveDir = [guiGlobLI.dir.saveLibrary '\temp'];
    if ~exist(saveDir,'dir'),mkdir(saveDir);end
    saveName = sprintf('%0.0f_%s_%d',datenum(clock)*1000000,vat.oi.timing.phaseNames{vat.oi.timing.phase},vat.oi.r);
    vat.oi.display = 'cleared';
    save([saveDir '\' saveName '.mat'],'-struct','vat')
end


end

function [vat] = runModel(vat)
%% run model

global guiGlobLI
ex = vat.ex;
oi = vat.oi;
fields = vat.tissue.fields;
rgcs = vat.tissue.rgcs;
tcrs = vat.tissue.tcrs;
juncs = vat.tissue.juncs;
syn = vat.tissue.syn;
dat = vat.dat;

showFields(ex,oi,fields,syn);

%%Restart growth of RGC tips
[oi rgcs] = reviveTips(ex,oi,rgcs);
oi.display.fieldCounter = 0;
r = 0;
for rFor = 1:oi.reps

    %%Manage reps
    r = r+1;
    oi.r = r;
    if r>oi.reps
        break
    end

    %%Respond to GUI
    while guiGlobLI.pause
        pause(0.1)
    end
    if guiGlobLI.end
        guiGlobLI.end = 0
        vin.run.testFunction = 0;
        break
    end

    if  guiGlobLI.update.dataTiles
        guiGlobLI.update.dataTiles = 0;
        ex.display.showDat = matchStruct(ex.display.showDat,guiGlobLI.gex.display.showDat);
        oi.display = setDatTiles(ex,oi.display);
    end
    if guiGlobLI.update.display
        if guiGlobLI.update.plot3D
            guiGlobLI.update.plot3D  = 0;
            plotTissue(ex,oi,rgcs,tcrs,syn,juncs)
        end
        [ex oi] = guiUpdateDisplay(ex,oi);
        guiGlobLI.update.display = 0;
    end
    if guiGlobLI.update.ex
        guiGlobLI.update.ex = 0;
        ex = matchStruct(ex,guiGlobLI.gex);
    end
    if guiGlobLI.update.event
        guiGlobLI.update.event = 0;
        if guiGlobLI.display.updatePlot3D
            guiGlobLI.display.updatePlot3D = 0;
            plotTissue(ex,oi,rgcs,tcrs,syn,juncs)
        end
    end


    %%Parse timing
    newPhase =  oi.timing.repPhase(r);
    phaseChange = newPhase ~= oi.timing.phase;
    if phaseChange
         saveVat(vat);
    end
    oi.timing.phase = newPhase;
    oi.timing.intrinsicOnly = sum([1]==oi.timing.phase);
    oi.timing.rgcGrowthPhase = sum([1 2 3 4]==oi.timing.phase);
    oi.timing.rgcSynapticRemodelingPhase = sum([3 4]==oi.timing.phase);
    oi.timing.growAtSyn = sum([4] == oi.timing.phase);
    oi.timing.funcOnly  = 0;

    dat.repTime(r) = datenum(clock);
    if guiGlobLI.skipPhase
        nextPhase = oi.timing.phase + 1;
        startOfNext = find(oi.timing.repPhase==nextPhase,1); %skip to wrapup
        if ~isempty(startOfNext)
            r = startOfNext;
        else
            r = length(oi.timing.repPhase)-1;
        end
        guiGlobLI.skipPhase = 0;
    end


    if ~oi.timing.intrinsicOnly

    %%Convert junc to syn
    if oi.timing.rgcGrowthPhase
        if juncs.r2t.numJuncs
            hit = (rand(size(juncs.r2t.exists))< ex.junc.r2t.convertToSyn) & (juncs.r2t.syn==0) & (juncs.r2t.exists);
            [juncs syn] = addSyn(ex,oi,juncs,syn,find(hit)); %add synapse to junction
        end
    end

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

    end

    %%Slow global fixes
    if mod(r,1) == 100
        [fields] = refreshFields(ex,oi,fields,tcrs,rgcs);
    end

    %%Run each RGC growth, junction formation, resource distribution  %%%%%%%%%%%
    [oi rgcs tcrs fields juncs syn] = runRGCs(ex,oi,fields,rgcs,tcrs,juncs,syn);

    %Refresh juncs
    if exist('juncs.r2t','var')
        fields.junc = fields.vol;
        jPos = juncs.r2t.pos;
        jPos = round(jPos);
        jPos(:,1:2) = jPos(:,1:2) + fields.rShift;
        jPos(:,3) = jPos(:,3) + fields.dShift;
        jInd = sub2ind(fields.size, jPos(:,1),jPos(:,2),jPos(:,3));
        fields.junc(jInd) = 1:length(jInd);
    end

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
    [oi] = displayRun(ex,oi,fields,rgcs,tcrs,juncs,syn,dat);

    %%saveVat
    if ~mod(oi.r-1,10000)
        vat.ex = ex;
        vat.oi
        vat.fields = fields;
        vat.tissue.rgcs = rgcs;
        vat.tissue.tcrs = tcrs;
        vat.tissue.juncs = juncs;
        vat.tissue.syn = syn;
        vat.tissue.dat = dat;
        saveVat(vat);
    end

end

        vat.ex = ex;
        vat.oi;
        vat.fields = fields;
        vat.tissue.rgcs = rgcs;
        vat.tissue.tcrs = tcrs;
        vat.tissue.juncs = juncs;
        vat.tissue.syn = syn;
        vat.tissue.dat = dat;
        saveVat(vat);

end

function   [ex oi] = guiUpdateDisplay(ex,oi)

global guiGlobLI

ex.display = matchStruct(ex.display,guiGlobLI.gex.display);
oi.display = matchStruct(oi.display,guiGlobLI.goi.display);
[ex] = setDisplayFrequencies(ex);

end


function [ex] = matchStruct(ex,gex);
%%search gex structure for fields to use for matching ex structure

f1 = fields(gex);
for i1 = 1:length(f1)
    if isstruct(getfield(gex,f1{i1}))
        f2 = fields(getfield(gex,f1{i1}));
    else
        f2 = [];
        ex =  setfield(ex,f1{i1},getfield(gex,f1{i1}));
    end
    for i2 = 1:length(f2)
        if isstruct(getfield(getfield(gex,f1{i1}),f2{i2}))
            f3 = fields(getfield(getfield(gex,f1{i1}),f2{i2}));
        else
            f3 = [];
            ex =  setfield(ex,f1{i1},f2{i2},getfield(getfield(gex,f1{i1}),f2{i2}));
        end

        for i3 = 1:length(f3)
            if isstruct(getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3}))
                f4 = fields(getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3}));
            else
                f4 = [];
                ex =  setfield(ex,f1{i1},f2{i2},f3{i3},getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3}));
            end

            for i4 = 1:length(f4)
                if isstruct(getfield(getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3}),f4{i4}))
                    f5 = fields(getfield(getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3}),f4{i4}));
                else
                    f5 = [];
                    ex =  setfield(ex,f1{i1},f2{i2},f3{i3},r4{i4},getfield(getfield(getfield(gex,f1{i1}),f2{i2}),f3{i3},f4{i4}));
                end
            end
        end
    end
end


end

function [oi] =  displayRun(ex,oi,fields,rgcs,tcrs,juncs,syn,dat);

global guiGlobLI

r = oi.r;
oi.display.fieldCounter = 0;
ex.ret.retinalActivityType = 'stimulate';
%-Show report
if ~(mod(r-1,ex.display.reportFrequency ))
    if r>20
        times = dat.repTime(r-19:r)-dat.repTime(r-20:r-1);
        perMinute = 1/(mean(times)*24*60);
        perMinuteString = sprintf('Running %0.0f itterations per minute.',perMinute);
        phaseString  = sprintf('Itteration %d. Phase = %s',oi.r,oi.timing.phaseNames{oi.timing.phase});
        reportString = [phaseString newline perMinuteString];
        disp(reportString)

        if guiGlobLI.isGui
            guiGlobLI.app.textOut.Text = reportString;
        end
        drawnow


    end

    %checkForErrors(ex,oi,fields,rgcs,tcrs,juncs,syn)
    oi = showText(ex,oi);
end
%-Show fields
if ~(mod(r-1,ex.display.showFieldFrequency))
    oi.display.fieldCounter = oi.display.fieldCounter + 1;
    showFields(ex,oi,fields,syn)
    title(oi.display.axLGN2,sprintf('dLGN (width x depth) rep %d',r))
    if ex.display.plotCell
        if ex.display.plotCellCycle
            oi.display.plotRgcID = mod(oi.display.fieldCounter,ex.rgc.num)+1;
            oi.display.plotTcrID = mod(oi.display.fieldCounter,ex.tcr.num)+1;
        end
        if oi.display.plotRgcID
            skel = rgcs(oi.display.plotRgcID).skel;
            plotCell(ex,oi,fields,syn,skel,skel.synTroph);
        end
        if oi.display.plotTcrID
            plotCell(ex,oi,fields,syn,tcrs(oi.display.plotTcrID).skel);
        end
    end
    drawnow
end
title(oi.display.axLGN,sprintf('dLGN (width x length) rep %d',r))
drawnow
%-Show Waves
if ~(mod(r-1,ex.display.showWaveFrequency))
    showWave(ex,oi,fields)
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

for i = 1:ex.rgc.num
    
    [rgcs(i).skel] = runSkel(ex,oi,rgcs(i).skel,juncs,ex.rgc);    % 
    
    %%Add growth to volume
    [rgcs(i).skel fields, juncs] = addToFieldRGC(ex,oi,rgcs(i).skel,fields,tcrs,juncs);

    %%Retract
    [rgcs(i).skel,fields,juncs,syn] = shrinkCel(rgcs(i).skel,ex.rgc,syn,juncs,fields);
    
    %%Spread synaptic trophic signal
    if oi.timing.rgcSynapticRemodelingPhase
        [rgcs(i).skel syn.r2t] = runSynTroph(ex,rgcs(i).skel,syn.r2t,juncs.r2t);
    end
    

end

end

function  [skel ] = runSkel(ex,oi,skel,juncs,param)


    %%dump ex tips
    skel = cleanSkel(skel);

    %%Stabalize nodes
    skel = stabalizeNodes(skel,juncs);

    %%Distribute resources
    [skel] = distributeResources(ex,oi,param,skel);
    
    %%-drift growth
    skel.tips.vecs = normVec(skel.tips.vecs + ...
        randn(size(skel.tips.vecs)) .* repmat(oi.ut.aspect,[size(skel.tips.vecs,1) 1])...
        * param.growDeviation,param.step);
    
    %%Extension of new sprout from branch
    if oi.timing.rgcGrowthPhase
        if rand < param.sproutFrequency
            [skel] = sproutSkel(param,oi,skel);
        end
    end

    %%If growing tips
    if ~isempty(skel.tips.gro) %for each old tip, create a new tip that is part of skeleton

        %%Branch
        if rand < param.branchFrequency
            [skel] = branchTip(param,oi,skel);
        end

        %%Stop growing new tips
        skel = stopTips(ex,oi,skel,param);
        
        %%Grow
        [skel] = groCel(param,skel);
       
    end % 
       
   
end

function   [skel fields juncs tcrs] = addToFieldRGC(ex,oi,skel,fields,tcrs,juncs)

for t = 1:length(skel.tips.gro)

    %%Add to field
    nPos = skel.pos(skel.tips.gro(t),:);
    nPos(1:2) = nPos(1:2) + fields.rShift;
    nPos(3) = nPos(3) + fields.dShift;
    nPos = round(nPos);
    nInd = sub2ind(fields.size,nPos(1),nPos(2),nPos(3));
    fields.rgc(nInd) = skel.id;

    %%Form junction
    if ~oi.timing.intrinsicOnly
    tcrFid = fields.tcr(nInd);
    if tcrFid>0
        cNode = skel.tips.gro(t);
        other = tcrs(tcrFid).skel;
        [juncs jID fields] = addJunc(ex,oi,skel,juncs,cNode,other,fields);
        if ~isempty(jID)
        skel.junc(cNode) = jID;
        skel.stable(cNode) = 1;
        tcrs(juncs.r2t.cell2(jID)).skel.junc(juncs.r2t.node2(jID)) = jID;
        end
    end
    end

end
end

function   [skel fields juncs rgcs] = addToFieldTCR(ex,oi,skel,fields,rgcs,juncs)

for t = 1:length(skel.tips.gro)

    %%Add to field
    nPos = skel.pos(skel.tips.gro(t),:);
    nPos(1:2) = nPos(1:2) + fields.rShift;
    nPos(3) = nPos(3) + fields.dShift;
    nPos = round(nPos);
    nInd = sub2ind(fields.size,nPos(1),nPos(2),nPos(3));
    fields.tcr(nInd) = skel.id;

    %%Form junction
    if ~oi.timing.intrinsicOnly
        rgcFid = fields.rgc(nInd);
        if rgcFid>0
            cNode = skel.tips.gro(t);
            other = rgcs(rgcFid).skel;
            [juncs jID fields] = addJunc(ex,oi,skel,juncs,cNode,other,fields);
            if ~isempty(jID)
                skel.junc(cNode) = jID;
                skel.stable(cNode) = 1;
                rgcs(juncs.r2t.cell1(jID)).skel.junc(juncs.r2t.node1(jID)) = jID;
            end
        end
    end

end
end

function [skel,fields,juncs,syn] = shrinkCel(skel,param,syn,juncs,fields);

%Choose tips for retraction
ret = (skel.children == 0) & (skel.exists); % Find all tips
ret = ret & (rand(size(ret)) < param.probRetract); % allow to vary the probability of retraction if unstable
ret(skel.tips.gro) = 0; % dont retract tips that growing
ret(skel.tips.ret) = 0;
ret(skel.stable) = 0;
skel.tips.ret = find(ret); % make list of tips to retract

%newR = [];
isCleared = zeros(size(skel.tips.ret));
vInd = isCleared;
for t = 1:length( skel.tips.ret)
    rNode = skel.tips.ret(t); %get retracting node
    pNode = skel.p(rNode); %get parent
    isStable = skel.stable(rNode);

    if ~isStable %if retracting node is not stabilized

        %%Remove junction
        jID = skel.junc(rNode);
        if jID
            juncs.r2t.exists(jID) = 0;
            fields.junc(juncs.r2t.vInd(jID)) = 0;
            syn.r2t.exists(syn.r2t.juncID == jID) = 0;
        end

        %%Remove rNode from skeleton
        %newR = cat(1,newR,pNode);  %replace retracting node with parent node
        skel.exists(rNode) = 0;
        skel.children(pNode) = skel.children(pNode) - 1;
        skel.mResShip(pNode) = skel.mResShip(pNode)+skel.mResShip(rNode); %recover resources
        skel.mResDiffuse(pNode) = skel.mResDiffuse(pNode)+skel.mResDiffuse(rNode); %recover resources
        skel.sResShip(pNode) = skel.sResShip(pNode)+skel.sResShip(rNode);
        skel.sResDiffuse(pNode) = skel.sResDiffuse(pNode)+skel.sResDiffuse(rNode);

        isCleared(t) = 1;

        %%Remove rNode from rgc volume
        vInd(t) = fieldInd(skel.pos(rNode,:),fields);
    end
end
if skel.type == 1
shouldClear = vInd((fields.rgc(vInd) == skel.id) & (isCleared));
fields.rgc(shouldClear) = 0;
elseif skel.type == 2
shouldClear = vInd((fields.tcr(vInd) == skel.id) & (isCleared));
fields.tcr(shouldClear) = 0;
end
        
%skel.tips.ret = newR;
end

function [vInd] = fieldInd(pos,fields)
%%find lgn field volume index for given skeleton position
pos(:,1:2) = pos(:,1:2) + fields.rShift;
pos(:,3) = pos(:,3) + fields.dShift;
pos = round(pos);
vInd = sub2ind(fields.size,pos(:,1),pos(:,2),pos(:,3));

end

function [skel] = stopTips(ex,oi,skel,param);

if oi.timing.rgcGrowthPhase

    %%Stop at border
    dists = sqrt(sum(skel.pos(skel.tips.gro,1:2).^2,2));
    hitSides = ceil(dists) >= ex.field.radius;
    hitFloor = floor(skel.pos(skel.tips.gro,3)) <=1;
    hitCeiling = ceil(skel.pos(skel.tips.gro,3)) >= ex.field.depth;
    hitWall =  hitFloor | hitCeiling  | hitSides;

    %%Stop because too many nodes from root node
    tooLong = skel.steps(skel.tips.gro) > param.maxSteps;

    %%Stop because arbor too big
    skelSize = size(skel.pos,1);
    skelScale = max(0,skelSize / param.targetSize - 1); %normalize to 0 = target
    skelScale = min(skelScale * pi/2+pi/2,3/2*pi); %scale to pi/2 to 3/2 *pi
    retThresh = sin(skelScale)/2 + .5;
    tooBig = rand(length(skel.tips.gro),1)>retThresh;
    stopGrowing = hitWall | tooLong | tooBig;

else

    stopGrowing = skel.tips.gro*0+1;

end

skel.tips.vecs = skel.tips.vecs(~stopGrowing,:);
skel.tips.gro = skel.tips.gro (~stopGrowing); %Store surviving tips for next round
skel.tips.newRads = skel.tips.newRads(~stopGrowing,:);

end


function [skel] = cleanSkel(skel)
stillExists = skel.exists(skel.tips.gro)>0;%filter out dead nodes
skel.tips.gro = skel.tips.gro(stillExists);
skel.tips.vecs = skel.tips.vecs(stillExists,:);
skel.tips.newRads = skel.tips.newRads(stillExists);
end

function     [skel] = stabalizeNodes(skel,juncs);

skel.stable = (skel.children>1) | skel.locked;
jNodes = find(skel.junc>0); %% Stabalize strong junctions
if ~isempty(jNodes) %if skeleton has junctions, stabalize those nodes
    jIDs = skel.junc(jNodes);
    juncStrength = juncs.r2t.strength(jIDs);
    juncStrength(juncStrength<0) = 0;
    skel.stable(jNodes) = skel.stable(jNodes) + juncStrength;
end
end


function [oi rgcs tcrs fields juncs syn] = runTCRs(ex,oi,fields,rgcs,tcrs,juncs,syn)

for i = 1:ex.tcr.num
  
    %%Synaptic release onto tcr skeleton
    [oi.tcr skel] = receiveTransmission(ex,oi.tcr,tcrs(i).skel,juncs.r2t,syn.r2t,ex.tcr);

    %%Main cell growth function
    [tcrs(i).skel] = runSkel(ex,oi,tcrs(i).skel,juncs,ex.tcr);    % 
    
    %%Add growth to volume
    [tcrs(i).skel fields, juncs] = addToFieldTCR(ex,oi,tcrs(i).skel,fields,rgcs,juncs);


    %%Retract
    [tcrs(i).skel,fields,juncs,syn] = shrinkCel(tcrs(i).skel,ex.tcr,syn,juncs,fields);
    
    %%Spread synaptic trophic signal
    if oi.timing.rgcSynapticRemodelingPhase
        [tcrs(i).skel syn.r2t] = runSynTroph(ex,tcrs(i).skel,syn.r2t,juncs.r2t);
    end

    %%Form spines
    [oi tcrs(i).skel] = formSpines(ex,oi,tcrs(i).skel,rgcs,juncs,syn);

end

end

function [o skel] = receiveTransmission(ex,o,skel,j,s,param);

release = s.conR(:,skel.id);
rID = find(release>0);
if ~isempty(rID)
    jIDs = s.juncID(rID);
    postNodes = j.node2(jIDs);
    skel.pol(postNodes) = skel.pol(postNodes) + 1;
end
[skel.postSig] = moveUpDown(skel,ex.shift.postSig,skel.postSig);

decay = exp(-skel.steps/param.lengthConstant);
sumPol = sum(skel.pol .* decay);
skel.pol = skel.pol * exp(-1/param.timeConstant);
o.pol(skel.id) = sumPol + randn/10; %Copy root node polarity to oi.tcr.pol with some noise

end

function  [skel s] = runSynTroph(ex,skel,s,j);

if skel.type == 1
    weightRank = ex.rgc.weightRank;
    pullResFrac = ex.rgc.pullResFrac;
    jnodes = j.node1;
    synIDs = find((s.pre == skel.id) & (s.exists)); % Find synapses of RGC
    synResources = s.preResources;
else
    weightRank = ex.tcr.weightRank;
    pullResFrac = ex.tcr.pullResFrac;
    jnodes = j.node2;
    synIDs = find((s.post == skel.id) & (s.exists)); % Find synapses of RGC
    synResources = s.postResources;
end


%%Calculate synapse success
success = s.success(synIDs); % Pull success rate
[sortSuc idxSuc] = sort(success,'ascend'); % Rank synapses by success rate
scaleSuc = idxSuc/length(idxSuc); %ranks become zero to one
scaleSuc = (ones(size(scaleSuc)) * (1 - weightRank)) + ...
    (scaleSuc * weightRank); % Mix success rate with even distribution according to how much rank should be weighted
scaleSuc = scaleSuc/sum(scaleSuc);% ranks sum to 1

%%Move syn troph
jIDs = s.juncID(synIDs);
synNodes = jnodes(jIDs);
skel.synTroph(synNodes) = skel.synTroph(synNodes) + scaleSuc; %add success signal to skeleton
[skel.synTroph] = moveUpDown(skel,ex.shift.synTroph,skel.synTroph);
skel.synTroph(1) = 0; %destroy signal at root.

%%Pull synaptic resources from skeleton
resNeeded = ex.syn.r2t.resourceCap - synResources(synIDs);
nodeRes = skel.sResShip(synNodes) + skel.sResDiffuse(synNodes);

pullRes = nodeRes * pullResFrac;
pullRes = min(pullRes,resNeeded);

synResources(synIDs) = synResources(synIDs) + pullRes;
fromDiffused = min(pullRes,skel.sResDiffuse(synNodes));
fromShip = pullRes-fromDiffused;
skel.sResDiffuse(synNodes) = skel.sResDiffuse(synNodes) - fromDiffused;
skel.sResShip(synNodes) = skel.sResShip(synNodes) - fromShip;


if skel.type == 1
    s.preResources = synResources;
else
    s.postResources = synResources;
end

end

function [oi skel] = formSpines(ex,oi,skel,rgcs,juncs,syn,synIDs);

%set tips asside so field can be used for growing spines
holdTips = skel.tips;

synIDs = find((syn.r2t.post == skel.id) & (syn.r2t.exists)); % Find synapses of RGC
if ~isempty(synIDs)
    strongEnough = syn.r2t.postStrength(synIDs) > ex.syn.r2t.postStrengthTriggersSpine;
    strongJIDs = syn.r2t.juncID(synIDs(strongEnough));
    postNodes = juncs.r2t.node2(strongJIDs);
    jIDs = strongJIDs(skel.children(postNodes)<2); %rule for spine formation

    for fs = 1:length(jIDs)
        postNode = juncs.r2t.node2(jIDs(fs));
        postPos = skel.pos(postNode,:);
        preSkel = rgcs(juncs.r2t.cell1(jIDs(fs))).skel;
        preNode = juncs.r2t.node1(jIDs(fs));
        skel.tips.gro = postNode;
        lastPos = postPos;
        skel.hasSpine(postNode) =  skel.hasSpine(postNode) + 1;
        skel.tips.newRads = skel.rad(skel.tips.gro) * ex.tcr.spineTaper;
        for g = 1:10
            prePreNode = preSkel.p(preNode);
            nextPos = preSkel.pos(prePreNode,:);
            skel.tips.vecs = normVec(nextPos-lastPos,ex.tcr.step);
            [skel] = groCel(ex.tcr,skel);
            preNode = prePreNode;
            skel.hasSpine(skel.tips.gro) = skel.hasSpine(postNode) + 1;
            %%Long enough?
            spineL = sqrt((postPos(1)-nextPos(1)).^2+(postPos(2)-nextPos(2)).^2+(postPos(3)-nextPos(3)));
            if spineL>sqrt(3)
                break
            end
        end

    end
end

skel.tips = holdTips;


end



%%Spread resource
function [skel] = distributeResources(ex,oi,param,skel);

%%Synapse
sRes = skel.sResShip;
sRes(1)  = sRes(1) + param.synResourcePerItt;
skel.synTroph = skel.synTroph + rand(size(skel.synTroph)) * ex.shift.synTroph.noise; %add noise
[sRes extraSynRes] = moveUpDown(skel,ex.shift.synResources,sRes,skel.synTroph);
skel.sResShip = sRes;

skel.sResDiffuse = skel.sResDiffuse + extraSynRes;
skel.sResDiffuse = moveUpDown(skel,ex.shift.diffuse,skel.sResDiffuse);


%Morphology Troph
mRes = skel.mResShip;
if oi.timing.growAtSyn 
    skel.morphTroph = skel.synTroph;
else
    tipRes = mRes(skel.tips.gro);
    mRequest = 1./(1+tipRes);
    skel.morphTroph(skel.tips.gro) = skel.morphTroph(skel.tips.gro) + mRequest;
    skel.morphTroph = moveUpDown(skel,ex.shift.morphTroph,skel.morphTroph);
end

%%Morphology resource
mRes = mRes - param.cost.keepNode*0; % spend resources to sustain node
mRes(1) = mRes(1) + param.morphResourcePerItt;
skel.morphTroph = skel.morphTroph + rand(size(skel.morphTroph)) * ex.shift.morphTroph.noise; %add noise
[mRes extraMorphRes] = moveUpDown(skel,ex.shift.morphResources,mRes,skel.morphTroph);
skel.mResShip = mRes;

%%Diffuse resources
skel.mResDiffuse = skel.mResDiffuse + extraMorphRes;
skel.mResDiffuse = moveUpDown(skel,ex.shift.diffuse,skel.mResDiffuse);



end

function [res,extra] = moveUpDown(skel,param,res,sig)
%%Move resources (res) along skeleton according to signal (sig)
%%Rate of upstream (shiftUp) and downstream (shiftDown) shift is
%%independent


extra = res * 0; %vector to save all resources that go over cap if not returned to res


if param.useForceValue
    res(:) = param.forceValue;
else

if exist('sig','var')
    useSig = 1;
else
    useSig = 0;
end

%% Calculate caps relative to radii
hasCap = isfield(param,'cap');
if hasCap
    cap = (pi * skel.rad.^2) * param.cap; %radius based capacity of neurite
end


%%Get relationships bewteen nodes and parents
alive = find(skel.exists);
upStream = skel.p(alive);
upStream(1) = 1;
upChild = skel.children(upStream);
%[uniqueUp uIdx ] = unique(upStream);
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
    % uniqueUpRes = upRes(uIdx);

    %%Shift resources
    fromUp = res*0;
    fromDown = fromUp;
    toUp = fromUp;
    toDown = fromUp;
    returnToUp = fromUp;
    returnToDown = fromUp;

    %%Resources to move down 
    %fromUp(uniqueUp) = uniqueUpRes * param.shiftDown; % take from upstream to give to downstream
    fromUp(upStream) = upRes * param.shiftDown;
    toDown(alive(2:end)) = (upRes(2:end) .* weight(2:end) * param.shiftDown);% give to downstream
    
    %%Resources to move up
    fromDown(alive) = (liveRes * param.shiftUp); %take from downstream to give to upstream
    toUp(1:maxUp) = accumarray(upStream,liveRes  * param.shiftUp); %give to upstream from downstream

    if hasCap
       
        if param.releaseExtra
            %%Apply shifts but send over cap to extra vector
            resAll = res + toUp + toDown - fromUp - fromDown;
            res = min(resAll,param.cap);
            extra = extra + resAll-res;
        else
            %%Return over cap to up
            toDownCapped = min(toDown,cap);
            toDownOver = toDown-toDownCapped;
            returnToUp(1:maxUp) = accumarray(upStream,toDownOver(alive)); %give to upstream from downstream

            %%Return over cap to down
            toUpCapped = min(toUp,cap);
            toUpOver = toUp-toUpCapped;
            returnToDown(alive(2:end)) = (toUpOver(upStream(2:end)) .* weight(2:end));

            %%apply shifts including returning excess to source
            res = res + toUpCapped + toDownCapped + returnToUp + returnToDown - fromUp - fromDown;
        end

    else
        %%apply shifts without considering cap
        res = res + toUp + toDown - fromUp - fromDown;
    end


    %%Fade res
    res = res * param.fade;

end
end

end

function [skel] = sproutSkel(param,oi,skel)

oldT = skel.tips.gro;
options = find(skel.exists); %Find all nodes that exist
pick = options(ceil(rand * (length(options)-1))+1);
oldNumTips = length(oldT);
oldT(oldNumTips+1) = pick;
pos2 = skel.pos(pick,:);
pos1 = skel.pos(skel.p(pick),:);
vec = pos2-pos1;
changeVec = normVec(randn(1,3).*  oi.ut.aspect, param.step) * param.branchDeviation + vec * (1-param.branchDeviation);
skel.tips.vecs(oldNumTips+1,:) = normVec(vec - changeVec,param.step);
skel.tips.newRads(oldNumTips+1,1) = skel.rad(pick) * param.sproutTaper;
skel.stable(pick) = 1; %% stabilize branch point
skel.tips.gro = oldT;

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
    [y x d] = dispersePoints(200,1,num,ex.rgc.disperseReps,oi.display.axRetina);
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
    rgcs(i).skel.type = 1;
    rgcs(i).skel.pos(1,:) = [-1 * ex.field.radius rgcs(i).ax.start.x rgcs(i).ax.start.d];
    rgcs(i).skel.mResShip(1,1) = ex.rgc.startMResources;
    rgcs(i).skel.mResDiffuse(1,1) = ex.rgc.startMResources;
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

        rgcs(i).skel.tips.gro = 1;
        rgcs(i).skel.tips.vecs = [ex.rgc.step 0 0];
        rgcs(i).skel.tips.newRads = rgcs(i).skel.rad(1);
        for n = 1:L
            [rgcs(i).skel] = groCel(ex.rgc,rgcs(i).skel);
            rgcs(i).skel.pos(n,1) = ySteps(n);
            rgcs(i).skel.mResShip(end,1) = ex.rgc.startMResources;
        end
    
    else % two node shaft

        rgcs(i).skel.tips.gro = 1;
        newPos = [rgcs(i).ax.start.y rgcs(i).ax.start.x rgcs(i).ax.start.d];
        rgcs(i).skel.tips.vecs = newPos - rgcs(i).skel.pos(1,:);
        rgcs(i).skel.tips.newRads = rgcs(i).skel.rad(1);
        [rgcs(i).skel] = groCel(ex.rgc,rgcs(i).skel);
        rgcs(i).skel.tips.gro = [];
        rgcs(i).skel.tips.vec = [];

    end
end

end

function [oi tcrs] = makeTCRs(ex,oi,fields)


%% Make TCR cell bodies
if strcmp(ex.tcr.cb.distribution,'even')
    num = ex.tcr.num;
    [y x d] = dispersePoints(ex.field.radius,ex.field.depth,num,ex.tcr.disperseReps,oi.display.axRetina);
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
    tcrs(i).skel.type = 2;
    tcrs(i).skel.pos(1,:) = [tcrs(i).dend.start.y tcrs(i).dend.start.x tcrs(i).dend.start.d];
    tcrs(i).skel.rad(1,1) = 50;
    tcrs(i).skel.mResShip(1,1) = ex.tcr.startMResources;
    tcrs(i).skel.mResDiffuse(1,1) = ex.tcr.startMResources;
end

end


function [y,x,z] =  dispersePoints(radR,depthR,num,reps,ax)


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


function  plotTissue(ex,oi,rgcs,tcrs,syn,juncs)

showSkel = 0;

fig = oi.display.plot3DFig;
clf(fig)
ax = subplot(1,1,1,'Parent',fig);
set(ax,'NextPlot','add')
for i = 1:length(tcrs)
    cel = tcrs(i);
    exists = cel.skel.exists;
    nSize = 1 + 5 * cel.skel.rad;
    scatter3(ax, cel.cb.x, cel.cb.y,cel.cb.d,20,'o','MarkerFaceColor',[0 0 1],'MarkerEdgeColor',[0 0 0]);
    scatter3(ax,cel.skel.pos(exists,2),cel.skel.pos(exists,1),cel.skel.pos(exists,3),...
        nSize(exists),'o','markerfacealpha',.6,'markerfacecolor',[0 0 1],'markeredgecolor','none');
    if showSkel
        pos = formatSkelFor3DPlot(cel.skel);
        plot3(pos(:,:,2),pos(:,:,1),pos(:,:,3),'color',[0 0 .5])
    end
end

for i = 1:length(rgcs)
    skel = rgcs(i).skel;
    nSize = 1 + 5 * skel.rad;
    rgcScat(i) = scatter3(ax,skel.pos(skel.exists,2),skel.pos(skel.exists,1),skel.pos(skel.exists,3),...
        nSize(skel.exists),'o','markerfacealpha',.6,'markerfacecolor',[0 1 0],'markeredgecolor','none');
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

if 0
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

function plotCell(ex,oi,fields,syn,skel,sig,param)


if skel.type == 1
    nodeCol = [0 1 0];
    isAct = oi.rgc.act;
    synIDs = syn.r2t.pre;
elseif skel.type == 2
    nodeCol = [0 0 1];
    isAct = oi.rgc.act;
    synIDs = syn.r2t.post;

end
if isAct
    nodeCol(1) = 1;
end


%%Plot XY
ax = oi.display.axLGN;
pos = skel.pos(:,1:2);
pos = pos + fields.rShift;
nSize = 1 + 5 * skel.rad;
alive = skel.exists>0;
%scatter(ax,pos(2,2),pos(2,1),100,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',nodeCol);
scatSkel = scatter(ax,pos(alive,2),pos(alive,1),nSize(alive),'o','markeredgecolor','none','MarkerFaceColor',nodeCol);
scatter(ax,pos(alive & (skel.junc>0),2),pos(alive & (skel.junc>0),1),3,'o','markeredgecolor','none','markerfacecolor', [0 1 1]);

%%PlotSpines
hasSpine = (skel.hasSpine>0) & (alive);
scatSkel = scatter(ax,pos(hasSpine,2),pos(hasSpine,1),30,'o','markeredgecolor',[0 1 1],'MarkerFaceColor','none','LineWidth',1);


if sum(syn.r2t.exists)
    useS = syn.r2t.exists & ( synIDs == skel.id);
    inds = syn.r2t.vInd(useS );
    [y x z] = ind2sub(fields.size,inds);
    scatter(ax,x,y,ex.display.plotSynSize,'o','markeredgecolor',[1 1 1],'MarkerFaceColor',[1 0 0]);
end

if ex.display.plotSynTroph
    showSig = alive & (skel.synTroph>0);
    markerSize = skel.synTroph(showSig) * 10;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotMorphTroph
    showSig = alive & (skel.morphTroph>0);
    markerSize = skel.morphTroph(showSig) * 10;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotSynResources
    showSig = alive & (skel.sResShip>0);
    markerSize = skel.sResShip(showSig) *100/ex.shift.synResources.cap ;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotMorphResources
    showSig = alive & (skel.mResShip>0);
    markerSize = skel.mResShip(showSig) * 100/ex.shift.morphResources.cap ;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotSynResourcesDiffuse
    showSig = alive & (skel.sResDiffuse>0);
    markerSize = skel.sResDiffuse(showSig) *100/ex.shift.diffuse.cap ;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end

if ex.display.plotMorphResourcesDiffuse
    showSig = alive & (skel.mResDiffuse>0);
    markerSize = skel.mResDiffuse(showSig) * 100/ex.shift.diffuse.cap ;
    scatter(ax,pos(showSig,2),pos(showSig,1),markerSize,'o','markerfacecolor',[1 .5 0],'MarkerEdgeColor','none')
end


end


function  [oi tcrs] = growTCRs(ex,oi,fields,tcrs)

numPrimaries = ex.tcr.numPrimaries;
step = ex.tcr.step;
bD = ex.tcr.branchDeviation;

for i = 1:length(tcrs)


    %% Make primaries


    tcrs(i).skel.tips.gro = ones(numPrimaries,1);
    tcrs(i).skel.tips.vecs = normVec(randn(numPrimaries,3),step);
    tcrs(i).skel.tips.newRads = ones(numPrimaries,1) * ex.tcr.startRad;

    [tcrs(i).skel] = groCel(ex.tcr,tcrs(i).skel);
    tcrs(i).skel.stable(:) = 1; %Stabalize all primaries
    tcrs(i).skel.locked(:) = 1;

    for w = 1:1000
        if size(tcrs(i).skel.pos,1) > ex.tcr.targetSize %% grow more if less than target
            break
        end

        %%Distribute resources
        %[tcrs(i).skel] = distributeResources(ex,oi,ex.tcr,tcrs(i).skel);
        tcrs(i).skel.mResShip =  tcrs(i).skel.mResShip * 0 + 1;

        if isempty(tcrs(i).skel.tips.gro)
            [tcrs(i).skel] = sproutSkel(ex.tcr,oi,tcrs(i).skel);
        end

        %%Drift Growth
        vecs = tcrs(i).skel.tips.vecs;
        tcrs(i).skel.tips.vecs = normVec(vecs + ...
            randn(size(vecs)) .* repmat(oi.ut.aspect,[size(vecs,1) 1])...
            * ex.tcr.growDeviation,ex.tcr.step);

        %%Branch
        if rand < ex.tcr.branchFrequency
            [tcrs(i).skel] = branchTip(ex.tcr,oi,tcrs(i).skel);
        end

        %%Sprout
        if rand < ex.tcr.sproutFrequency
            [tcrs(i).skel] = sproutSkel(ex.tcr,oi,tcrs(i).skel);
        end

        %%Stop growing
        [tcrs(i).skel] = stopTips(ex,oi,tcrs(i).skel,ex.tcr);
       
        %%Grow
        [tcrs(i).skel] = groCel(ex.tcr,tcrs(i).skel);

   
       
    end

end

end

function [skel] = groCel(param,skel)

oldT = skel.tips.gro(:);
vecs = skel.tips.vecs;
newT = findSlots(skel.exists,length(oldT));
% 
% c = 0; %count new positions used
% for t = 1:length(oldT)
%     oldResources = skel.mResShip(oldT(t)) + skel.mResDiffuse(oldT(t));
%     enoughResources = oldResources>(param.cost.newNode + 4 * param.cost.keepNode);
% 
%     if enoughResources
%         c=c+1;
%         skel.tips.gro(t) = newT(c);
%         whatsLeft = oldResources - param.cost.newNode;
%         skel.mResShip(oldT(t),1) = whatsLeft * 1;
%         skel.mResShip(newT(c),1) = whatsLeft * 0;
%         skel.mResDiffuse(oldT(t),1) = 0;
%         skel.mResDiffuse(newT(c),1) = 0;        
%         skel.grew(c) = oldT(t);
%         skel.pos(newT(c),:) =  skel.pos(oldT(t),:) + vecs(t,:);
%         skel.rad(newT(c),1) = skel.tips.newRads(t);
%         skel.p(newT(c),1) = oldT(t);
%         skel.children(oldT(t)) = skel.children(oldT(t)) +1;
%         skel.steps(newT(c),1) = skel.steps(oldT(t))+1;
%         skel.stable(newT(c),1) = 0;
%         skel.children(newT(c),1) = 0;
%         skel.exists(newT(c),1) = 1;
%         skel.junc(newT(c),1) = 0;
%         skel.hasSpine(newT(c),1) = 0;
%         skel.locked(newT(c),1) = 0;
%         skel.sResShip(newT(c),1) = 0;
%         skel.sResDiffuse(newT(c),1) = 0;
%         skel.synTroph(newT(c),1) = 0;
%         skel.morphTroph(newT(c),1) = 0;
%         skel.pol(newT(c),1) = 0;
%         skel.postSig(newT(c),1) = 0;
%     end
% 
% %%Shift resources to new
% 

%%Find number of branches per tip
[uniqueT idxa idxb] = unique(oldT);
countU = histc(oldT,uniqueT);
countT = countU(idxb);

%%Check resources
oldResources = skel.mResShip(oldT) + skel.mResDiffuse(oldT);
enoughResources = oldResources>(param.cost.newNode .* countT + 4 * param.cost.keepNode);
whatsLeft = oldResources - param.cost.newNode;
useT = find(enoughResources);
if ~isempty(useT)
useOldT = oldT(useT);
useNewT = newT(1:length(useT));

%%Create new tips
skel.tips.gro(useT) = useNewT;
skel.mResShip(useOldT,1) = whatsLeft(useT) * 0;
skel.mResShip(useNewT,1) = whatsLeft(useT) ./countT(useT);
skel.mResDiffuse(useOldT,1) = 0;
skel.mResDiffuse(useNewT,1) = 0;
skel.grew(useT) = useOldT;
skel.pos(useNewT,:) =  skel.pos(useOldT,:) + vecs(useT,:);
skel.rad(useNewT,1) = skel.tips.newRads(useT);
skel.p(useNewT,1) = useOldT;
skel.children(useOldT) = skel.children(useOldT) + countT(useT);
skel.steps(useNewT,1) = skel.steps(useOldT)+1;
skel.stable(useNewT,1) = 0;
skel.children(useNewT,1) = 0;
skel.exists(useNewT,1) = 1;
skel.junc(useNewT,1) = 0;
skel.hasSpine(useNewT,1) = 0;
skel.locked(useNewT,1) = 0;
skel.sResShip(useNewT,1) = 0;
skel.sResDiffuse(useNewT,1) = 0;
skel.synTroph(useNewT,1) = 0;
skel.morphTroph(useNewT,1) = 0;
skel.pol(useNewT,1) = 0;
skel.postSig(useNewT,1) = 0;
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

function   [skel] = branchTip(param,oi, skel);

oldT = skel.tips.gro;
if ~isempty(oldT)
    bD = param.branchDeviation;
    pick = ceil(rand* length(oldT));
    oldNumTips = length(oldT);

    oldT(oldNumTips+1) = oldT(pick);

    changeVec = normVec(randn(1,3).*oi.ut.aspect,param.step) * bD + skel.tips.vecs(pick,:) * (1-bD);
    skel.tips.vecs(pick,:) =  normVec(changeVec,param.step);
    skel.tips.vecs(oldNumTips+1,:) = normVec(skel.tips.vecs(pick,:) - changeVec,param.step);

    oldRad = skel.tips.newRads(pick);
    skel.tips.newRads(pick,1) = oldRad * param.branchTaper;
    skel.tips.newRads(oldNumTips+1,1) = oldRad * param.branchTaper;

    skel.stable(oldT(pick)) = 1;
    skel.tips.gro = oldT;
end
end

function [oi rgcs fields] = growRGCs(ex,oi,fields,rgcs,tcrs)

step = ex.rgc.step;
for i = 1:length(rgcs)

    %% Grow tips

    bD = ex.rgc.branchDeviation;
    numPrimaries = ex.rgc.numPrimaries;
    L = length(rgcs(i).skel.exists);
    newRads = ones(numPrimaries,1) * ex.rgc.startRad;
    vecs = normVec(randn(numPrimaries,3),step);
    rgcs(i).skel.tips.gro = ones(1,numPrimaries) * L;
    rgcs(i).skel.tips.vecs = vecs;
    rgcs(i).skel.tips.newRads = newRads;

    [rgcs(i).skel] = groCel(ex.rgc,rgcs(i).skel);
    rgcs(i).skel.stable(:) = 1; %Stabalize all primaries
    rgcs(i).skel.locked(:) = 1;


    for r = 1:ex.rgc.growSteps

        %%Distribute resources
        [rgcs(i).skel] = distributeResources(ex,oi,ex.rgc,rgcs(i).skel);

        %%Branch
        if rand < ex.rgc.branchFrequency
            [rgcs(i).skel] = branchTip(ex.rgc,oi,rgcs(i).skel);
        end

        %%Grow
        [rgcs(i).skel] = groCel(ex.rgc,rgcs(i).skel);

        %%Stop growing
        [rgcs(i).skel] = stopTips(ex,oi,rgcs(i).skel,ex.tcr);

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
    skel.tips.gro = tips;
    skel.tips.vecs = vecs;
    skel.tips.newRads = skel.rad(tips);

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
fields.size = size(fields.vol);


end

function [fields] = refreshFields(ex,oi,fields,tcrs,rgcs)


fields.tcr = fields.vol;
for i = 1:length(tcrs);
    pos = tcrs(i).skel.pos(tcrs(i).skel.exists>0,:);
    fields.tcr(fieldInd(pos,fields)) = i;
end

fields.rgc = fields.vol;
for i = 1:length(rgcs);
    pos = rgcs(i).skel.pos(rgcs(i).skel.exists>0,:);
    fields.rgc(fieldInd(pos,fields)) = i;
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
if exist('syn','var')
    liveSyn = find(syn.r2t.exists);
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
image(oi.display.axLGN,uint8(sumCol * contrast));

%%Show XD %%%%%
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
image(oi.display.axLGN2,permute(uint8(sumCol * contrast),[2 1 3]));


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

%%activate RGCs
oi.rgc.pol = oi.rgc.pol * .5;
oi.rgc.pol = oi.rgc.pol + fields.ret.locActive(oi.rgc.localScaledInd);
oi.rgc.act = oi.rgc.pol > oi.rgc.thresh;

elseif strcmp(lower(ex.ret.retinalActivityType),'stimulate')

    intensity = 1;
    fields.ret.locActive = fields.ret.locActive * .9;
    if  oi.ret.stim.dim == 1;
        fields.ret.locActive(oi.ret.stim.ind,:) = intensity;
        oi.ret.stim.ind = oi.ret.stim.ind+1;
        if oi.ret.stim.ind>size(fields.ret.locActive,1)
            oi.ret.stim.ind = 1;
            oi.ret.stim.dim = 2;
        end
    elseif oi.ret.stim.dim ==2
        fields.ret.locActive(:,oi.ret.stim.ind) = intensity;
        oi.ret.stim.ind = oi.ret.stim.ind+1;
        if oi.ret.stim.ind>size(fields.ret.locActive,2)
            oi.ret.stim.ind = 1;
            oi.ret.stim.dim = 1;
        end
    end

%%activate RGCs
oi.rgc.pol = oi.rgc.pol + fields.ret.locActive(oi.rgc.localScaledInd);
oi.rgc.act = oi.rgc.pol > 0.5;
oi.rgc.pol(oi.rgc.act) = 0;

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

    %%activate RGCs
oi.rgc.pol = oi.rgc.pol * .5;
oi.rgc.pol = oi.rgc.pol + fields.ret.locActive(oi.rgc.localScaledInd);
oi.rgc.act = oi.rgc.pol > oi.rgc.thresh;

end





%%Adjust thresh
if ~oi.timing.funcOnly
oi.rgc.actHist = oi.rgc.actHist * ex.rgc.memAct + (1 - ex.rgc.memAct) * oi.rgc.act;
adjustThreshold = ex.rgc.threshAdjust - 2 * (oi.rgc.actHist > ex.rgc.actTarget) * ex.rgc.threshAdjust;
oi.rgc.thresh = oi.rgc.thresh - adjustThreshold;
oi.rgc.thresh(oi.rgc.thresh<0) = 0;
end


end

function showWave(ex,oi,fields)

if ex.display.showDat.axRetina
    ax = oi.display.axRetina;

    cla(ax)

    retCol = fields.ret.locActive;
    retCol = uint8(cat(3,retCol *300,retCol *100, retCol *10));
    image(ax,retCol )
    fire = oi.rgc.act>0;
    scatter(ax, oi.rgc.upScaledX(~fire),oi.rgc.upScaledY(~fire),...
        10,'markerfacecolor',[0 .7 0],'markeredgecolor',[0 .1 .1],'LineWidth',.5);
    scatter(ax, oi.rgc.upScaledX(fire),oi.rgc.upScaledY(fire),...
        20,'markerfacecolor',[1 1 0],'markeredgecolor',[.1 .1 0],'LineWidth',.5);
    ylim(ax,[1 size(fields.ret.locActive,1)])
    xlim(ax,[1 size(fields.ret.locActive,2)])
    title(ax,sprintf('retinal activity. time = %d',oi.r));

end

end

function [tweakI] = tweakSum(sumI,ex)

tweakI = sumI;
tweakI = tweakI/ex.field.depth;
tweakI = tweakI.^.4;
tweakI = tweakI * 205;
maskI = (tweakI>0)*50;
tweakI = tweakI + maskI;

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

sID = [];

cPos = skel.pos(cNode,:);
oPos = other.pos;
dists = sqrt((oPos(:,1)-cPos(1)).^2 + (oPos(:,2)-cPos(2)).^2 + (oPos(:,3)-cPos(3)).^2);
minDist = min(dists);
if minDist <= ex.junc.maxDist
    oNode = find(dists==minDist,1);
    if other.junc(oNode)==0
        sID = findSlots(juncs.r2t.exists,1);
        juncs.r2t.numJuncs = juncs.r2t.numJuncs + 1;

        if skel.type == 1
            juncs.r2t.cellType1(sID,1) = skel.type;
            juncs.r2t.cellType2(sID,1) = other.type;
            juncs.r2t.cell1(sID,1) = skel.id;
            juncs.r2t.cell2(sID,1) = other.id;
            juncs.r2t.node1(sID,1) = cNode;
            juncs.r2t.node2(sID,1) = oNode;
        else
            juncs.r2t.cellType1(sID,1) = other.type;
            juncs.r2t.cellType2(sID,1) = skel.type;
            juncs.r2t.cell1(sID,1) = other.id;
            juncs.r2t.cell2(sID,1) = skel.id;
            juncs.r2t.node1(sID,1) = oNode;
            juncs.r2t.node2(sID,1) = cNode;
        end
       
        oPos2 = oPos(oNode,:);
        other.skel.junc(oNode) = sID;       
        juncs.r2t.pos(sID,:) = (cPos + oPos2)/2;
        juncs.r2t.weight(sID,1) = 0;
        juncs.r2t.strength(sID,1) = ex.junc.r2t.startStrength;
        juncs.r2t.syn(sID,1) = 0;
        juncs.r2t.exists(sID,1) = 1;

        [vInd] = fieldInd(juncs.r2t.pos(sID,:),fields);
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
if ex.display.showDat.axMapping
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
end

%%Plot variance over time
if ex.display.showDat.axPosVar
    ax = oi.display.axPosVar;
    cla(ax)
    yyaxis(ax,"left")
    plot(ax,dat.collectR(1:dat.c),dat.tcr.meanPosVar(1:dat.c),'color',[.2 .2 1]);
    title(ax,'inputs to TCR')
    ylabel(ax,'variance')
    xlim(ax,[0 oi.r])
    yyaxis(ax,'right')
    plot(ax,dat.collectR(1:dat.c),dat.tcr.rmseCb2rfErr(1:dat.c),'color',[1 .3 0]);
    ylabel(ax,'cb vs rf ')
end

%%Plot TCR RF to CB
if ex.display.showDat.axTCRcbVsRF
    ax = oi.display.axTCRcbVsRF;
    cla(ax)
    scatter(ax,oi.tcr.cb2cb(:) ,oi.tcr.rf2rf(:),'k');
    title(ax,'TCR pairs cb2cb vs rf2rf')
    xlabel(ax,'cb to cb')
    ylabel(ax,'rf to rf')
    xlim(ax,[0 1])
    ylim(ax,[0 1])
end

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


%%Plot Ret color space
if ex.display.showDat.axRetColorSpace
    ax = oi.display.axRetColorSpace;
    image(ax,uint8(fields.ret.colorSpace * 256))
    set(ax,'YDir','normal')
end

%Plot LGN
if ex.display.showDat.axLGNColorSpace
    ax = oi.display.axLGNColorSpace;
    image(ax,uint8(tcrCol*256/(max(tcrCol(:)))))
    set(ax,'YDir','normal')
end

end

function showCon(ex,oi,syn)

if ex.display.showDat.axConGraph
    ax = oi.display.axConGraph;
    con = syn.r2t.con;
    maxCon = max(con(:));
    if maxCon>0
        showConI = con * 200/maxCon + (con>0) * 10;
        focus = sum(sum(con.^2))/sum(con(:))^2;
    else
        showConI = con;
        focus = 0;
    end

    image(ax,showConI);
    colormap(ax,oi.display.jetMap);
    title(ax,sprintf('maxCon = %0.2f. Focus = %0.2f',maxCon,focus));
end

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


if ex.display.showDat.axMatchRT
    ax = oi.display.axMatchRT;
    image(ax,showMatchRT)
    title(ax,sprintf('cc meanMax = %0.2f',meanMaxTCR))
    colormap(ax,cmap);
end

if ex.display.showDat.axMatchRR
    ax = oi.display.axMatchRR;
    image(ax,showMatchRR)
    title(ax,sprintf('cc RGCs'))
    colormap(ax,cmap);
end

if ex.display.showDat.axMatchTT
    ax = oi.display.axMatchTT;
    image(ax,showMatchTT)
    title(ax,sprintf('cc TCRs'))
    colormap(ax,cmap);
end

if ex.display.showDat.axRGCDistToCC
    ax = oi.display.axRGCDistToCC;
    showIt = find(oi.rgc.cb2cb>0);
    scatter(ax,oi.rgc.cb2cb(showIt),matchRR(showIt),'k')
    xlim(ax,[0 max(oi.rgc.cb2cb(:))]);
    ylim(ax,[0 1]);
    title(ax,sprintf('RGC cb2cb vs CC'))
end

end


function [oi] = showText(ex,oi)

if ex.display.showDat.axText1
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

end

function   plotSynStrength(ex,oi,s);

if ex.display.showDat.axSynStrength
    ax = oi.display.axSynStrength;
    scatter(ax,s.preStrength(s.exists),s.postStrength(s.exists),'k')
    ylim(ax,[0 1])
    xlim(ax,[0 1])
    title(ax,sprintf('syn strength #%d',sum(s.exists)))
    xlabel(ax,'pre')
    ylabel(ax,'post')
end


if ex.display.showDat.axSynResources
    ax = oi.display.axSynResources;
    scatter(ax,s.preResources(s.exists),s.postResources(s.exists),'k')
    ylim(ax,[0 ex.syn.r2t.resourceCap])
    xlim(ax,[0 ex.syn.r2t.resourceCap])
    title(ax,sprintf('syn resources'))
    xlabel(ax,'pre')
    ylabel(ax,'post')
end

if ex.display.showDat.axSynAge
    ax = oi.display.axSynAge;
    scatter(ax,s.age(s.exists),s.postStrength(s.exists),'k')
    ylim(ax,[0 1])
    xlim(ax,[0 oi.r])
    title(ax,sprintf('syn age vs strength'))
    xlabel(ax,'age')
    ylabel(ax,'strength')
end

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
juncs.r2t.vInd = [];

end

function [juncs syn] = addSyn(ex,oi,juncs,syn,jID)

sID = findSlots(syn.r2t.exists,length(jID));
juncs.r2t.syn(jID) = 1;
juncs.r2t.strength(jID) = 1;
juncs.r2t.stable(jID) = 1;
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








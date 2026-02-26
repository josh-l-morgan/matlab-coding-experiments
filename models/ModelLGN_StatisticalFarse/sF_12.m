
clear all
subplot(1,1,1)

%% World size
fsize = [25 25 25];
typeNum = [10 5  0];
weightModel = 1;  %0 = weights from anatomy, 1 = even distribution , 2 = random distribution. 

%% Timing
startSyn = 500; % time to start synapse formation
startActivity = 500;
startReward = 500;
startNacentOnContact = 100; %rep at which process stops and forms nacent synapse at every opportunity

%% Self Regulation
maxWeight = 2; %maximum Weight of synapse
minWeight = 0.2; %minimum weight before synapse eliminates

%%Synaptic homeostastis
exciteTarget = [20 20 20];
inhibTarget = [1 1 1];
releaseTarget = [10 10 10]; %maximum synaptic release for each cell.
regPost = .2; % reduce post synaptic weight if over excited/inhibited
regPre = .2; % reduce presynapt weight if too many release sites.

%%Synaptic postive feedback
rewardPre = 0.0;
rewardPost = 0.1;
rewardWindow = 3; % number of spike windows available for reward.  Window of 1 only rewards simultaneuous (fire - syn - fire?) firing 

% rewardThresh = .3; %minimum presynaptic previous activity for reward
% preAcFallOff = 0.5; %fall off of presynapt reward window

%%Regulate firing rate by adjusting threshold within some range
typeFireTarget = [.1 .01 .01]; %proportion of time firing during burst
typeMinThresh = [10 10 10]; %smallest allowed cell threshold
typeMaxThresh = [200 200 200]; %largest allowed cell threshold
regThresh = 5; % amount threshold changes to track firing rate. 


%% Growth behavior

maxGrow = [5 5 5]; % target number of growth cones (does not limit branching)
turnRate = [.2 .7 .7];
branchRate = [.01 .01 .01];

%% Retraction behavior
punishHomoBump = [.1 .1 .1]; % amount from 1 (max) subtracted from growth
punishTrappedTip = .3;
rewardPartnerBump = [.05 .05 .05]; %amount to add to growth when forms potential synapse
collapseLength = 3; % voxels for process to colapse after touching self
tipEliminationRate = .01; %rate at which stable tips retract
cellFill = [.6 .6 .6]; %proportion of maximum average size cell can grow to before destabilization
punishTooBig = 1; %probability of tip retract when cell is twice its target size.

%% Form Synapses
nacentFormation = 0.01;
nacentElimination = 0.01;
buildSynapseSpeed = .3; % fraction of synapse to be added at each itteration when converting from nacent
prePost = [1 2; 1 3; 3 2]; %define pre and post synaptic potential relationships
prePostSign = [1 ; 1; -1];
convertSynFrac = .5; % nacent to synapse

%% Pattern Activity Input
driveType = 2; % 1 = scrambled waves, 2 = waves, 3 = scrambled spikes.
burstWidth = 10; %potential spikes per burst
driveCells = 1:typeNum(1); %which cells to drive
sponFire = [.5 0 0]; %sponteneous firing rate (if random)
driveWindow = 1.5; %range of overlapping probabilities of neightbors firing
driveExponent = .1; % 1 = linear fall off of probability of firing with distance from drive center


%% Ephys
overShoot = -1;
memDropOff = 0.5;  % multiply times membrane potential each itteration. 
synNoise = 0.01; % synaptic noise




%% Report on 
%{
exciteTarget, inhibTarget, releaseTarget, synNumber, 
synWeights, cellThresh, firing rate

%}
%% Other Cell type characteristics
startTypePos={[1 fsize(1)], [1 fsize(1)], [ 1 fsize(1)]};

%types recognized for potential synapse
type(1).con = [2 3];
type(2).con = [1 3];
type(3).con = [1 2];

type(1).color = [0 1 0];
type(2).color = [0 0 1];
type(3).color = [1 0 0];

%% Maintenance variables
showCellsInterval = 10000;
numFires = length(driveCells)*2*burstWidth ; % Number of times to fire per cycle


%% Questions
%{
1) should stable potential synapse spontaneously convert to nacent
synapses? A) only Rarely
%}
%% Definitions
%{
Potential synapse - two voxel mutual identifyer that allows for synapse
where appropriate cell types are touching

Nacent Synapse - site of communication between cells. Nacent synapse will
prevent process retraction, but is more susceptable to elimination and will
have a hard time driving cell to threshold?

%}
%% Behaviors
%{
Retraction - Tip retracts when trapped or when bumps self type too many
times. Retraction is blocked by branch points and synapses.

Extension - Each cell gets fixed number of growth points at any given time.
Growth is a random walk that is blocked by proximity to self type.

Synapse formation -
%}

%% Notes
%{
 To create sepearate axons and dendrites, create seprate cell types
and then keep list of fused arbors to be referenced during activity.
and during the initial positioning of cell locked starts.

For cell types that can make reciprical synspses, direction definition
should be defined at nascent?
%}

%% Create data structures
cellNum = sum(typeNum);
sumFire = zeros(cellNum, numFires);

conGraph = zeros(cellNum,cellNum);
wGraph = conGraph;
exGraph = conGraph;
inhibGraph = conGraph;
sumMem = zeros(1,cellNum);

%permDrive = perms(driveCells);
cellSize = ones(1,cellNum);



%% Fields
iField = zeros(fsize); %field of cell indexes
gField = iField; %field of growth cones
dField = iField; %field that records previous direction of growth
tField = iField; %field of cell types.
tipField = iField; %field of stable terminals
lField = iField; %field of locked voxels
rField = iField; %retraction field
pField = double(iField); %field of potential synapses -voxels with partners ids listed
nField = iField; %nacent synapses
sField = iField; % synapses (define pre post)
wField = double(iField); %define synaptic weights
aField = double(iField); % activity in one itteration
bField = double(iField); % remember burst Activity
pField = double(iField); % mark tips of primary processes.
preAcField = double(iField); %remember presynaptic activity.
R = iField;
G = iField;
B = iField;


colormap gray(256)

%% start weights
%totSynNum = 
if weightModel == 0;
    conGraph = zeros(cellNum,cellNum);
    wGraph = conGraph * 0;
elseif weightModel == 1;
    conGraph = ones(cellNum,cellNum) * 10;
    wGraph = conGraph * max(1,maxWeight/2);
elseif weightModel == 2;
    conGraph = rand(cellNum,cellNum)*2 * 10;
    wGraph = conGraph * max(1,maxWeight/2);

end


%% generate cell properties.

conBack = zeros(sum(typeNum),sum(typeNum));
cN = 0;
ampColor = zeros(cellNum+1,3);
for t = 1:length(typeNum)
    for c = 1:typeNum(t)
        cN = cN+1;
        typeList(cN) = t;
        cell(cN).type = t;
        %             cell(cN).color = type(t).color .*  rand(1,3) + type(t).color + ...
        %             rand(1,3);
        cell(cN).color = [1 1 1];
        if c == 1
            ampColor(cN+1,:) = type(t).color;
        end
        cell(cN).maxGrow = maxGrow(t);
        maxGrowList(cN) = cell(cN).maxGrow ;
        conBack(cN,:) = conBack(cN,:) + mod(t,2);
        conBack(:,cN) = conBack(:,cN) + mod(t+1,2);
        cell(cN).sponFire = sponFire(t);
        cellSpon(cN) = sponFire(t);
        cellThresh(cN) = typeMinThresh(t);
        cellTargetSize(cN) = prod(fsize)/length(typeNum)/typeNum(t)/2* cellFill(t);
        fireTarget(cN) = typeFireTarget(t);
        
    end
end

randColor = cat(1,[0 0 0],cell.color); % get colors

cellMinThresh  = typeMinThresh(typeList);
cellMaxThresh = typeMaxThresh(typeList);

lookupType = cat(2,0,typeList);
conBack = conBack==1;
image(conBack*100)
cellMem = zeros(1,cellNum);
fireHist = zeros(cellNum,numFires);

%% generate cell positions

for c = 1:length(cell)
    t = cell(c).type;
    yRange = startTypePos{t};
    pos = rand(1,3) .* [(yRange(2)-yRange(1)) fsize(2) fsize(3)];
    pos = fix(pos) + [yRange(1) 1 1];
    iField(pos(1),pos(2),pos(3)) = c;
    gField = iField; %growth field
end
lField = iField;  % lock cell positions


%% START SIMULATION
r = 0; %count reps
stopOnContact = 0; %do not stop on contact by default
runReward = 1;
while 1
    tic
    
    r = r+1;
    %if r == 500, return,end
    
    %% Check stage
    if r == startNacentOnContact;
        stopOnContact = 1;
    end
    if r == startReward
        runReward = 1;
    end
    
    if weightModel == 0
    
    %% find types, size ext
    tField = lookupType(iField+1);
    iVals = iField(iField>0);
    if ~mod(r,20)
        cellSize = hist(iVals,[1:cellNum]-.5);
    end
    
    %% add to grow field
    growIDs = iField(gField>0);
    hGrowIDs = hist(growIDs,[1:cellNum]-.5);
    shouldGrowMore = maxGrowList - hGrowIDs;
    makeGrow = find(shouldGrowMore>0);
    for g = 1:length(makeGrow);
        gInd = find(iField == makeGrow(g));
        if ~isempty(gInd)
            gField(gInd(fix(rand * length(gInd))+1)) = 1;
        end
    end
    
    
    %% Spontaneously convert potential synapses to nacent synapses
    newNacent = find((rand(fsize).* double((pField>0)& (sField ==0))) > (1- nacentFormation));
    nField(newNacent) =  1;
    nField(pField(newNacent)) = 1;
    
    %% Spontaneously eliminate nacent synapses
    noNacent = find((rand(fsize).* double(nField>0)) > (1 - nacentElimination));
    nField(noNacent) =  0;
    nField(pField(noNacent)) = 0;
    
    %% Grow
    growList = find(gField>0);
    [aNothing reorder] = sort(rand(length(growList),1));
    growList = growList(reorder);
    
    
    trackG = growList*0;
    for g = 1:length(growList)
        
        oldDir = dField(growList(g)); % get old direction from direction matrix
        oldDir = oldDir * (rand > turnRate(tField(growList(g))));
        [seen gind] = see6(growList(g),fsize);
        isOpen = iField(seen)==0;
        openVox = seen(isOpen);
        gind = gind(isOpen); % filter direction options by openings
        
        
        if ~isempty(openVox)
            findDir = find(gind == oldDir); %is the old direction available
            if ~isempty(findDir) %use old direction
                chooseDir = findDir;
            else %pick new direction
                chooseDir = fix(rand*length(openVox))+1;
            end
            picked = openVox(chooseDir); %potential new position
            newDir = gind(chooseDir);
            id = iField(growList(g));
            selfType = cell(id).type;
            
            %%choose to brach
            branchNow = (branchRate(selfType)>rand) & (hGrowIDs(id)< (maxGrow(selfType)*2));
            
            %%Check new possition (filipodial exploration)
            check = see6(picked,fsize); %look around new potential position
            foundType= tField(check);
            homo = sum(foundType == selfType);
            
            %%move
            if homo==1
                %execute move
                iField(picked) = id;
                tField(picked) = selfType;
                gField(picked) = gField(growList(g)); %% actual move
                dField(picked) = newDir; %direction taken to get to that vox
                if ~branchNow
                    gField(growList(g)) = 0;
                end
                branchNow = 0;
                %tipField(growList(g)) = 0;
                
                %%for synapse
                partnerType = type(selfType).con;
                couldConnect = foundType*0;
                for pT = 1:length(partnerType)
                    couldConnect = couldConnect + (foundType == partnerType(pT));
                end
                if sum(couldConnect)
                    conList = find(couldConnect>0);
                    conTarg = conList(fix(rand*length(conList))+1);
                    conInd = check(conTarg); %retreive position of connection
                    if ~pField(conInd)
                        
                        %%Make potential synapse
                        pField(conInd) = picked;
                        pField(picked) = conInd;
                        newGrowVal = gField(picked)+(rewardPartnerBump(selfType) * 2 * rand);
                        gField(picked) = newGrowVal;
                        
                        if stopOnContact % stop growth and stabalize terminal
                            %tipField(picked) = 1;
                            gField(picked) = 0;
                            nField(picked) = 1;
                            nField(conInd) = 1;
                            
                        end
                        
                        
                    end
                end
            else
                newGrowVal = gField(growList(g))-(punishHomoBump(selfType) * 2 * rand * homo);
                gField(growList(g)) = newGrowVal; %self bump reduces growth
                if newGrowVal<=0;
                    %tipField(growList(g)) = 1; % create tip if this is the end
                end
                
            end
        else % if no open position
            gField(growList(g)) = gField(growList(g))-(punishTrappedTip * 2 * rand); % eleimate trapped growth cone.
            %tipField(growList(g)) = 1;
        end
    end
    
    %% RETRACT
    
    %%Remove from low growth
    lowG = find(gField<0);
    rField(lowG) = 1;
    
    %%Remove random tips
    rField((rand(fsize)< tipEliminationRate) & (tipField>0))=100;
    
    %%Remove from size stress
    lookupSizeStress = cat(2,0,cellSize./cellTargetSize).^5;
    stressField = lookupSizeStress(iField+1);
    rField((rand(fsize)< (punishTooBig*stressField)) & (tipField>0))=1;
    
    
    %%Retract
    retList = find(rField>0);
    gField(retList) = 0;
    [aNothing reorder] = sort(rand(length(retList),1));
    retList = retList(reorder);
    %retList = [];
    
    for g = 1:length(retList)
        clearVox = retList(g);
        id = iField(clearVox);
        seen = see6(clearVox,fsize);
        selfVox = seen(iField(seen)==id);
        oldR = rField(clearVox);
        rField(clearVox) = 0; %clear retraction field
        
        
        gField(clearVox) = 0; %clear grow field
        stopEarly = 1; %detect if stops before clearing
        if length(selfVox) == 1 %if you are a terminal (only see one vox)
            if nField(clearVox)<=0; %if there is a nacent synapse
                if abs(sField(clearVox))<1 %if there is no synapse
                    if 1%~lField(selfVox) % if voxel is not locked
                        
                        iField(clearVox) = 0; %clear id field
                        tField(clearVox) = 0; %clear type field
                        tipField(clearVox) = 0;
                        newR = max(0,oldR - 1/collapseLength);
                        rField(selfVox) =newR; % new position of retraction bulb
                        if newR<=0
                            tipField(selfVox) = 1;
                        else
                            stopEarlly = 0;
                        end
                        
                        
                        if newR == 0; %finished retracting
                            stopEarly = 1;
                        end
                        
                        if pField(clearVox)>0; % if site has potential synapse
                            conTo = pField(clearVox); % get the connected
                            nField(clearVox) = 0; %delete other half of nacent synapse
                            nField(conTo) = 0; % delete potential synapse
                            
                            pField(clearVox) = 0; %delete other half of nacent synapse
                            pField(conTo) = 0; % delete potential synapse
                            
                            sField(clearVox) = 0;
                            sField(conTo) = 0;
                            
                            wField(clearVox) = 0;
                            wField(conTo) = 0;
                            
                        end % if there is a potential synapse to deal with
                        
                    else % if vox is locked
                        stopEarly = 1;
                    end
                else % if there is a synapse
                    stopEarly = 1;
                end
                
            else
                stopEarly = 1;
            end
        else% if clearVox is a terminal
            tipField(clearVox) = 0;
        end
        if stopEarly
            %tipField(selfVox) = 1;
        end
        
        
    end %loop all retractions
    
    
    
    %% FORM SYNAPSE
    if r>=startSyn;
        
        for c = 1:cellNum  %scale nacent values to reflet fraction for cell
            cellNacent = find( (nField>0) & (iField == c));
            nField(cellNacent) = 1/length(cellNacent);
        end
        
        favList = [];
        for c = 1:cellNum  %scale nacent values to reflet fraction for cell
            cellNacent = find( (nField>0) & (iField == c)); %find all nacent
            if ~isempty(cellNacent)
                conTo = pField(cellNacent); %find nacent partners
                frac = nField(conTo); %find nacent partner values
                [sortFrac fracOrder] = sort(frac,'descend');
                fav = fracOrder(1:fix(length(fracOrder)*convertSynFrac)+1); %choose top half
                favList = cat(1,favList,cellNacent(fav),conTo(fav));
            end
        end
        
        %%Find doubles
        sortFav = sort(favList);
        makeSyn = sortFav(sortFav(1:end-1)-sortFav(2:end)==0);
        
        sField(makeSyn) = sField(makeSyn)+ buildSynapseSpeed; %add to synapses
        nField(abs(sField)>=1) = 0; % once synapses is functional (>=1), eliminate nacent.
        
        %%Assign direction to new synapses
        newSyn = makeSyn(find(abs(sField(makeSyn))>=1)); % Get new synapses
        
        if ~isempty(find(wField .*(sField>0)<0))
            pause
        end
        
        if ~isempty(newSyn)  %Define pre and post
            for nS = 1:length(newSyn)
                selfSyn = newSyn(nS);
                conTo = pField(selfSyn);
                synTypeID = sum((prePost==tField(selfSyn)) | (prePost == tField(conTo)),2)==2;
                prePostType = prePost(synTypeID,:);
                synSign = prePostSign(synTypeID);
                if find(prePostType==tField(selfSyn)) == 2 % synapse is on post synaptic cell make negative
                    sField(selfSyn) = -1; %neg defines post synaptic
                    wField(selfSyn) = synSign; %assign weight reflecting sign if post synaptic.
                else
                    wField(selfSyn) = 1; %assign positive weight if presynaptic
                end
                
                if ~isempty(find(wField .*(sField>0)<0))
                    pause
                end
                
            end
        end
        
        %% GET CONNECTIVITY GRAPH
        %%get graph
        wGraph = wGraph * 0; 
        preGraph = wGraph; % map of presynaptic weights
        prePos = find(sField>=1);
        if ~isempty(prePos)
            preSyn = iField(prePos);
            postPos=(pField(prePos));
            postSyn = iField(postPos);
            %         for c = 1:cellNum
            %             conGraph(c,:) = hist(postSyn(preSyn==c),[1:cellNum]-.5);
            %         end
            
            preW = wField(prePos);
            postW = wField(postPos);
            W =preW .* postW;
            
            for w = 1:length(W)
                wGraph(preSyn(w),postSyn(w)) = wGraph(preSyn(w),postSyn(w)) + W(w);
                preGraph(preSyn(w),postSyn(w)) = preGraph(preSyn(w),postSyn(w)) + preW(w);
            end
        end
        

        
    end %if weight model = 0;
        exGraph(wGraph>0) = wGraph(wGraph>0);
        inhibGraph(wGraph<0) = wGraph(wGraph<0);
        
        %% RUN ACTIVITY.
        
        %%Choose random order of firing
        randDriveCels = driveCells(randperm(length(driveCells)));
        
        if r>=startActivity
            sumMem = zeros(cellNum,1);
            sumDePol = zeros(1,cellNum);
            sumHyPol = zeros(1,cellNum);
            sumRelease = zeros(1,cellNum);
            rewardGraph = wGraph * 0;
            fireGraphHist = wGraph * 0;
            bField = bField * 0;
            
            %%Loop activity
            for a = 1: numFires
                aField = aField * 0;
                
                %%Change cell membranes with spontaneous activity
                drive = zeros(1,cellNum); %input drive onto each cell
                centerDrive = mod(a/burstWidth,length(driveCells)*2)-length(driveCells)/2; %location of max drive
                %%Select drive type
                if driveType == 1
                    cellDrive = (driveWindow-abs(centerDrive-randDriveCells))/driveWindow;
                elseif driveType == 2
                    cellDrive = (driveWindow-abs(centerDrive-driveCells))/driveWindow;
                elseif driveType == 3
                    randDriveCels = driveCells(randperm(length(driveCells)));
                    cellDrive = (driveWindow-abs(centerDrive-randDriveCells))/driveWindow;
                end
                cellDrive(cellDrive<0) = 0;
                cellDrive = (cellDrive.^ driveExponent) * sponFire(1);
                cellDriven = driveCells(cellDrive > rand(1,length(cellDrive)));
                recCellDriven(a) = (length(cellDriven));
                
                %%Drive cells
                drive(cellDriven) = 10000;
                cellMem = cellMem+drive;
                
                %%Fire cells
                fire = cellMem>cellThresh;  %% Fire cells
                cellMem = cellMem * memDropOff; % drop off potential
                cellMem(fire>0) = overShoot; % Hyperpolarize for overshoot.
                                
                %%Find depolarizations in response to firing
                fireGraph = repmat(fire',[1 cellNum]);
                noiseGraph = rand(cellNum,cellNum)* synNoise;
                depGraph = fireGraph.* (exGraph+exGraph.*noiseGraph); %depolarization
                dePol = sum(depGraph,1);
                sumDePol = sumDePol + dePol;
                hypGraph = fireGraph.* (inhibGraph+ inhibGraph.*noiseGraph); %hyperpolarization
                hyPol = sum(hypGraph,1);
                sumHyPol = sumHyPol + hyPol;
                changeDep = dePol + hyPol;
                cellMem = cellMem + changeDep;
                
                
                %%Record depolarizations and firing
                recMem(:,a) = cellMem';
                fireHist(:,a)=fire';
                
                %%Record presynaptic acctivity
                releaseGraph = fireGraph .* (exGraph - inhibGraph);
                synRelease = sum(releaseGraph,2)';
                sumRelease = sumRelease + synRelease;
                
                
                %% Reward fire together
                %%Record presynaptic activity
                fireGraphHist = fireGraphHist - 1; % count down closing of reward window
                fireGraphHist(fireGraph>0) = rewardWindow; %start reward window
                fireTogether = (fireGraphHist>0) & (fireGraphHist'>0);
                rewardGraph = rewardGraph + fireTogether;
                
                
              
                %}
            end
                            

            wField(wField>maxWeight) = maxWeight;
            wField(wField< -maxWeight) = -maxWeight;
            
            if ~isempty(find(wField .*(sField>0)<0))
                pause
            end
            
            sumFire = sumFire*.9;
            sumFire = (sumFire + fireHist) ; %add
            sumMem = sumMem/burstWidth;
            sumDePol = sumDePol/burstWidth;
            sumHyPol = sumHyPol/burstWidth;
            sumRelease = sumRelease/burstWidth;
            
            %% REGULATE CONNECTIVITY
            
            if weightModel >0
                if runReward
                    rewardGraph = rewardGraph/burstWidth;
                    wGraph = wGraph + rewardGraph * conGraph  * (rewardPre+rewardPost);
                end

                %%Regulate synaptic weights
            exciteDif = exciteTarget(typeList)-sumDePol;
            find
             .* (rand(1,length(exciteInd))*2* regPost)
            adjust = (sign(exciteDif(iField(exciteInd))));
            wField(exciteInd) = max(zeros(length(exciteInd),1),   wField(exciteInd) + adjust');
            
            inhibDif = inhibTarget(typeList)-sumHyPol;
            inhibInd = find((wField<0) & (sField==-1));
            adjust = sign(inhibDif(iField(inhibInd))) .* (rand(1,length(inhibInd)) *2* regPost);
            wField(inhibInd) = min(zeros(length(inhibInd),1),   wField(inhibInd) + adjust');
            
            releaseDif = releaseTarget(typeList)-sumRelease;
            releaseInd = find((sField==1));
            adjust = (sign(releaseDif(iField(releaseInd)))) .* (rand(1,length(releaseInd)) *2* regPre);
            wField(releaseInd) = max(zeros(length(releaseInd),1),   wField(releaseInd) + adjust');
            
            %%Regulate thresholds
            totFire = (sum(fireHist,2)/burstWidth)';
            fireDif = (fireTarget - totFire);
            adjust = sign(fireDif).* (rand(1,length(fireDif)) * 2* regThresh);
            cellThresh = cellThresh - adjust;
            cellThresh(cellThresh<cellMinThresh) = cellMinThresh(cellThresh<cellMinThresh);
            cellThresh(cellThresh>cellMaxThresh) = cellMaxThresh(cellThresh>cellMaxThresh);
            
            %%Eliminate synapse with insufficient strength.
            tooWeak = find((abs(wField)< minWeight) & (wField ~= 0));
            conTooWeak = pField(tooWeak);
            wField(tooWeak) = 0;
            wField(conTooWeak) = 0;
            sField(tooWeak) = 0;
            sField(conTooWeak) = 0;
            nField(tooWeak) = 0;
            nField(conTooWeak) = 0;
                
                
            else
            %%Reward synapses
            if runReward
                rewardGraph = rewardGraph/burstWidth;
                preInd = find(sField>=1);
                postInd = pField(preInd);
                preID = iField(preInd);
                postID = iField(postInd);
                rewardInd = sub2ind([cellNum cellNum],preID,postID);
                rewardList = rewardGraph(rewardInd);
                
                wField(preInd) = wField(preInd) + rewardList * rewardPre;
                wField(postInd) = wField(postInd) + rewardList * rewardPost;
            end
            
            %%Regulate synaptic weights
            exciteDif = exciteTarget(typeList)-sumDePol;
            exciteInd = find((wField>0) & (sField==-1));
            adjust = (sign(exciteDif(iField(exciteInd)))) .* (rand(1,length(exciteInd))*2* regPost);
            wField(exciteInd) = max(zeros(length(exciteInd),1),   wField(exciteInd) + adjust');
            
            inhibDif = inhibTarget(typeList)-sumHyPol;
            inhibInd = find((wField<0) & (sField==-1));
            adjust = sign(inhibDif(iField(inhibInd))) .* (rand(1,length(inhibInd)) *2* regPost);
            wField(inhibInd) = min(zeros(length(inhibInd),1),   wField(inhibInd) + adjust');
            
            releaseDif = releaseTarget(typeList)-sumRelease;
            releaseInd = find((sField==1));
            adjust = (sign(releaseDif(iField(releaseInd)))) .* (rand(1,length(releaseInd)) *2* regPre);
            wField(releaseInd) = max(zeros(length(releaseInd),1),   wField(releaseInd) + adjust');
            
            %%Regulate thresholds
            totFire = (sum(fireHist,2)/burstWidth)';
            fireDif = (fireTarget - totFire);
            adjust = sign(fireDif).* (rand(1,length(fireDif)) * 2* regThresh);
            cellThresh = cellThresh - adjust;
            cellThresh(cellThresh<cellMinThresh) = cellMinThresh(cellThresh<cellMinThresh);
            cellThresh(cellThresh>cellMaxThresh) = cellMaxThresh(cellThresh>cellMaxThresh);
            
            %%Eliminate synapse with insufficient strength.
            tooWeak = find((abs(wField)< minWeight) & (wField ~= 0));
            conTooWeak = pField(tooWeak);
            wField(tooWeak) = 0;
            wField(conTooWeak) = 0;
            sField(tooWeak) = 0;
            sField(conTooWeak) = 0;
            nField(tooWeak) = 0;
            nField(conTooWeak) = 0;
            end
            
            
        end
    end
    
    
 
    
    %% paint result
    subplot(2,2,1)
    colorList = randColor + ampColor*2;
    
    R(:) = colorList(iField+1,1);
    G(:) = colorList(iField+1,2);
    B(:) = colorList(iField+1,3);
    Csum = cat(3,sum(R,3),sum(G,3),sum(B,3));
    Cmax = cat(3,max(R,[],3),max(G,[],3),max(B,[],3));
    C = Csum/max(Csum(:))*10 + Cmax;
    
    if fsize(3) == 1,
        image(uint8(cat(3,rField,gField,tipField)*1000+repmat(double(iField>0),[1 1 3])*60))
    else
        image(uint8(C * 400/max(C(:))))
    end
    
    
    subplot(2,2,2)
    C2 = C*0;
    C2(:,:,3) = (sum(pField>0,3)-sum(sField>0,3))*100;
    C2(:,:,2) = sum(sField>0,3)*100 +  sum(sField<0,3)* 200; %label presynaptic side
    
    C2(:,:,1) = sum(nField,3)*300 + (double(sum(nField,3)>0) * 70)-sum(sField>0,3)*100; %show nacent synapses
    %C2 = C2+repmat(sumBurst,[1 1 3])*3;
    image(uint8(C2 * 256/max(C2(:))))
    
    if r>=startSyn
        subplot(2,2,3)
        C3 = zeros(cellNum,cellNum,3);
        C3(:,:,3) = conBack'*30;
        C3(:,:,3) = C3(:,:,3) + rewardGraph' * 50;
        C3(:,:,2) = wGraph'*  256/max(max(wGraph(:)),1);
        C3(:,:,1) = (-wGraph')* -256/min(min(wGraph(:)),-1);
        image(uint8(C3));
        [sy sx] = find(abs(wGraph)>0);
        hold on
        scatter(sy,sx,'w');
        hold off
        
        if r>=startActivity
            
            
            
            subplot(2,2,4)
            C4 = repmat(sumFire*200/max(sumFire(:)),[1,1,3]);
            C4(:,:,1:2) = 0;
            C4(:,:,1) = C4(:,:,1) + fireHist*250;
            
            image(uint8(C4));
            
            hold on
            memPlot = recMem';
            memPlot = memPlot/max(memPlot(:));
            memPlot = memPlot + repmat(1:cellNum,[ numFires 1]);
            plot(memPlot,'w')
            hold off
            
            
        end
    end
    
    
    if mod(r,showCellsInterval)==0;
        subplot(2,2,1)
        for i = 1:cellNum
            image(sum(iField == i,3)*50),pause(.2)
        end
    end
    
    
    
    pause(.001)
end

%% show resulting cells
for i = 1:cellNum
    for z = 1:fsize(3);
        image((iField(:,:,z) == i)*1000),pause
    end
end
%%
for i = 1:cellNum
    image(sum(iField == i,3)*50),pause
end

disp('simulation finished')
image(uint8(cat(3,tipField,gField,rField)*1000+repmat(double(iField>0),[1 1 3])*60))





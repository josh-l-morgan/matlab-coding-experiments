
clear all
subplot(1,1,1)

%% Variables
fsize = [50 50 25];
typeNum = [ 5 5 1];
startSyn = 500;
startActivity = 500;
startNacentOnContact = 500; %rep at which process stops and forms nacent synapse at every opportunity
stopOnContact = 1;

%%Retraction behavior
punishHomoBump = .3; % amount from 1 (max) subtracted from growth
collapseLength = 4; % voxels for process to colapse after touching self
tipEliminationRate = .001; %rate at which stable tips retract


nacentFormation = 0.999;
nacentElimination = 0.99;
buildSynapseSpeed = .03; % fraction of synapse to be added at each itteration when converting from nacent
showCellsInterval = 1000;

%% Pattern Activity
driveType = 2; % 1 = random, 2 = waves
burstWidth = 10; %potential spikes per burst
driveCells = 1:typeNum(1); %which cells to drive
numFires = length(driveCells)*2*burstWidth ; % Number of times to fire per cycle
%numFires = 1;

%% Synapse Regulation
convertSynFrac = .5; % nacent to synapse
rewardPre = 0.1;
rewardPost = 0.1;
maxWeight = 1; %maximum Weight
rewardThresh = .3; %minimum presynaptic previous activity for reward
preAcFallOff = 0.5; %fall off of presynapt reward window
downRegPost = 0.5; % reduce 

%% Ephys
typeThresh = [100 100 100];
overShoot = -1;
memDropOff = 0.5;

%% Other Cell type characteristics
turnRate = [.1 .7 .7];
prePost = [1 2; 1 3; 3 2];
prePostSign = [1 ; 1; -1];
sponFire = [.5 0 0];
maxExcite = [30 30 30];
maxInhib = [10 10 10];
maxGrow = [3 3 3]

startTypePos={[1 fsize(1)], [1 fsize(1)], [ 1 fsize(1)]};

%types recognized for potential synapse
type(1).con = [2 3];
type(2).con = [1 3];
type(3).con = [1 2];

type(1).color = [0 1 0];
type(2).color = [0 0 1];
type(3).color = [1 0 0];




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
        cellThresh(cN) = typeThresh(t);
    end
end

randColor = cat(1,[0 0 0],cell.color); % get colors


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

r = 0; %count reps
stopOnContact = 0; %do not stop on contact by default
while 1
    tic
    r = r+1;
    %if r == 500, return,end
    
    %% Check stage
    if r == startNacentOnContact;
        stopOnContact = 1;
    end
    
    
    
    %% find types
    tField = lookupType(iField+1);
    
    %% add to grow field
    growIDs = iField(gField>0);
    hGrowIDs = hist(growIDs,[1:cellNum]-.5);
    shouldGrowMore = maxGrowList - hGrowIDs;
    makeGrow = find(shouldGrowMore);
    for g = 1:length(makeGrow);
        gInd = find(iField == makeGrow(g));
        if ~isempty(gInd)
            gField(gInd(fix(rand * length(gInd))+1)) = 1;
        end
    end
    
    
    %% Spontaneously convert potential synapses to nacent synapses
    newNacent = find((rand(fsize).* double(pField>0)) > nacentFormation);
    nField(newNacent) =  1;
    nField(pField(newNacent)) = 1;
    
    %% Spontaneously eliminate nacent synapses
    noNacent = find((rand(fsize).* double(nField>0)) > nacentElimination);
    nField(noNacent) =  0;
    nField(pField(noNacent)) = 0;
    
    %% Grow
    growList = find(gField>0);
    [aNothing reorder] = sort(rand(length(growList),1));
    growList = growList(reorder);
    
    if sum(pField(wField~=0)==0)
        pause
    end
    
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
            
            %%Check new possition (filipodial exploration)
            check = see6(picked,fsize);
            foundType= tField(check);
            homo = sum(foundType == selfType);
            
            %% move
            if homo==1
                %execute move
                iField(picked) = id;
                tField(picked) = selfType;
                gField(picked) = 1;
                dField(picked) = newDir; %direction taken to get to that vox
                gField(growList(g)) = 0;
                tipField(growList(g)) = 0;
                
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
                        
                        if stopOnContact % stop growth and stabalize terminal
                            tipField(picked) = 1;
                            gField(picked) = 0;
                            nField(picked) = 1;
                            nField(conInd) = 1;
                            
                        end
                        
                        
                    end
                end
            else
                newGrowVal = gField(growList(g))-(punishHomoBump * 2 * rand);
                gField(growList(g)) = newGrowVal; %self bump reduces growth
                
            end
        else % if no open position
            gField(growList(g)) = gField(growList(g))-(punishHomoBump * 2 * rand); % eleimate trapped growth cone.
        end
    end
    if sum(pField(wField~=0)==0)
        pause
    end
    
    %% RETRACT
    lowG = find(gField<0);
    if ~isempty(lowG)
        %pause
    end
    gField(lowG) = 0;
    rField(lowG) = 1;
    
    %%Remove tips
    rField((rand(fsize)< tipEliminationRate) & (tipField>0))=1;
    
    %%Retract
    retList = find(rField>0);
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
        stopEarly = 0; %detect if stops before clearing
        if length(selfVox) == 1 %if you are a terminal (only see one vox)
            if abs(sField(clearVox))<1 %if there is no synapse
                if ~lField(selfVox) % if voxel is not locked
                    
                    iField(clearVox) = 0; %clear id field
                    tField(clearVox) = 0; %clear type field
                    tipField(clearVox) = 0;
                    newR = max(0,oldR - 1/collapseLength);
                    rField(selfVox) =newR; % new position of retraction bulb
                    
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
        end% if clearVox is a terminal
        
        if stopEarly
            tipField(selfVox) = 1;
        end
        
        
    end %loop all retractions
    
   
    
    %% FORM SYNAPSE
    if r>=startSyn;
        for c = 1:cellNum  %scale nacent values to reflet fraction for cell
            cellNacent = find( (nField>0) & (iField == c));
            nField(cellNacent) = 1/length(cellNacent);
        end
        
        if sum(pField(wField~=0)==0)
            pause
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
        nField(sField>=1) = 0; % once synapses is functional (>=1), eliminate nacent.
        
        %%Assign direction to new synapses
        newSyn = makeSyn(find(abs(sField(makeSyn))>=1)); % Get new synapses
        
        
        if ~isempty(newSyn)  %Define pre and post
            for nS = 1:length(newSyn)
                selfSyn = newSyn(nS);
                conTo = pField(selfSyn);
                synTypeID = sum((prePost==tField(selfSyn)) | (prePost == tField(conTo)),2)==2;
                prePostType = prePost(synTypeID,:);
                synSign = prePostSign(synTypeID);
                if find(prePostType==tField(selfSyn)) == 2 % synapse is on post synaptic cell make negative
                    sField(selfSyn) = -1;
                    wField(selfSyn) = synSign; %assign weight reflecting sign if post synaptic.
                else
                    wField(selfSyn) = 1; %assign positive weight if presynaptic
                end
            end
        end
        
        %% GET CONNECTIVITY GRAPH
        %%get graph
        wGraph = wGraph * 0;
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
            end
        end
        
        exGraph(wGraph>0) = wGraph(wGraph>0);
        inhibGraph(wGraph<0) = wGraph(wGraph<0);
        
        %% RUN ACTIVITY.
        if r>=startActivity
            sumMem = zeros(cellNum,1);
            sumDePol = zeros(1,cellNum);
            sumHyPol = zeros(1,cellNum);
            bField = bField * 0;
            

            for a = 1: numFires
                aField = aField * 0;
               
                % Change cell membranes with spontaneous activity
                if driveType == 1
                    drive = rand(1,cellNum)*3;
                    drive(typeNum(1)+1:end) = 0; %Drive cells.
                    
                elseif driveType == 2
                    drive = zeros(1,cellNum);
                    centerDrive = mod(a/10,length(driveCells)*2)-length(driveCells)/2;
                    cellDrive = 1.5-abs(centerDrive-driveCells);
                    cellDrive = cellDrive .* rand(1,length(cellDrive));
                    drive(driveCells(cellDrive > 0.5)) = 10000;
                    cellMem = cellMem+drive;
                end
                
               %%Fire cells 
               fire = cellMem>cellThresh;  %% Fire cells
               cellMem = cellMem * memDropOff; % drop off potential
               cellMem(fire>0) = overShoot; % Hyperpolarize for overshoot.

               
               %%Find depolarizations in response to firing
                fireGraph = repmat(fire',[1 cellNum]);
                depGraph = fireGraph.* exGraph; %depolarization
                dePol = sum(depGraph,1);
                sumDePol = sumDePol + dePol;
                hypGraph = fireGraph.* inhibGraph; %hyperpolarization
                hyPol = sum(hypGraph,1);
                sumHyPol = sumHyPol + hyPol;
                changeDep = dePol + hyPol;
                
                %%Change membrane potentials
                cellMem = cellMem + changeDep;
                sumMem = sumMem+cellMem';
                recMem(:,a) = cellMem';
                fireHist(:,a)=fire';
 
                %%Record presynaptic acctivity
                
                %% Reward fire together
                %%Record presynaptic activity
                fired = find(fire);
                for f = 1:length(fired)
                    aField(iField == fired(f)) = 1;
                end
               
                bField = bField + aField;
                  
                preAcField = preAcField * preAcFallOff; %fade transmission effect
                preAcField = preAcField + (aField .* wField);
                %image(sum(preAcField,3)*100),pause(.01)
                activePost = find((sField<0) & ( aField>0) & ( wField>0)); %find active post synaptic excitatory
                activePre = pField(activePost);
                shouldReward = preAcField(activePre)> rewardThresh;
                wField(activePre(shouldReward)) = wField(activePre(shouldReward)) + rewardPre;
                wField(activePost(shouldReward)) = wField(activePost(shouldReward)) + rewardPost;
                
                
               
                if ~exist('showFire','var')
                    fireHist = cat(2,fireHist(:,2:end),fire');
                    subplot(2,16,25)
                    image(cellMem'*10+100)
                    subplot(2,16,26:32)
                    image(fireHist*100);
                    pause(.01)
                    showFire = 0;
                end
                %}
            end
            
            wField(wField>maxWeight) = maxWeight;
                wField(wField< -maxWeight) = -maxWeight;
            
            sumFire = sumFire*.9;
            sumFire = (sumFire + fireHist) ; %add
            sumMem = sumMem/numFires;
            sumDePol = sumDePol/numFires;
            sumHyPol = sumHyPol/numFires;
            
            %% REGULATE CONNECTIVITY
            overExcite = find(sumDePol>maxExcite(typeList));
            overInhib = find(sumHyPol>maxInhib(typeList));
            
            for i = 1:length(overExcite)
                exRec = find((iField==overExcite(i)) & (wField >0));
                wField(exRec) = wField(exRec) - downRegPost * rand(length(exRec),1); %reduce excitation weight
            end
            for i = 1:length(overInhib)
                exRec = find((iField==overInhib(i)) & (wField <0));
                wField(exRec) = wField(exRec) + downRegPost * rand(length(exRec),1); %reduce excitation weight
            end
            
            %%Reward succss across wave
           
            
            %% Eliminate synapse with insufficient strength.
            tooWeak = find((abs(wField)< 0.5) & (wField ~= 0));
            conTooWeak = pField(tooWeak);
            wField(tooWeak) = 0;
            wField(conTooWeak) = 0;
            sField(tooWeak) = 0;
            sField(conTooWeak) = 0;
            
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

    image(uint8(C * 400/max(C(:)))) 
    
    
    sumBurst = sum(bField,3); % make an image of bursting activity
    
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
        C3(:,:,2) = wGraph'*  256/max(max(wGraph(:)),1);
        C3(:,:,1) = (-wGraph')* -256/min(min(wGraph(:)),-1);
        image(uint8(C3));
        [sy sx] = find(abs(wGraph)>0);
        hold on
        scatter(sy,sx,'w');
        hold off
        
        if r>=startActivity
            subplot(2,16,25)
            image(sumMem*10+100)
            subplot(2,16,26:32)
            C4 = repmat(sumFire*50/max(sumFire(:)),[1,1,3]);
            C4 = C4 + repmat(fireHist*20,[1 1 3]);
            image(uint8(C4));
            
            hold on
            memPlot = recMem';
            memPlot = memPlot/max(memPlot(:));
            memPlot = memPlot + repmat(1:cellNum,[ numFires 1]);
            plot(memPlot)
            hold off
        end
    end
    pause(.001)
    
    if mod(r,showCellsInterval)==0;
        subplot(2,2,1)
        for i = 1:cellNum
    image(sum(iField == i,3)*50),pause(.2)
        end
    end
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




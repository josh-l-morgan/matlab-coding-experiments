
%% define mosaic
fSize = 256;
cNum = 2000;
repulseDist = 3;
attractDist = 100;
freezeAt = 100;


%% define rules
deadCellsGhost = 0; %Dead cells no longer attract or repell other cells
liveShedding = 1;
reBirthRate = 0.000;
bideYourTime = 0; %if infected and virus is around, go latent
spreadToAdjacent = 1;
canPop = 1;

%% Start virus
startResistance = .1;
vStart = 100; %time to add virus
startLoad = 100; % how much virus to add
startInCell = 1;

resRate = 0.1; % Rate at which resistance increases
vDist = 3; %% passive spread distance each itteration
vRepRate = 1.2;
maxVirus = 100; % vLoad at which cell pops and releases its load
freeDegredation = 1/100; %rate at which free virus degrades
minVirus = 0.0001;  %eliminate virus below threshold
shedRate = 0.05; %Rate at wich virus escapes to outside
reActivateFrequency = .0001; %rate at which latent cells become active

handicapAttack = .1;% scale attack efficacy


%% Adjacencies
adjDist = repulseDist * 3;

%% Make fields
atField = zeros(fSize);
repField = zeros(fSize);
vField = zeros(fSize);
cField = zeros(fSize);
rField = zeros(fSize);
col = zeros(fSize,fSize,3);

%% Make spread kernals
atRad = fSize+1;
atG = fspecial('gaussian',atRad*2-1,attractDist);
atG = atG/max(atG(:));
repRad = repulseDist * 4;
repG = fspecial('gaussian',repRad * 2 -1,repulseDist);
repG = repG - max(repG(:))*.2;
repG(repG<0) = 0;
repG = repG/max(repG(:));

vRad = vDist * 4;
vG = fspecial('gaussian',vRad * 2 -1,vDist);
vG = vG/sum(vG(:));

rRad = repulseDist*4;
rG = fspecial('gaussian',rRad * 2 -1,repulseDist*2);
rG = rG/max(rG(:));

%% Make cells
moveCells = 1;
cxPos = ceil(rand(cNum,1)*(fSize-2))+1;
cyPos = ceil(rand(cNum,1)*(fSize-2))+1;
cRes = zeros(cNum,1) + startResistance;
vLoad = zeros(cNum,1);
cLive = ones(cNum,1,'logical');
cActive = ones(cNum,1,'logical'); %or latent
exposeMem = zeros(cNum,1);

%% Make cell fields
cInd = sub2ind([fSize fSize],cyPos,cxPos);
cField(cInd) = 1;
atField = imfilter(cField,atG);
repField = imfilter(cField,repG);
dField = atField-repField;

selfRep = repG(repRad-1:repRad+1,repRad-1:repRad+1);
selfRep = selfRep(:)';
selfRep = repmat(selfRep,[length(cyPos),1]);


selfAt = atG(atRad-1:atRad+1,atRad-1:atRad+1);
selfAt = selfAt(:)';
selfAt = repmat(selfAt,[length(cyPos),1]);


nbY = [-1  -1  -1  0  0 0  1  1  1 ];
nbX = [-1 0 1 -1 0 1 -1 0 1];
clf
hold on
%% Run
for i = 1:1000000
    
    %% Get neighborhood
    cI = sub2ind([fSize fSize],cyPos,cxPos);
    nY = cyPos + nbY;
    nX = cxPos + nbX;
    nI = sub2ind([fSize fSize],nY,nX);
    
    %% Fix positions and record adjacencies
    if i == freezeAt
        moveCells = 0;
        dx = cxPos-cxPos';
        dy = cyPos - cyPos';
        d = sqrt(dx.^2+dy.^2);
        adj = d <= adjDist;        
    end
    
    %% Start virus
    if i == vStart 
        if startInCell
            badNews = ceil(rand*cNum);
            vLoad(badNews) = maxVirus/10;
        else
            vxPos = round(fSize/2);%ceil(rand(1,1)*(fSize-2))+1;
            vyPos = round(fSize/2);%ceil(rand(1,1)*(fSize-2))+1;
            vInd = sub2ind([fSize fSize],vyPos,vxPos);
            vField(vInd) = vField(vInd) + startLoad;
        end
    end
    
    %% Spread free virus
    vField = conv2(vField,vG,'same');
    vField = vField .* (1-freeDegredation*rand(fSize));
    vField(vField<minVirus) = 0;
    
    %% Infect
    vI = vField(cI);
    randRes = rand(cNum,1) + rand(cNum,1) .* cRes; %% current response
    exposeI = vI .* rand(size(vI));
    vHit = randRes < exposeI;
    vLoad = vLoad + vHit .* exposeI;
    infected = cLive & (vLoad>0);
    spreading = infected & cActive;
    
    
    %% Become latent
    exposeMem = (exposeMem + exposeI) * 0.9;
    if bideYourTime
        cActive = exposeMem<= (maxVirus/100);
    end
    cActive(rand(cNum,1)<reActivateFrequency) = 1;
    
    
    %% Spread to adjacent
    if spreadToAdjacent
        spreadList = find(spreading);
        vj = adj(spreading,:);
        rj = repmat(cRes',[size(vj,1) 1]);
        infectLess = double(repmat(~infected',[size(vj,1) 1]));
        vj = vj .* infectLess;
        rMus = rand(size(vj)) .* vj - rj;
        maxMus = repmat(max(rMus,[],2),[1,cNum]);
        [my mx] = find((rMus==maxMus) & (rMus>0));
        
        tNum = length(mx);
        randRes = rand(tNum,1) .* cRes(mx); %% current response
        jLoad = vLoad(spreadList(my));
        attack = jLoad .* rand(size(jLoad));
        aHit = randRes < (attack * handicapAttack);
        source = spreadList(my(aHit));
        transfer = aHit .* attack;
        vLoad(mx) = vLoad(mx) + transfer;
        vLoad(source) =  vLoad(source) - transfer(aHit);
        
        cActive(mx(aHit)) = 1;
        cActive(source) = 0;
        
        cRes(mx) = cRes(mx) + resRate;
        infected = cLive & (vLoad>0);
        spreading = infected & cActive;       
        
    end
    
    %% Shed
    if liveShedding
        randShed = rand(cNum,1) * shedRate;
        vField(cI(spreading)) = vField(cI(spreading)) + vLoad(spreading) .* randShed(spreading);
        vLoad(spreading) = vLoad(spreading) - vLoad(spreading) .* randShed(spreading);
    end
    
    %% Replicate virus
    vLoad(~cLive) = 0;
    randRep = rand(cNum,1) * vRepRate;
    vLoad(cActive) = vLoad(cActive) .* randRep(cActive);
    
    %% Pop
    if canPop
        pop = (vLoad > maxVirus);
        cLive(pop) = 0;
        popInd = sub2ind([fSize fSize],cyPos(pop),cxPos(pop));
        vField(popInd) = vLoad(pop);
    end
    vLoad(vLoad>maxVirus) = maxVirus;
    
    %% Increase resistance
    cRes = cRes + exposeI .* rand(size(vI)) * resRate;
    
    
    if moveCells
        %% Calculate attraction repulsion
        rI = repField(nI) - selfRep;
        aI = atField(nI) - selfAt;
        dI = aI/cNum -rI*10;
        mI = max(dI,[],2);
        eI = dI==mI;
        
        %% Resolve identical neighbors
        for f = 1:10
            sumE = sum(eI,2);
            if max(sumE)>1
                dI = eI .* rand(size(eI));
                mI = max(dI,[],2);
                eI = dI==mI;
            else
                break
            end
        end
        
        %% Move some cells
        eI = eI & rand(size(eI))<.5; %%Only move some
        [cI bestN] = find(eI);
        shiftY = nbY(bestN);
        shiftX = nbX(bestN);
        cyPos(cI) = cyPos(cI) + shiftY(:);
        cxPos(cI) = cxPos(cI) + shiftX(:);
        
        %% Borders
        cxPos(cxPos<2) = 2;
        cyPos(cyPos<2) = 2;
        cxPos(cxPos>(fSize-1)) = fSize-1;
        cyPos(cyPos>(fSize-1)) = fSize-1;
        
        %% Make new attraction repulsion fields
        cInd = sub2ind([fSize fSize],cyPos,cxPos);
        cField = cField * 0;
        liveCellField = cField;
        cField(cInd) = 1;
        liveCellField(cInd(cLive)) = 1;
        if deadCellsGhost
            atField = conv2(liveCellField,atG,'same');
            repField = conv2(liveCellField,repG,'same');
        else
            atField = conv2(cField,atG,'same');
            repField = conv2(cField,repG,'same');
        end
        
    end %% end move cells
    
    %% Cell birth
    cLive(rand(cNum,1)<reBirthRate) = 1;
    
    %% Display
    
    liveClean = cLive & (vLoad == 0);
    rField = rField * 0;
    rField(cInd(liveClean)) = cRes(liveClean) *1000;
    rField = conv2(rField,rG,'same');
    
    col(:,:,3) = rField * .1; %repField * 20/mean(repField(:));
    col(:,:,2) = 0;%rField ; %atField * 20/mean(atField(:));
    col(:,:,1) = vField * 10000;
    
    %subplot(2,1,1)
    
    cla, hold on
    image(uint8(col));
    scatter(cxPos(~cLive),cyPos(~cLive),20,'markerfacecolor',[.8 1 0],'markeredgecolor','w')
    scatter(cxPos(cLive),cyPos(cLive),20,'markerfacecolor',[.5 .5 .5],'markeredgecolor','w')
    scatter(cxPos(vLoad>0),cyPos(vLoad>0),20,'markerfacecolor',[0 1 .6])
    cLatent = (vLoad>0) & (~cActive);
    scatter(cxPos(cLatent),cyPos(cLatent),10,'markerfacecolor','r')
    
    ylim([1 fSize])
    xlim([1 fSize])
    
    %%Report
    maxRes = max(cRes);
    maxLoad = max(vLoad);
    sprintf('T = %d. Max resistance = %03.3f, Max viral load %03.3f',i,maxRes,maxLoad)
    
    %     subplot(4,1,3)
    %     bar(cRes);
    %     subplot(4,1,4)
    %     bar(vLoad);
    drawnow
end




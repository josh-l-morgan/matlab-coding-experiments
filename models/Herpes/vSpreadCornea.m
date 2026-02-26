
%% define mosaic
fSize = 512;
cNum = 3000;
repulseDist = 5;
attractDist = 100;

%% define rules
deadCellsGhost = 0; %Dead cells no longer attract or repell other cells
liveShedding = 1;
reBirthRate = 0.000;
bideYourTime = 1; %if infected and virus is around, go latent

%% Start virus
startResistance = .001;
vStart = 100;
startLoad = 100;
vNum = 1;

resRate = 0.01; % Rate at which resistance increases
vDist = 3; %% passive spread distance each itteration
vRepRate = 1.01;
maxVirus = 10; % vLoad at which cell pops and releases its load
freeDegredation = 1/100; %rate at which free virus degrades
minVirus = 0.0001;  %eliminate virus below threshold
shedRate = 0.001; %Rate at wich virus escapes to outside


%% Make fields
atField = zeros(fSize);
repField = zeros(fSize);
vField = zeros(fSize);
cField = zeros(fSize);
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
vG = fspecial('gaussian',vRad * 2 -1,repulseDist);
vG = vG/sum(vG(:));

%% Make cells
moveCells = 1;
cxPos = ceil(rand(cNum,1)*(fSize-2))+1;
cyPos = ceil(rand(cNum,1)*(fSize-2))+1;
cRes = zeros(cNum,1) + startResistance;
vLoad = zeros(cNum,1);
cLive = ones(cNum,1,'logical');
cActive = ones(cNum,1,'logical'); %or latent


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
    %%Get neighborhood
    cI = sub2ind([fSize fSize],cyPos,cxPos);
    nY = cyPos + nbY;
    nX = cxPos + nbX;
    nI = sub2ind([fSize fSize],nY,nX);
    
    if i == vStart %%Start virus
        moveCells = 1;
        vxPos = round(fSize/2);%ceil(rand(vNum,1)*(fSize-2))+1;
        vyPos = round(fSize/2);%ceil(rand(vNum,1)*(fSize-2))+1;
        vInd = sub2ind([fSize fSize],vyPos,vxPos);
        vField(vInd) = vField(vInd) + startLoad;
    end
    
    %%Spread free virus
    vField = conv2(vField,vG,'same');
    vField = vField .* (1-freeDegredation*rand(fSize));
    vField(vField<minVirus) = 0;
    
    %%Infect
    vI = vField(cI);
    if bideYourTime
        cActive = vI<=0;
    end

    randRes = rand(cNum,1) + rand(cNum,1) .* cRes; %% current response
    vHit = randRes < vI;
    vLoad = vLoad + vHit .* vI;
    
    %%Shed
    if liveShedding
        vField(cI) = vField(cI) + vLoad * shedRate;
        vLoad = vLoad - vLoad * shedRate;
    end
    
    %%Replicate
    vLoad(~cLive) = 0;
    vLoad(cActive) = vLoad(cActive) * vRepRate;
    
    %%Pop
    pop = (vLoad > maxVirus);
    cLive(pop) = 0;
    popInd = sub2ind([fSize fSize],cyPos(pop),cxPos(pop));
    vField(popInd) = vLoad(pop);
    
    %%Increase resistance
    cRes = cRes + vI .* rand(size(vI)) * resRate;
    
    
    if moveCells
        %%Calculate attraction repulsion
        rI = repField(nI) - selfRep;
        aI = atField(nI) - selfAt;
        dI = aI/cNum -rI*10;
        mI = max(dI,[],2);
        eI = dI==mI;
        
        %%Resolve identical neighbors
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
        
        %%Move some cells
        eI = eI & rand(size(eI))<.5; %%Only move some
        [cI bestN] = find(eI);
        shiftY = nbY(bestN);
        shiftX = nbX(bestN);
        cyPos(cI) = cyPos(cI) + shiftY(:);
        cxPos(cI) = cxPos(cI) + shiftX(:);
        
        %%Borders
        cxPos(cxPos<2) = 2;
        cyPos(cyPos<2) = 2;
        cxPos(cxPos>(fSize-1)) = fSize-1;
        cyPos(cyPos>(fSize-1)) = fSize-1;

        %%Make new attraction repulsion fields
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


    col(:,:,1) = repField * 20/mean(repField(:));
    col(:,:,2) = atField * 20/mean(atField(:));
    col(:,:,3) = vField * 10000;
    
    %subplot(2,1,1)
    cla, hold on
    image(uint8(col));
    scatter(cxPos,cyPos,20,'markerfacecolor','none','markeredgecolor','w')
    scatter(cxPos(cLive),cyPos(cLive),20,'markerfacecolor','w','markeredgecolor','w')
    scatter(cxPos(vLoad>0),cyPos(vLoad>0),20,'markerfacecolor','g')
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




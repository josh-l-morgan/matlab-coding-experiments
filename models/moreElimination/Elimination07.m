%% model of nmj development with potential regulation of stability

%{
Notes:
    Probability of retraction = 
    retractionRate
    +(arbor fraction * sizePunish) 
    - (occupation fraction * occupationReward) 
    + (competative difference from junction mean * competative effect size)

potential future additions:
    add time lag for feedback
    pair matching fitness.
    Vary starting conditions
    Could grow in 3D space

results:
    1) Strong size punishment can lead to stable multiple innervation
    2) linear competition destabilizes extremes
    3) linear competition leads to linear arrangement of multiple
    innervation

%}


while 1
    clear all
    
    %% Shape muscle
    jSiz = [ 20 20 ]; %junction size
    jNum = 36; %junction number
    aNum = 10; % axon number
    
    %% Shape Axons
    extRate = 100; %rate of extension
    retRate = .2; %rate of retraction
    occReward = 0; % occupation reduces retraction
    sizPunish = .4; % arbor increases retraction
    compEffect =  .1; % effect of linear competition
    weightExtension = 0; % range of extension rates (1 doubles max extention)
    weightRetraction = 0; % range of retraction rates (1 doubles max retraction)
    delayArbor = 10;
    
    %% Model parameters
    shift = [-1 0; 0 -1; 1 0; 0 1]; %[ -1 -1; -1 1; 1 -1; 1 1] % extension search area
    
    %% Display variables
    showEvery = 1; %delay display
    cmap = hsv(aNum);

    %% make axons
    for a = 1:aNum
        eRat(a) = extRate + a * weightExtension * extRate/aNum; %%
        nativeRetract(a) = retRate + a * weightRetraction * retRate/aNum;
    end
    
    comp  = ((1:aNum)/aNum - .5)*2; %% Competition scale
    LUcomp(2:length(comp)+1) = comp;
    
    %% Set up display
    jNum = fix(sqrt(jNum))^2;
    colNum = uint8(aNum + 1);
    cmap(2:aNum+1,:) = cmap;
    cmap(1,:) = 0;
    colormap(cmap)
    reps = 10000;
    
    %% make fitness matrix (unused)
    fitness = rand(aNum,aNum);    
    
    %% make junctions
    juncs = fix(rand(jSiz(1),jSiz(2),jNum)*aNum)+1;
    buffJuncs = zeros(jSiz(1)+2,jSiz(2)+2,jNum);
    totalArea = length(juncs(:));
    
    aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
    aSiz = aSiz/totalArea;
    memArbor = repMat(aSiz,delayArbor,1);
    
    %% make display
    showOnes = zeros(sqrt(jNum) * jSiz(1) + sqrt(jNum)+1);
    j = 0;
    for x = 1:sqrt(jNum)
        for y = 1:sqrt(jNum)
            j = j+1;
            subMap = sub2ind(size(juncs),repmat((1:jSiz(1))',1,jSiz(2)),...
                repmat(1:jSiz(2),jSiz(1),1),ones(jSiz)*j); % junction positions
            showInd(1 + (y-1) * jSiz(1): (y * jSiz(1)),...
                1 + (x-1) * jSiz(1): (x * jSiz(1))) = subMap; % place in 2D
            showOnes(1 + (y-1) * (jSiz(1))+y: (y * (jSiz(1))+y),...
                1 + (x-1) *( jSiz(1))+x: (x * (jSiz(1)))+x) = 1; % place with bars
        end
    end
    showJ = showOnes;
    showJ(showOnes>0) = juncs(showInd)+1;
    
    %% Make plaques
    juncInd = 1:size(showInd,1) * size(showInd,2);
    
    plaques = rand(size(showOnes));
    plaques(~showOnes) = .2;
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = imfilter(plaques,fspecial('gaussian',1,10));
    plaques = plaques>mean(plaques(:));
    imagesc(plaques)
    pl = plaques(showOnes>0);
    
    
    %% iterate elemination
    clear occ
    r = 0;
    while 1
        r = r+1;
        
        
        %juncs(pl(:)>0)=0; %% Apply plaques
        
        %% Calculate competition
        jComps = LUcomp(juncs+1);
        jCompMean = sum(sum(jComps,1),2)/prod(jSiz);
        jComp = repmat(jCompMean,[jSiz(1) jSiz(2) 1]);
        jCompDif = abs(jComp-jComps);
        jCompEffect = jCompDif * compEffect; %% effect of competition
        
        %% Calculate occupation
        perjuncs = permute(juncs,[3,1,2]);
        linjuncs = reshape(perjuncs,size(juncs,3),size(juncs,1)*size(juncs,2));
        Hocc = hist(linjuncs',0:aNum)';
        occ = Hocc(:,2:end);
        occ = occ/prod(jSiz);  %get junction occupancy
        convergence = sum(occ>0,2);
        meanConvergence(r) = mean(convergence);
        
        
        %% Get Arbor size
        aSiz = hist(juncs(:),1:aNum);  %get arbor sizes
        aSiz = aSiz/totalArea;  %make size proportional
        oldSiz = memArbor(1,:);
        memArbor(1,:) = aSiz; % remember size
        memArbor = circshift(memArbor,-1);
        
        %% Calculate retraction rates
        axRet = nativeRetract + (sizPunish .* oldSiz); % axon specific retraction
        stabilize = occ * occReward; % j x a space
        probRet = repmat(axRet,jNum,1) - stabilize;
        
        
        %% map retraction rates into junc space
        filJuncs = juncs;
        filJuncs(filJuncs<1) = 1;
        grabProbRet = sub2ind(size(probRet),...
            repmat(permute(1:size(probRet),[3 1 2]),[size(juncs,1) size(juncs,2) 1]),...
            filJuncs);
        jRet = probRet(grabProbRet);
        
        %% Apply linear competition
        jRet = jRet + jCompEffect;
        
        %% Eliminate
        randRet = rand(size(juncs)); %make random matrix
        randRet(:,:,find(convergence == 1)) = 100; %No elimination from singles
        juncs(jRet>randRet) = 0;
        
        %% Run extensions
        
        buffJuncs(2:size(juncs,1)+1,2:size(juncs,2)+1,:)=juncs;
        
        empties = find(juncs==0);
        [eY eX eZ] = ind2sub([jSiz(1) jSiz(2) jNum], empties);
        
        sY = zeros(size(eY,1),size(shift,1));
        sX = sY;
        for s = 1:size(shift,1)
            sY(:,s) = eY+1 + shift(s,1);
            sX(:,s) = eX+1 + shift(s,2);
        end
        sZ = repmat(eZ,1,size(shift,1));
        surInd = sub2ind(size(buffJuncs),sY,sX,sZ);
        surA = buffJuncs(surInd);
        
        LUeRat(2:length(eRat)+1) = eRat;
        randExt = rand(size(buffJuncs));
        juncExt = LUeRat(buffJuncs+1);
        juncExt = juncExt .* randExt;
        surExt = juncExt(surInd);  %get extention rates of surrounding Axons
        
        minExt = repmat(rand(size(surExt,1),1),1,size(surExt,2)); %set minimum to overcome
        surExt(surExt<minExt) = 0;
        [bestExt bestI] = max(surExt,[],2);
        bestNeighbors = surInd(sub2ind(size(surInd),(1:length(bestI))',bestI));
        bestAxons = buffJuncs(bestNeighbors);
        bestAxons(bestExt <= 0) = 0;
        
        juncs(empties) = bestAxons;
        
        
        
        %% Display
        
        if mod(r,showEvery) ==0
            subplot(5,1,1:4)
            showJ(showOnes>0) = juncs(showInd)+1;
            image(showJ),
            subplot(5,1,5)
            hist(juncs(:),0:aNum);
            pause(.01)
            
            %%Check if finished
            if mean(convergence) == 1
                'single innervation achieved'
                pause(3)
                plot(meanConvergence)
                pause(3)
                break
            end
        end
    end
    
    
end

